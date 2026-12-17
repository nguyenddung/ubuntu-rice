#!/usr/bin/env bash
# Cài lại toàn bộ tùy biến từ repo này lên máy (Ubuntu 24.04, GNOME 46).
# Tệp đang có trên máy sẽ được sao lưu vào ~/.ubuntu-rice-backup-<thời gian> trước khi ghi đè.
set -euo pipefail

R="$(cd "$(dirname "$0")" && pwd)"
B="$HOME/.ubuntu-rice-backup-$(date +%Y%m%d-%H%M%S)"
ask() { read -r -p "$1 [y/N] " a; [[ "$a" =~ ^[Yy]$ ]]; }

echo "== Chép tệp cấu hình vào \$HOME (bản cũ lưu ở $B)"
cd "$R/files"
find . -type f | while read -r f; do
  rel="${f#./}"; dst="$HOME/$rel"
  # .bashrc/.profile/.zshrc đã có thì không ghi đè (máy có thể có dòng riêng), để bản repo cạnh bên
  case "$rel" in .bashrc|.profile|.zshrc)
    if [ -e "$dst" ] && ! cmp -s <(sed "s#@HOME@#$HOME#g" "$f") "$dst"; then
      sed "s#@HOME@#$HOME#g" "$f" > "$dst.from-repo"; echo "  giữ nguyên ~/$rel, bản repo ở ~/$rel.from-repo"; continue
    fi;;
  esac
  if [ -e "$dst" ]; then mkdir -p "$B/$(dirname "$rel")"; cp -a "$dst" "$B/$rel"; fi
  mkdir -p "$(dirname "$dst")"
  if grep -Iq . "$f" 2>/dev/null; then sed "s#@HOME@#$HOME#g" "$f" > "$dst"; else cp -a "$f" "$dst"; fi
  [ -x "$f" ] && chmod +x "$dst"
done
cd "$R"

# GTK4/libadwaita dùng theme Catppuccin qua symlink
T="$HOME/.themes/catppuccin-mocha-mauve-standard+default/gtk-4.0"
if [ -d "$T" ]; then
  mkdir -p "$HOME/.config/gtk-4.0"
  for x in assets gtk.css gtk-dark.css; do ln -sfn "$T/$x" "$HOME/.config/gtk-4.0/$x"; done
fi
# Con trỏ chuột mặc định
mkdir -p "$HOME/.icons"
ln -sfn "$HOME/.local/share/icons/catppuccin-mocha-mauve-cursors" "$HOME/.icons/catppuccin-mocha-mauve-cursors"
update-desktop-database "$HOME/.local/share/applications" 2>/dev/null || true

echo "== Nạp cài đặt GNOME (dconf)"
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

if ask "Tải và cài GNOME extensions từ extensions.gnome.org?"; then
  SV="$(gnome-shell --version | grep -oE '[0-9]+' | head -1)"
  grep -v '^#' extensions/list.txt | while read -r uuid _ _; do
    if [ -d "$HOME/.local/share/gnome-shell/extensions/$uuid" ]; then echo "  đã có: $uuid"; continue; fi
    if [ -d "extensions/local/$uuid" ]; then
      cp -a "extensions/local/$uuid" "$HOME/.local/share/gnome-shell/extensions/"; echo "  chép từ repo: $uuid"; continue
    fi
    url="$(curl -fsSL "https://extensions.gnome.org/extension-info/?uuid=$uuid&shell_version=$SV" \
      | python3 -I -c 'import json,sys; print(json.load(sys.stdin)["download_url"])' 2>/dev/null || true)"
    if [ -z "$url" ]; then echo "  KHÔNG tìm thấy bản cho GNOME $SV: $uuid"; continue; fi
    tmp="$(mktemp --suffix=.zip)"
    curl -fsSL "https://extensions.gnome.org$url" -o "$tmp" && gnome-extensions install --force "$tmp" && echo "  đã cài: $uuid"
    rm -f "$tmp"
  done
fi

if ask "Cài icon Papirus (apt, cần sudo)?"; then sudo apt install -y papirus-icon-theme; fi

if ask "Tải font Nerd (JetBrainsMono, CaskaydiaCove) và Inter?"; then
  FD="$HOME/.local/share/fonts"; mkdir -p "$FD"
  for n in JetBrainsMono CascadiaCode; do
    tmp="$(mktemp --suffix=.zip)"
    curl -fsSL "https://github.com/ryanoasis/nerd-fonts/releases/latest/download/$n.zip" -o "$tmp"
    mkdir -p "$FD/${n}Nerd"; unzip -oq "$tmp" -d "$FD/${n}Nerd"; rm -f "$tmp"
  done
  sudo apt install -y fonts-inter || true
  fc-cache -f >/dev/null
fi

if [ ! -x "$HOME/.local/bin/starship" ] && ask "Cài Starship prompt vào ~/.local/bin?"; then
  curl -fsSL https://starship.rs/install.sh | sh -s -- -y -b "$HOME/.local/bin"
fi

echo
echo "Xong. Đăng xuất rồi đăng nhập lại để GNOME nạp extension và theme."
echo "Bản cũ đã lưu ở: $B"
