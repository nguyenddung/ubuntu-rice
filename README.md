<div align="center">

# ubuntu-rice

**Desktop Ubuntu tông tím Catppuccin Mocha: thanh trên nổi, dock dưới đáy, cửa sổ bo góc,<br>hiệu ứng nhiễu TV khi mở/đóng, widget trên hình nền và gõ tiếng Việt mượt.**

![Ubuntu](https://img.shields.io/badge/Ubuntu-24.04.5_LTS-E95420?style=for-the-badge&logo=ubuntu&logoColor=white)
![GNOME](https://img.shields.io/badge/GNOME-46_Wayland-4A86CF?style=for-the-badge&logo=gnome&logoColor=white)
![Theme](https://img.shields.io/badge/Catppuccin-Mocha_Mauve-CBA6F7?style=for-the-badge&labelColor=1E1E2E)
![Extensions](https://img.shields.io/badge/Extensions-21-A6E3A1?style=for-the-badge&labelColor=1E1E2E)

</div>

## Cài lại trong 2 lệnh

```bash
git clone https://github.com/nguyenddung/ubuntu-rice.git ~/code/ubuntu-rice
cd ~/code/ubuntu-rice && ./restore.sh
```

Chạy được trên **máy Ubuntu 24.04 mới cài**. `restore.sh` làm lần lượt, hỏi trước từng bước:

1. Cài ứng dụng: gói cơ bản, Papirus, font Inter, **ibus-bamboo** (PPA), **Chrome**, **VS Code**, **Claude desktop**, **Teams** và **Thunderbird** (snap). App nào có rồi thì bỏ qua.
2. Chép cấu hình vào `$HOME`. `.bashrc`/`.profile` còn là bản mặc định thì thay luôn; nếu đã chỉnh riêng thì giữ, bản của repo để cạnh bên (`.bashrc.from-repo`).
3. Tải 17 extension đúng phiên bản GNOME đang chạy.
4. Nạp cài đặt GNOME, bật hoạt ảnh.
5. Tải font Nerd, cài Starship.

Mọi tệp sắp bị ghi đè được sao lưu vào `~/.ubuntu-rice-backup-<thời gian>`. Xong thì **đăng xuất rồi đăng nhập lại**.

```bash
./restore.sh -y        # đồng ý hết, không hỏi
./restore.sh --config  # chỉ khôi phục cấu hình, không cài ứng dụng
```

Đổi gì trên máy thì cập nhật repo:

```bash
./collect.sh && git add -A && git commit -m "Cập nhật tùy biến" && git push
```

## Máy

| | |
|---|---|
| Hệ điều hành | Ubuntu 24.04.5 LTS, kernel 7.0 |
| Desktop | GNOME Shell 46, Wayland |
| Máy | HP ProBook 440 G11, Intel Core Ultra 7 155H (22 luồng), 16 GB RAM |
| Đồ họa | Intel Graphics (Meteor Lake) |
| Màn hình | 2560×1440 (chính) + 1920×1200 (laptop) |
| Shell | Bash + Starship |

## Giao diện

| Phần | Dùng gì |
|---|---|
| Theme GTK | `catppuccin-mocha-mauve-standard+default` (GTK3, và GTK4/libadwaita qua symlink) |
| Icon | Papirus-Dark |
| Con trỏ | Catppuccin Mocha Mauve |
| Font | Inter 11 (giao diện), CaskaydiaCove Nerd Font Mono 12 (terminal), JetBrainsMono Nerd Font (widget) |
| Hình nền | Slideshow 8 ảnh tím đêm trong `.local/share/backgrounds/rice` |
| Màu | nền `#1e1e2e` · chữ `#cdd6f4` · tím `#cba6f7` · xanh `#89b4fa` · lá `#a6e3a1` · cam `#fab387` · hồng `#f38ba8` |

## Extension (21)

| Nhóm | Extension | Làm gì |
|---|---|---|
| Thanh trên | **Open Bar** | Thanh trên kiểu nổi, cao 30, nền tối |
| | **Hide Top Bar** | Tự ẩn thanh trên khi cửa sổ chạm vào |
| | **Vitals** | CPU, RAM, nhiệt độ trên thanh |
| | **Media Controls** | Điều khiển nhạc trên thanh |
| | **Clipboard Indicator** | Lịch sử copy/paste |
| | **clockfmt** | Định dạng đồng hồ (mã nguồn giữ trong `extensions/local/`) |
| | **Bluetooth Battery Meter** | % pin tai nghe, bàn phím, chuột Bluetooth |
| | **Ubuntu AppIndicators** | Icon khay hệ thống của app |
| Dock | **Ubuntu Dock** | Đặt dưới đáy màn hình |
| | **Blur my Shell** | Làm mờ thanh trên, dock, Overview |
| Cửa sổ | **Rounded Window Corners** | Bo góc mọi cửa sổ |
| | **Burn My Windows** | Hiệu ứng mở/đóng TV Glitch xanh điện |
| | **Compiz Windows Effect** | Cửa sổ dẻo khi kéo |
| | **Compiz Magic Lamp** | Thu nhỏ kiểu đèn thần |
| | **Desktop Cube** | Chuyển workspace dạng khối lập phương |
| | **Tiling Assistant** | Chia đôi, chia góc màn hình |
| Desktop | **Desktop Widgets** | 3 widget trên hình nền (xem dưới) |
| | **Desktop Icons** | Icon trên desktop |
| | **Custom Hot Corners** | Góc dưới phải: hiện desktop |
| Tiện ích | **ddterm** | Terminal thả xuống kiểu Quake |
| | **User Themes** | Cho phép theme Shell tùy chỉnh |

Danh sách kèm phiên bản và link: [`extensions/list.txt`](extensions/list.txt).

## Hiệu ứng mở/đóng cửa sổ

Burn My Windows, hiệu ứng **TV Glitch** màu xanh điện `rgb(100, 160, 255)`:

| | Thời lượng | Độ nhiễu | Tốc độ |
|---|---|---|---|
| Mở | 510 ms | 4 | 3 |
| Đóng | 800 ms | 6 | 3 |

Hai profile `0-tv-glitch-mo.conf` và `0-tv-glitch-dong.conf`; tên bắt đầu bằng `0-` để được ưu tiên hơn profile cũ. Mở và đóng để riêng vì TV Glitch khi đóng chỉ co cửa sổ ở nửa sau thời lượng, nên đóng 800 ms thì phần co nhìn rõ khoảng 400 ms. Thunderbird bản snap chạy Wayland không có hiệu ứng đóng, đó là giới hạn của app.

## Widget trên hình nền

Ba ô Catppuccin bo góc ở góc trái màn hình chính, kéo thả để đổi chỗ:

| Ô | Hiện | Script |
|---|---|---|
| Pin Bluetooth | Từng thiết bị đang kết nối, thanh ▰▰▰▱ đổi màu theo mức pin | `~/.local/bin/rice-bt-battery`, 30 giây |
| Hệ thống | CPU, RAM, nhiệt độ CPU | `~/.local/bin/rice-sysinfo`, 3 giây |
| Đồng hồ | Thứ, giờ lớn màu tím, ngày tiếng Việt | `~/.local/bin/rice-date` |

## Gõ tiếng Việt (ibus-bamboo)

- Telex, chế độ **Pre-edit (có gạch chân)** cho mọi app, ghi rõ cho Chrome và Teams trong `.config/ibus-bamboo/ibus-bamboo.config.json`. Chế độ này không bị tự xóa chữ trên Chrome và Teams.
- VS Code và Claude chạy X11 (`--ozone-platform=x11` trong launcher) để gõ ổn định.
- Teams (snap 2.35.1 trở lên) tự chạy X11, dùng launcher gốc. Đừng ép thêm `--ozone-platform=wayland`: cửa sổ sẽ mất nút thu nhỏ và không mở lại được.
- Đổi chế độ gõ cho một app: bấm vào ô gõ, nhấn **Shift + ~**, chọn chế độ.

## Khác

- Giờ kiểu châu Âu: `LC_TIME=en_DK.UTF-8` trong `.config/environment.d`.
- Prompt Starship nhiều màu Catppuccin: `.config/starship.toml`.
- `enable-animations` phải bật thì mới có hiệu ứng cửa sổ.

## Cấu trúc repo

```
collect.sh          gom cấu hình từ máy vào repo
restore.sh          cài lại lên máy, có sao lưu
dconf-paths.txt     các nhánh dconf được lưu
dconf/              cài đặt GNOME: extension, phím tắt, giao diện, bộ gõ, chuột, hình nền
files/              bản sao đúng cấu trúc $HOME (đường dẫn nhà ghi là @HOME@)
extensions/         danh sách extension, mã nguồn extension không có trên extensions.gnome.org
fonts.txt           tên font (restore.sh tải lại)
apt/                khóa công khai và nguồn apt của Claude desktop
```

Không lưu trong repo: icon Papirus (cài bằng apt), font (~155 MB), mã nguồn extension có trên extensions.gnome.org, `monitors.xml`, khóa và token.

## Gỡ từng phần

```bash
# Hiệu ứng cửa sổ: về profile cũ, tắt hoạt ảnh
rm ~/.config/burn-my-windows/profiles/0-tv-glitch-{mo,dong}.conf
dconf write /org/gnome/shell/extensions/burn-my-windows/active-profile "'$HOME/.config/burn-my-windows/profiles/rice-aura-glow.conf'"
gsettings set org.gnome.desktop.interface enable-animations false

# Widget trên hình nền
gnome-extensions uninstall azclock@azclock.gitlab.com
dconf reset -f /org/gnome/shell/extensions/azclock/
rm ~/.local/bin/rice-{bt-battery,sysinfo,date}

# Pin Bluetooth trên thanh
gnome-extensions uninstall Bluetooth-Battery-Meter@maniacx.github.com
```
