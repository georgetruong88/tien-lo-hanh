# Tiến độ — Tiên Lộ Hành (autorun 2026-11-27)

## Trạng thái: chơi được end-to-end, polished
Menu → cốt truyện → Màn 1 (Thanh Vân Sơn Lộ) → Linh môn → Màn 2 boss (Đoạn Hồn Nhai) → kết chương.
Chết → màn hình Game Over (tu luyện lại / về menu).

## Chạy
```powershell
& "C:\tools\godot\Godot_v4.7-stable_win64.exe" --path "C:\dev\tien-hiep-game"
```
hoặc `.\run.ps1`. Trong editor: F5.

## Đã hoàn thành
- **Nhân vật** Lý Huyền (kiếm tu) — animation mượt: idle/run/nhảy đôi/chém combo/kiếm khí/lướt/hurt/death.
  Điều khiển platformer chuẩn: coyote time, jump buffer, nhảy ngắn/dài.
- **Combat**: yêu thú có AI (tuần tra → phát hiện → đuổi → đánh có đòn), kiếm khí đạn bay,
  dash né bất tử, knockback, số sát thương bay, sát thương tăng theo cảnh giới.
- **Tu luyện**: hấp thu linh khí → đột phá 9 cảnh giới (Luyện Khí → Độ Kiếp).
- **Cây Đạo Pháp (skill tree)**: mỗi đột phá +2 Đạo điểm (khởi đầu 1). 3 nhánh × 3 nút, khoá theo
  cảnh giới + nút tiên quyết. Kiếm Đạo (lợi kiếm/kiếm khí/xuyên thấu), Thân Pháp (hồi chiêu lướt/
  nhảy ba/lướt bất tử lâu), Luyện Thể (máu/linh lực+hồi/hút máu). Mở bằng phím **T/Tab** hoặc nút
  trong menu tạm dừng (panel tự pause game). Kĩ năng reset theo lượt chơi (như cảnh giới).
- **Boss** Tiên-sa-ngã: AI đuổi/chém/tuyệt kĩ "Kiếm Vũ" (mưa kiếm telegraph), thanh máu boss.
- **Cốt truyện**: lời dẫn + 2 NPC (Túy Kiếm Tiên, Lâm Tố Tố) hội thoại đánh chữ + voice blip.
- **Đồ họa** (free CC0 Xianxia Pixel Pack): nhân vật/quái/boss pixel art, **parallax depth-of-field 4 lớp**
  (mây→núi→chùa→cây gần), tileset tre/đá lam, không khí cánh hoa đào.
- **VFX kĩ xảo**: vệt chém (moon arc), kiếm khí (flying sword), va chạm (ink splash), hồn tan (soul wisp),
  đột phá (ascend), lốc dash (gale vortex), mưa kiếm boss.
- **Juice hiện đại**: screen shake, hit-stop, particle bụi, squash & stretch, camera lookahead, **dư ảnh (afterimages)**.
- **Âm thanh** (tổng hợp 100% bằng code): SFX (nhảy/chạm/chém/kiếm khí/trúng/nhặt), **voice-over blip** theo nhân vật,
  **BGM 3 track** cổ tranh ngũ cung (menu/khám phá/boss, crossfade), **cue incidental** (đột phá/chiến thắng/boss/thua).
- **UI**: HUD khung ngọc, menu/pause/gameover nút ngọc 9-slice, chỉnh âm lượng (lưu cài đặt), fade chuyển cảnh.

## Còn lại (gợi ý)
- Xuất EXE: cần cài export templates 4.7 (~1GB) qua editor; EXE chưa ký sẽ bị **Smart App Control** chặn
  → cần ký số hoặc dùng bản portable. Dev chạy từ editor vẫn tốt.
- Thêm màn/quái, lưu tiến trình (save/load), hiệu ứng riêng cho từng kĩ năng mạnh.

## Git
Mỗi milestone 1 commit (xem `git log --oneline`). Art ở `assets/xianxia/` (CC0), nhạc `assets/audio/` (synth).
