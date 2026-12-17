#!/usr/bin/env bash
# Dựng lại desktop từ repo này trên Ubuntu 24.04 (GNOME 46), kể cả máy mới cài.
#   ./restore.sh          hỏi trước từng bước
#   ./restore.sh -y       đồng ý hết, không hỏi
#   ./restore.sh --config chỉ khôi phục cấu hình, không cài ứng dụng
# Tệp đang có sẽ được sao lưu vào ~/.ubuntu-rice-backup-<thời gian> trước khi ghi đè.
set -euo pipefail

R="$(cd "$(dirname "$0")" && pwd)"
B="$HOME/.ubuntu-rice-backup-$(date +%Y%m%d-%H%M%S)"
YES=0; APPS=1
for a in "$@"; do case "$a" in -y|--yes) YES=1;; --config) APPS=0;; esac; done
ask() { [ "$YES" = 1 ] && return 0; read -r -p "$1 [Y/n] " a; [[ ! "$a" =~ ^[Nn]$ ]]; }
step() { printf '\n\033[1;35m== %s\033[0m\n' "$1"; }
have() { command -v "$1" >/dev/null 2>&1; }
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT

# ---------------------------------------------------------------- kiểm tra máy
. /etc/os-release
SV="$(gnome-shell --version 2>/dev/null | grep -oE '[0-9]+' | head -1 || true)"
echo "Máy: $PRETTY_NAME, GNOME ${SV:-không thấy}"
[ "${VERSION_ID:-}" = "24.04" ] || echo "Lưu ý: repo làm trên Ubuntu 24.04; bản khác vẫn chạy nhưng có thể lệch vài chỗ."
[ -n "$SV" ] || { echo "Cần chạy trong phiên GNOME."; exit 1; }

# ---------------------------------------------------------------- ứng dụng
if [ "$APPS" = 1 ]; then
  step "Ứng dụng (cần sudo)"
  if ask "Cài gói cơ bản: curl, git, jq, unzip, font Inter, icon Papirus, dconf-cli?"; then
    sudo apt update
    sudo apt install -y curl git jq unzip fonts-inter papirus-icon-theme dconf-cli gnome-shell-extension-prefs
  fi

  if ! dpkg -s ibus-bamboo >/dev/null 2>&1 && ask "Cài bộ gõ tiếng Việt ibus-bamboo (PPA bamboo-engine)?"; then
    sudo apt install -y software-properties-common
    sudo add-apt-repository -y ppa:bamboo-engine/ibus-bamboo
    sudo apt update && sudo apt install -y ibus ibus-bamboo
  fi

  if ! have google-chrome && ask "Cài Google Chrome (bản .deb chính thức, tự thêm kho cập nhật)?"; then
    curl -fsSL https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb -o "$TMP/chrome.deb"
    sudo apt install -y "$TMP/chrome.deb"
  fi

  if ! have code && ask "Cài VS Code (kho Microsoft)?"; then
    sudo install -d -m 0755 /etc/apt/keyrings
    curl -fsSL https://packages.microsoft.com/keys/microsoft.asc | gpg --dearmor > "$TMP/ms.gpg"
    sudo install -m 0644 "$TMP/ms.gpg" /etc/apt/keyrings/packages.microsoft.gpg
    echo "deb [arch=amd64 signed-by=/etc/apt/keyrings/packages.microsoft.gpg] https://packages.microsoft.com/repos/code stable main" \
      | sudo tee /etc/apt/sources.list.d/vscode.list >/dev/null
    sudo apt update && sudo apt install -y code
  fi

  if ! have claude-desktop && ask "Cài Claude desktop (kho downloads.claude.ai)?"; then
    sudo install -m 0644 "$R/apt/claude-desktop-archive-keyring.asc" /usr/share/keyrings/claude-desktop-archive-keyring.asc
    sudo install -m 0644 "$R/apt/claude-desktop.list" /etc/apt/sources.list.d/claude-desktop.list
    sudo apt update && sudo apt install -y claude-desktop
  fi

  for s in teams-for-linux thunderbird; do
    snap list "$s" >/dev/null 2>&1 || { ask "Cài $s (snap)?" && sudo snap install "$s"; } || true
  done
fi

