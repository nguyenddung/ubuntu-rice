#!/usr/bin/env bash
# Gom cấu hình tùy biến hiện tại của máy vào repo này.
# Chạy lại bất cứ lúc nào để cập nhật repo theo máy: ./collect.sh && git diff
set -euo pipefail

R="$(cd "$(dirname "$0")" && pwd)"
F="$R/files"   # bản sao theo đúng cấu trúc thư mục $HOME

# Đường dẫn tuyệt đối /home/<user> được thay bằng @HOME@, restore.sh sẽ đổi ngược lại.
homeify() { sed -i "s#$HOME#@HOME@#g" "$1"; }

copy() { # copy <đường dẫn tương đối trong $HOME>
  local src="$HOME/$1" dst="$F/$1"
  if [ ! -e "$src" ]; then echo "  bỏ qua (không có): ~/$1"; return; fi
  mkdir -p "$(dirname "$dst")"
  rm -rf "$dst"
  cp -aL "$src" "$dst"
  find "$dst" -type f | while read -r f; do grep -Iq . "$f" 2>/dev/null && homeify "$f"; done || true
  echo "  ~/$1"
}

echo "== Tệp cấu hình"
rm -rf "$F"; mkdir -p "$F"
while read -r p; do [ -n "$p" ] && [ "${p:0:1}" != "#" ] && copy "$p"; done <<'EOF'
# shell, prompt
.bashrc
.profile
.zshrc
.config/starship.toml
# GTK, theme, icon, cursor
.config/gtk-3.0/settings.ini
.themes/catppuccin-mocha-mauve-standard+default
.themes/catppuccin-mocha-mauve-standard+default-hdpi
.themes/catppuccin-mocha-mauve-standard+default-xhdpi
.local/share/icons/catppuccin-mocha-mauve-cursors
# hình nền slideshow
.local/share/backgrounds/rice
# định dạng giờ, bộ gõ
.config/environment.d/50-rice-time.conf
.config/ibus-bamboo/ibus-bamboo.macro.text
.config/ibus-bamboo/ibus-bamboo.config.json
# hiệu ứng cửa sổ Burn My Windows
.config/burn-my-windows/profiles
# widget desktop (Desktop Widgets/azclock): script lấy số liệu cho từng ô
.local/bin/rice-bt-battery
.local/bin/rice-sysinfo
.local/bin/rice-date
# launcher đã chỉnh (VS Code/Claude chạy X11 cho ibus-bamboo)
.local/share/applications/com.microsoft.VSCode.desktop
.local/share/applications/com.anthropic.Claude.desktop
EOF

# Bỏ các dòng riêng tư khỏi bản .bashrc trong repo. Mẫu cần bỏ nằm trong .private-strip.sed
# (tệp sed, không đưa lên git, chỉ có trên máy này).
[ -f "$R/.private-strip.sed" ] && sed -i -f "$R/.private-strip.sed" "$F/.bashrc"
cat -s "$F/.bashrc" > "$F/.bashrc.tmp" && mv "$F/.bashrc.tmp" "$F/.bashrc"

echo "== dconf (cài đặt GNOME)"
D="$R/dconf"; rm -rf "$D"; mkdir -p "$D"
while read -r name path; do
  [ -z "$name" ] && continue
  dconf dump "$path" > "$D/$name.ini"
  homeify "$D/$name.ini"
  echo "  $path -> dconf/$name.ini"
done < "$R/dconf-paths.txt"
# Ở /org/gnome/shell/ chỉ lấy vài khóa (bỏ lịch sử lệnh, bố cục lưới app...)
{
  echo "[/]"
  for k in enabled-extensions disabled-extensions favorite-apps; do
    v="$(dconf read "/org/gnome/shell/$k")"; [ -n "$v" ] && echo "$k=$v"
  done
} > "$D/shell.ini"
echo "  /org/gnome/shell/ (enabled-extensions, favorite-apps) -> dconf/shell.ini"

echo "== GNOME extensions"
E="$R/extensions"; rm -rf "$E"; mkdir -p "$E/local"
{
  echo "# uuid  version  url   (extension cài ở ~/.local/share/gnome-shell/extensions)"
  for d in "$HOME"/.local/share/gnome-shell/extensions/*/; do
    python3 -I - "$d/metadata.json" <<'PY'
import json, sys
m = json.load(open(sys.argv[1]))
print(m["uuid"], m.get("version", "-"), m.get("url", "-"))
PY
  done
} > "$E/list.txt"
# Extension không có trên extensions.gnome.org thì giữ luôn mã nguồn
for u in clockfmt@hieubui2409.github.io; do
  [ -d "$HOME/.local/share/gnome-shell/extensions/$u" ] && cp -a "$HOME/.local/share/gnome-shell/extensions/$u" "$E/local/"
done
echo "  $(grep -vc '^#' "$E/list.txt") extension -> extensions/list.txt"

echo "== Font, icon (chỉ ghi tên, không chép vì quá nặng)"
ls "$HOME/.local/share/fonts" > "$R/fonts.txt" 2>/dev/null || true
echo "  fonts.txt: $(tr '\n' ' ' < "$R/fonts.txt")"

echo "== Kho apt của Claude desktop (khóa công khai)"
mkdir -p "$R/apt"
cp /usr/share/keyrings/claude-desktop-archive-keyring.asc /etc/apt/sources.list.d/claude-desktop.list "$R/apt/" 2>/dev/null || echo "  bỏ qua (không có)"

echo "Xong. Xem thay đổi: git -C \"$R\" status"
