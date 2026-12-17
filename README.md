# ubuntu-rice

Các tùy biến desktop của mình trên **Ubuntu 24.04, GNOME 46 (Wayland)**: theme Catppuccin Mocha Mauve, icon Papirus-Dark, 15 GNOME extension, hiệu ứng mở/đóng cửa sổ, bộ gõ ibus-bamboo, prompt Starship, hình nền slideshow.

## Dùng thế nào

```bash
./collect.sh     # gom cấu hình hiện tại của máy vào repo (chạy lại mỗi khi đổi gì đó)
./restore.sh     # cài lại lên máy mới; tự sao lưu bản cũ vào ~/.ubuntu-rice-backup-<thời gian>
```

Sau `restore.sh` cần **đăng xuất rồi đăng nhập lại**.

## Có gì trong repo

| Thư mục | Nội dung |
|---|---|
| `files/` | Bản sao đúng cấu trúc `$HOME`: `.bashrc`, `.profile`, `.config/starship.toml`, GTK, theme Catppuccin, con trỏ, hình nền, profile Burn My Windows, launcher đã chỉnh |
| `dconf/` | Cài đặt GNOME: extension, phím tắt, giao diện, bộ gõ, chuột/touchpad, hình nền (danh sách trong `dconf-paths.txt`) |
| `extensions/list.txt` | 15 extension (uuid, phiên bản, link). `restore.sh` tải từ extensions.gnome.org |
| `extensions/local/` | Extension không có trên extensions.gnome.org (clockfmt), giữ mã nguồn |
| `fonts.txt` | Tên font (không chép vì nặng ~155 MB). `restore.sh` tải lại Nerd Font và Inter |

Đường dẫn `/home/<user>` trong tệp được thay bằng `@HOME@`; `restore.sh` đổi về `$HOME` của máy đích.

## Các tùy biến đáng chú ý

- **Hiệu ứng cửa sổ** (Burn My Windows): TV Glitch màu xanh điện. Mở 510 ms, độ nhiễu 4; đóng 800 ms, độ nhiễu 6. Hai profile `0-tv-glitch-mo.conf` / `0-tv-glitch-dong.conf` (tên bắt đầu bằng `0-` để được ưu tiên hơn `rice-aura-glow.conf`). Thunderbird bản snap chạy Wayland không có hiệu ứng đóng, đó là giới hạn của app.
- **VS Code, Claude chạy X11** (`--ozone-platform=x11` trong launcher) để ibus-bamboo gõ tiếng Việt ổn định. Teams (snap) dùng launcher gốc: từ bản 2.35.1 snap tự chạy X11; ép thêm `--ozone-platform=wayland` sẽ làm cửa sổ không mở lại hay thu nhỏ được.
- **Widget desktop** (extension Desktop Widgets / azclock): 3 ô Catppuccin đặc ở góc trái màn hình chính: pin Bluetooth, CPU/RAM/nhiệt độ, đồng hồ thứ ngày tiếng Việt. Số liệu lấy từ `~/.local/bin/rice-bt-battery`, `rice-sysinfo`, `rice-date`. Kéo thả để đổi chỗ (tắt tạm Desktop Icons nếu kéo không được). Gỡ: `gnome-extensions uninstall azclock@azclock.gitlab.com && dconf reset -f /org/gnome/shell/extensions/azclock/`.
- **Pin Bluetooth trên thanh trên** (extension Bluetooth Battery Meter).
- **Giờ kiểu châu Âu**: `LC_TIME=en_DK.UTF-8` trong `environment.d`.
- `enable-animations` được bật lại khi restore (hiệu ứng cửa sổ cần nó).

## Gỡ hiệu ứng cửa sổ, quay về như cũ

```bash
rm ~/.config/burn-my-windows/profiles/0-tv-glitch-mo.conf ~/.config/burn-my-windows/profiles/0-tv-glitch-dong.conf
dconf write /org/gnome/shell/extensions/burn-my-windows/active-profile "'$HOME/.config/burn-my-windows/profiles/rice-aura-glow.conf'"
gsettings set org.gnome.desktop.interface enable-animations false
```

## Không nằm trong repo

Icon Papirus (cài bằng apt), font, mã nguồn các extension có trên extensions.gnome.org, `monitors.xml` (phụ thuộc màn hình), dịch vụ systemd của công việc, mọi khóa/token.
