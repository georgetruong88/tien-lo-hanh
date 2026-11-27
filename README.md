# Tiên Lộ Hành (仙路行 — Con Đường Tiên)

Game **tiên hiệp side-scrolling 2D platformer** làm bằng **Godot 4.7**, lấy cảm hứng cấu
trúc & cảm giác điều khiển từ *Disney's Hercules*.

> Thiếu niên **Lý Huyền** mang trong mình linh căn của một vị tiên sa ngã. Từ phàm nhân,
> chàng phải tu luyện qua từng cảnh giới, vượt thử thách sườn núi Thanh Vân, đánh bại yêu
> thú và Ma Tôn để phi thăng — giành lại vị trí của mình nơi Thiên giới.

## Điều khiển
| Phím | Hành động |
|---|---|
| A / D hoặc ← / → | Di chuyển |
| Space / W / ↑ | Nhảy (nhảy đôi) |
| J / X | Vung kiếm (cận chiến) |
| K / C | Bắn kiếm khí (tốn Linh lực) |
| L / Shift | Lướt / né đòn (bất tử ngắn) |
| E / Enter | Tương tác |
| Esc / P | Tạm dừng |

## Hệ thống
- **Cảnh giới tu luyện:** Luyện Khí → Trúc Cơ → Kim Đan → Nguyên Anh → Hóa Thần → Luyện Hư
  → Hợp Thể → Đại Thừa → Độ Kiếp. Hấp thu **linh khí** để đột phá; mỗi lần đột phá tăng
  Khí huyết & Linh lực (mạnh dần như Hercules).
- **Chỉ số:** Khí huyết (HP), Linh lực (Qi), Linh thạch (tiền tệ).

## Chạy game
Từ Godot editor: mở thư mục này, nhấn **F5**.
Hoặc dòng lệnh:
```powershell
& "C:\tools\godot\Godot_v4.7-stable_win64.exe" --path "C:\dev\tien-hiep-game"
```
Hoặc chạy nhanh: `.\run.ps1`

## Cấu trúc
```
project.godot        cấu hình dự án + autoload
scripts/
  Game.gd            singleton: input, chỉ số, cảnh giới, chuyển màn
  Player.gd          nhân vật: di chuyển/nhảy/đánh/kiếm khí/lướt
  Enemy.gd           yêu thú tuần tra
  QiBlast.gd         đạn kiếm khí
  Pickup.gd          linh khí / đan dược / linh thạch
  HUD.gd             thanh HP/Qi/cảnh giới
  LevelBase.gd       khung màn chơi dùng chung
  Level01.gd         Màn 1: Thanh Vân Sơn Lộ
scenes/              các scene (.tscn) mỏng, logic nằm ở script
assets/              sprites / backgrounds / ui / audio / fonts (free assets)
```

## Lộ trình
- [x] **M1** Nền móng: menu, di chuyển, HUD, 1 màn chạy được
- [~] **M2** Combat: kẻ địch, kiếm khí, dash, nhận sát thương
- [ ] **M3** Hệ thống tu luyện mở skill theo cảnh giới
- [ ] **M4** Cốt truyện + hội thoại + NPC sư phụ
- [ ] **M5** Thay art bằng free assets tiên hiệp (phong cách Disney)
- [ ] **M6** Boss, nhiều màn, âm thanh, xuất EXE