# ---------------------------------------------------------------- tệp cấu hình
step "Chép tệp cấu hình vào \$HOME (bản cũ lưu ở $B)"
cd "$R/files"
find . -type f | while read -r f; do
  rel="${f#./}"; dst="$HOME/$rel"
  # .bashrc/.profile/.zshrc: máy mới (còn bản mặc định của Ubuntu) thì thay; máy có chỉnh riêng thì để bản repo cạnh bên
  case "$rel" in .bashrc|.profile|.zshrc)
    if [ -e "$dst" ] && ! cmp -s "$dst" "/etc/skel/$rel" && ! cmp -s <(sed "s#@HOME@#$HOME#g" "$f") "$dst"; then
      sed "s#@HOME@#$HOME#g" "$f" > "$dst.from-repo"; echo "  giữ ~/$rel (có chỉnh riêng), bản repo ở ~/$rel.from-repo"; continue
    fi;;
  esac
  if [ -e "$dst" ]; then mkdir -p "$B/$(dirname "$rel")"; cp -a "$dst" "$B/$rel"; fi
  mkdir -p "$(dirname "$dst")"
  if grep -Iq . "$f" 2>/dev/null; then sed "s#@HOME@#$HOME#g" "$f" > "$dst"; else cp -a "$f" "$dst"; fi
  if [ -x "$f" ]; then chmod +x "$dst"; fi
done
cd "$R"
echo "  đã chép $(find files -type f | wc -l) tệp"

# GTK4/libadwaita dùng theme Catppuccin qua symlink; con trỏ mặc định
T="$HOME/.themes/catppuccin-mocha-mauve-standard+default/gtk-4.0"
if [ -d "$T" ]; then
  mkdir -p "$HOME/.config/gtk-4.0"
  for x in assets gtk.css gtk-dark.css; do ln -sfn "$T/$x" "$HOME/.config/gtk-4.0/$x"; done
fi
mkdir -p "$HOME/.icons"
ln -sfn "$HOME/.local/share/icons/catppuccin-mocha-mauve-cursors" "$HOME/.icons/catppuccin-mocha-mauve-cursors"
update-desktop-database "$HOME/.local/share/applications" 2>/dev/null || true

# ---------------------------------------------------------------- extension
step "GNOME extensions"
if ask "Tải và cài extension từ extensions.gnome.org (bản hợp GNOME $SV)?"; then
  mkdir -p "$HOME/.local/share/gnome-shell/extensions"
  grep -v '^#' extensions/list.txt | while read -r uuid _ _; do
    if [ -d "$HOME/.local/share/gnome-shell/extensions/$uuid" ]; then echo "  đã có: $uuid"; continue; fi
    if [ -d "extensions/local/$uuid" ]; then
      cp -a "extensions/local/$uuid" "$HOME/.local/share/gnome-shell/extensions/"; echo "  chép từ repo: $uuid"; continue
    fi
    url="$(curl -fsSL "https://extensions.gnome.org/extension-info/?uuid=$uuid&shell_version=$SV" \
      | python3 -I -c 'import json,sys; print(json.load(sys.stdin)["download_url"])' 2>/dev/null || true)"
    if [ -z "$url" ]; then echo "  KHÔNG có bản cho GNOME $SV: $uuid"; continue; fi
    curl -fsSL "https://extensions.gnome.org$url" -o "$TMP/ext.zip" && gnome-extensions install --force "$TMP/ext.zip" && echo "  đã cài: $uuid"
  done
fi

# ---------------------------------------------------------------- dconf
step "Cài đặt GNOME (dconf)"
mkdir -p "$B"
while read -r name path; do
  [ -z "$name" ] && continue
  dconf dump "$path" > "$B/dconf-$name.ini"
  sed "s#@HOME@#$HOME#g" "dconf/$name.ini" | dconf load "$path"
  echo "  $path"
done < dconf-paths.txt
dconf dump /org/gnome/shell/ > "$B/dconf-shell.ini"
dconf load /org/gnome/shell/ < dconf/shell.ini
gsettings set org.gnome.desktop.interface enable-animations true

# ---------------------------------------------------------------- font, prompt
step "Font và prompt"
FD="$HOME/.local/share/fonts"
if ! fc-list : family 2>/dev/null | grep "JetBrainsMono Nerd" >/dev/null && ask "Tải font Nerd JetBrainsMono và CaskaydiaCove (GitHub nerd-fonts)?"; then
  mkdir -p "$FD"
  for n in JetBrainsMono CascadiaCode; do
    curl -fsSL "https://github.com/ryanoasis/nerd-fonts/releases/latest/download/$n.zip" -o "$TMP/$n.zip"
    mkdir -p "$FD/${n}Nerd"; unzip -oq "$TMP/$n.zip" -d "$FD/${n}Nerd"
  done
  fc-cache -f >/dev/null
fi
if [ ! -x "$HOME/.local/bin/starship" ] && ask "Cài Starship prompt vào ~/.local/bin (starship.rs)?"; then
  mkdir -p "$HOME/.local/bin"
  curl -fsSL https://starship.rs/install.sh | sh -s -- -y -b "$HOME/.local/bin"
fi

# ---------------------------------------------------------------- bộ gõ
if have ibus; then ibus restart >/dev/null 2>&1 || true; fi

echo
echo "Xong. Đăng xuất rồi đăng nhập lại để GNOME nạp extension, theme và bộ gõ."
echo "Bản cũ đã lưu ở: $B"
