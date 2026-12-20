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
- [x] **M1** Nền móng: menu, di chuyển mượt (nhảy đôi/coyote/buffer), HUD, 1 màn
- [x] **M2** Combat: yêu thú có AI, kiếm khí (đạn), dash né, nhận sát thương, knockback
- [x] **M3** Tu luyện: hấp thu linh khí → đột phá cảnh giới; sát thương tăng theo cảnh giới
- [x] **M4** Cốt truyện + hệ thống hội thoại (đánh chữ + voice blip) + NPC (Túy Kiếm Tiên, Lâm Tố Tố)
- [x] **M5** Art free CC0 Xianxia Pixel Pack: nhân vật animation, parallax depth-of-field 4 lớp,
      tileset, VFX kĩ xảo (chém/kiếm khí/va chạm/đột phá), juice (screen shake, hit-stop,
      particle, squash&stretch, camera lookahead, **dư ảnh/afterimages**), âm thanh (SFX +
      voice-over blip + BGM nhiều track cổ tranh ngũ cung + cue incidental), không khí (cánh đào)
- [x] **M6** Boss Tiên-sa-ngã (AI đuổi/chém/tuyệt kĩ Kiếm Vũ + thanh máu), arena Đoạn Hồn Nhai,
      Game Over, menu nút ngọc, chỉnh âm lượng (lưu cài đặt)
- [x] **M7** Cây Đạo Pháp (skill tree): đột phá được Đạo điểm, 3 nhánh × 3 nút khoá theo cảnh giới,
      mở bằng phím T/Tab hoặc menu tạm dừng (Kiếm Đạo / Thân Pháp / Luyện Thể)
- [ ] **Tiếp theo** Thêm màn/quái, lưu tiến trình (save/load), xuất EXE (ký để qua SAC)

## Công cụ dev (tools/)
- `gen_frames.gd` — dựng SpriteFrames .tres từ frame PNG (chạy: `godot --headless --path . --script res://tools/gen_frames.gd`)
- `gen_audio.gd` — tổng hợp toàn bộ SFX + voice + nhạc (DSP trong GDScript)
- `scripts/_capture.gd` — chụp ảnh kiểm tra (chạy non-headless)
