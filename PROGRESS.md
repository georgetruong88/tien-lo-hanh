# Tiến độ — Tiên Lộ Hành (autorun 2026-11-27)

## Trạng thái: chơi được end-to-end, 10 MÀN, polished + ARC STEAMPUNK (12/2026)
Menu → cốt truyện → 10 màn: Thanh Vân Sơn Lộ (tutorial) → Trúc Lâm U Cốc → Thạch Kiều Vạn Trượng
(yêu điểu bay) → Hồng Nhai Đạo (cương thi, bậc thang) → Cổ Tự Hoang Phế (elite thụ yêu + Lâm Tố Tố)
→ Vân Hải Phi Đạo (đảo mây) → Hàn Phong Lĩnh (phục kích) → Ma Khí Sâm Lâm (elite tím) → Thiên Thê
(gauntlet + sư phụ dặn dò) → Đoạn Hồn Nhai (boss) → kết chương. 4 bộ nền + 4 bộ terrain, quái scale
HP/damage theo màn, yêu điểu bay lượn (Enemy.flies), elite nhuộm tint.
Chết → Game Over (tu luyện lại ĐÚNG màn đang chơi / về menu).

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
- **Animation khớp đòn** (12/2026): tiếng bước chân đúng frame chân chạm đất (frame 0/6 vòng chạy),
  nhịp bước theo tốc độ thật (người + quái — đuổi nhanh thì bước nhanh, hết trượt chân);
  hitbox chém của người chơi bật đúng frame kiếm vươn hết (0.09s thay vì 0.18s);
  quái/boss kéo giãn clip attack để frame vồ/chém rơi đúng lúc hitbox bật (telegraph giữ nguyên).
  **Fix bug**: đòn cắn của mob xưa nay không bao giờ trúng (bật hitbox từ timer → overlap chưa sync,
  cần chờ 2 physics frame) — máu mất trước giờ toàn do chạm thân. Đã đo lại cân bằng: đánh trả mất
  ~12 máu/con sói, đứng yên chịu trận ~7 máu/s → giữ nguyên damage/cooldown.
- **Visual readability** (12/2026): ấn Kiếm Vũ đặt đúng mặt đất người chơi đứng + sát thương check cả y
  (trước: ấn vẽ theo tầng của boss, đòn tính theo x — "mưa kiếm vô hình" khi khác tầng);
  lớp vẽ chuẩn: dư ảnh/bụi < ấn nguy hiểm (z5) < nhân vật (z10) < VFX đòn (z20);
  một màu một nghĩa: đỏ dành riêng nguy hiểm (ấn/máu boss/trúng đòn), đan dược đổi vàng kim.
- **HUD**: tùy chọn cỡ 70–130% (slider trong pause menu, lưu settings.cfg; cụm trái/phải neo góc
  riêng nên không tràn mép). **Fix bug cũ**: texture bar 399px render nguyên cỡ trong khung 320px
  → máu đầy chỉ hiện ~80%, thanh Tu vi tràn mép phải. Giờ máu đầy hiện đầy thật.
- **First-session polish**: phím đóng hội thoại (J/Space/E) không "lọt" thành chém/nhảy/mở lại thoại
  NPC (Dialogue giữ pause 1 frame + NPC chặn mở lại 3 frame); chết → "Tu luyện lại" vào thẳng
  gameplay, không bắt xem lại lời dẫn (cờ `intro_seen` theo phiên, ván mới từ menu vẫn xem).
- **Level design**: rơi hố respawn tại chỗ đứng vững gần nhất (+1s bất tử) thay vì về đầu màn —
  hết cảnh rơi ở hố cuối phải đi lại 2/3 màn. Lưu ý kỹ thuật: `is_on_floor()` là cache nên vị trí
  an toàn chỉ ghi khi không dịch chuyển đột ngột (chống teleport ghi bẩn).
- **Nền tảng "nhìn/cảm đúng"** (12/2026, audit toàn diện): physics interpolation (hết giật 60Hz
  trên màn 107Hz, camera chuyển physics tick), font pixel LanaPixel toàn game (hỗ trợ tiếng Việt,
  CC BY 4.0 — lưu ý chữ Đ cỡ nhỏ hơi giống B), menu chính dùng parallax tranh vẽ trôi chậm.
- **Âm thanh thiết kế lại**: SFX tổng hợp giàu (bandpass-sweep whoosh cho chém, thump trống cho
  tiếp đất/trúng đòn, transient click, hurt nghịch âm nửa cung); tool `gen_audio.gd` in peak/RMS
  — bắt được bug pickup clip (peak 1.03) tồn tại từ đầu.
- **Flashy hiện đại**: VFX năng lượng additive (trừ telegraph + vật cần theo dõi trên nền sáng —
  additive chết trên mây trắng), quái/boss flash trắng bằng shader khi trúng đòn, PointLight2D cho
  pickup/cổng/kiếm khí, screen flash sự kiện lớn, tia lửa va chạm, trail kiếm khí (vàng kim khi có
  Phá Thiên), hiệu ứng riêng theo skill (lõi trắng Lợi Kiếm, vòng vàng nhảy 3, dư ảnh Kim Phong Thân).
- **AI hướng về MC**: NPC quay mặt theo người chơi, quái giữ thế idle nhìn MC khi chờ cooldown,
  boss lướt áp sát khi bị kite (telegraph 0.22s, không cấn thân khi lướt — driver bắt được lỗi này).
- **Khung cảnh theo mô hình Hercules 1997** (đối chiếu screenshot thật từ web): DoF dọc — rank cây
  cao vượt khung + tiền cảnh cột quét qua trước mặt (1.45×) + che sáng đỉnh; đất là DẢI ĐƯỜNG
  **uốn lượn** (heightfield ±16px, collision polygon theo mặt cong, mép khối phẳng giữ gameplay hố),
  silhouette phá bằng cỏ rìa/mép đá/vụn đất, vách phai xuống **biển mây** cuộn chậm; bóng đổ dưới
  chân mọi nhân vật; phối cảnh không khí (xa = tối + lạnh + bớt bão hoà), tiền cảnh sẫm làm khung.
  KHÔNG dùng vignette/overlay toàn khung (gu chủ game).
- **Khung cảnh sống**: cỏ cây lắc gió (shader dịch hàng pixel, gốc neo ngọn đưa, biên độ theo %
  bề rộng texture, gió chung + 2 sine lệch chu kỳ), mây/biển mây/sương tự trôi, god rays texture
  mềm thở, đom đóm linh khí lượn vòng fade in/out.
- **Driver kiểm thử tự lái** (`-s res://scripts/_verify_*.gd`): `_verify_anim.gd` (bước chân + timing
  chém player), `_verify_mob.gd` (đòn quái/boss khớp frame), `_verify_balance.gd` (bot đo độ nặng đòn),
  `_verify_slice.gd` (input hội thoại + retry intro), `_verify_fall.gd` (rơi hố respawn đúng mép),
  `_cap_seal.gd`/`_cap_hud.gd`/`_cap_menu.gd`/`_cap_flashy.gd` (chụp đối chứng telegraph/HUD/menu/VFX).
  Chạy sau mỗi lần chỉnh combat/animation/UI/level để bắt hồi quy.
- **Âm thanh** (tổng hợp 100% bằng code): SFX (nhảy/chạm/chém/kiếm khí/trúng/nhặt), **voice-over blip** theo nhân vật,
  **BGM 3 track** cổ tranh ngũ cung (menu/khám phá/boss, crossfade), **cue incidental** (đột phá/chiến thắng/boss/thua).
- **UI**: HUD khung ngọc, menu/pause/gameover nút ngọc 9-slice, chỉnh âm lượng (lưu cài đặt), fade chuyển cảnh.

## Arc Cơ Quan Môn — steampunk tiên hiệp (12/2026, xem STEAMPUNK_ARC.md)
- **L7 "Thiết Phong Quan"** (cũ: Hàn Phong Lĩnh) + **L8 "Linh Hư Cơ Xưởng"** (cũ: Ma Khí Sâm Lâm) —
  Cơ Quan Môn chiếm đèo, hút linh mạch; "ma khí" tím retcon = khí thải máy. Các màn khác giữ cổ trang.
- **Mech.gd**: kit procedural per-pixel (bánh răng quay/ống đồng+khoen/đồng hồ áp suất kim dao động/
  hơi nước/ống khói + máy hút mạch silhouette hậu cảnh). Pack ngoài (vendor/steampunk) QUÁ thô → bỏ.
- **Hazard mới SteamVent**: rò → telegraph đèn ĐỎ 0.7s + hiss → phụt 0.9s (12 dmg + hất lên), lệch pha.
- **Quái cơ quan** `Enemy.mechanical`: chassis paperdoll(Khôi Lỗi)/soldier(Cơ Giáp Binh)/
  thunderbird(Mộc Diên, bay)/golem(**mini-boss Thiết Cự Linh** L8, HP 420 gác cổng) — trúng đòn
  tia lửa+clank, chết nổ bánh răng (không hồn phách), thân xì hơi. NPC thư sinh chạy nạn dạy luật đèn đỏ.
- **Audio**: SFX clank/steam_hiss/gear_break (hoạ âm không điều hoà); BGM **machine** (bpm 92,
  tick-tock kim loại + chuff hơi làm bộ gõ, ngũ cung thứ) cho L7+L8.
- **Linh Môn redesign** (yêu cầu chủ game): cổng phường ngọc bích — trụ mảnh đầu vàng, xà hếch,
  biển treo ấn sáng, rèm blend thường + tấm sẫm chiều sâu (đọc trên nền mây), vòng bích ngọc xoay.
- Driver mới `_cap_mech.gd` (LEVEL/MX env — chụp vị trí bất kỳ). Verify 12/2026: 10 màn PASS,
  mob/boss contact frame 1 PASS, footstep 4/4, slash 117ms, balance sói baseline không đổi.
- **Fix bug cổ đại** (playtest chủ game bắt được): CẢ pack sprite mob/boss vẽ gốc quay TRÁI
  (soi từng frame) — flip `_dir < 0` cũ ngược cho TOÀN BỘ quái từ M2: sói đuổi MC mà quay lưng.
  Giờ `flip_h = _dir > 0` (Enemy + Boss), cờ `face_right` dự phòng sprite ngoài pack.
  Hitbox không đổi (ăn theo `_dir`, không theo hình).

## Combat mở rộng + PHÁP BẢO (12/2026, yêu cầu chủ game khi playtest)
- **Hạ bàn**: giữ XUỐNG = ngồi (hitbox thân thấp còn 52px, thế lướt frame 0); XUỐNG + LÙI = **THỦ**
  (anim block thật của pack, chặn đòn trước mặt còn 25% dmg, tiếng clank + tia lửa xanh, không choáng).
- **Đòn có hướng**: giữ LÊN (+trái/phải) + Chém = chém thốc lên/chéo lên (hitbox + vệt chém XOAY
  theo hướng — trị yêu điểu); ngồi + Chém = quét thấp. Kiếm khí cũng bắn lên/chéo (QiBlast.setup_vec,
  capsule + sprite xoay theo hướng bay). Action "up" mới (W/Up, tách khỏi jump just_pressed).
- **TUYỆT KĨ mở bằng PHÁP BẢO** (nhặt trong thế giới, lưu save, toast banner + icon pack):
  - 【Trấn Nhạc Ấn】(L3, nhịp cầu cao cuối) → **Lạc Nhạn Trảm**: trên không XUỐNG+Chém — bổ xuống
    1250px/s, chấn động R110 (34 dmg), nảy nhẹ.
  - 【Kiếm Trận Đồ】(L5, sân chùa sau thụ yêu) → **Vạn Kiếm Hộ Thân**: XUỐNG+Kiếm khí (30 linh lực)
    — kiếm trận nổ quanh thân R120 (26 dmg), giải vây.
  - 【Phong Lôi Châu】(L8, mini-boss Thiết Cự Linh rơi — Cơ Quan Môn tịch thu pháp bảo) →
    **Thanh Long Thăng Thiên**: đứng đất LÊN+Chém — vọt lên chém xoáy (3 arc quạt, i-frame 0.3s).
  Chưa có pháp bảo: tổ hợp rơi về đòn thường (chém hướng lên vẫn dùng được — đó là điều khiển gốc).
- Spawn artifact guard: đã thu rồi thì màn không spawn lại; Enemy.drop_artifact cho mini-boss.
- Verify sau combat mở rộng: 10 màn PASS, footstep 4/4, chém 125ms, mob/boss frame 1, slice A/B/C PASS.

## MÀN 15 PHÚT — chương dài (12/2026, yêu cầu chủ game)
- Mỗi màn = CHƯƠNG 4 hồi ~12-15k px, 22-35 quái (kể cả sóng trận), ~15 phút chơi.
- **Hạ tầng** (LevelBase): seg builder con trỏ (`seg_run/gap/isles/steps/plats`, `decorate`,
  `mob_at`); **BIA TRẬN** checkpoint giữa màn (3/màn — chạm: hồi sinh tại đó + 35% máu + đầy
  linh lực; theo PHIÊN, sang màn/ván mới thì xoá); **LINH TUYỀN** hồi đầy 1 lần/màn;
  **TRẬN PHÁP VÂY ĐÁNH** (ArenaZone: tường cột ngọc 2 đầu + 2-3 sóng quái + thưởng phá trận).
- Set piece giữ nguyên chỗ cũ theo chương: NPC, pháp bảo (L3 nhịp cầu cao / L5 sau thụ yêu /
  L8 rơi từ Thiết Cự Linh), ống xả + ống đồng rải đều L7-8, L10 = hành hương 2/3 màn + đấu
  trường kín (cửa trận đóng sau lưng) + bia trận NGAY trước cửa boss.
- Cân bằng: tu vi cần 120 ×1.65/cảnh giới (thu nhập ~4×); đan dược + linh tuyền theo nhịp hồi.
- `_verify_fall` cập nhật theo layout mới (mép hố 2570 L1). 10/10 màn PASS.

## Nhân vật "sống" — reactive/dynamic (12/2026, playtest chủ game: "movements too dull")
- **Player**: nghiêng người theo đà chạy (air nhẹ hơn), nhoài dài theo tốc độ rơi,
  tiếp đất nặng/nhẹ khác nhau (nhún+bụi+rung theo _fall_peak), BẺ LÁI tốc độ cao = trượt
  chân (bụi+nhún+dư ảnh), bụi theo nhịp bước chạy, CHỒM theo nhát chém ngang (+130 vel),
  ngã người theo đòn khi trúng.
- **Enemy**: GIẬT MÌNH khi phát hiện MC (nhảy dựng + "!" vàng + nhún, 1 lần), squash khi
  trúng đòn, ngả người LẤY ĐÀ trong telegraph rồi chồm tới đúng lúc ra đòn (offset tween,
  không đổi timing hitbox — verify mob/boss vẫn frame 1).

## KHINH CÔNG + KUNGFU + BOSS MỖI MÀN + LINH ẢNH + ĐẠO BÀO (12/2026, đêm 23-24/12)
- **Khinh công**: trượt/leo tường (ép vách, giữ LÊN leo — tốn linh lực), đạp tường bật ngược
  (không tốn lượt nhảy), lượn (giữ NHẢY khi rơi); **NGỰ KIẾM PHI HÀNH** (pháp bảo Ngự Kiếm Quyết,
  rơi từ Giao Long L6): LÊN+Lướt trên không — bay tự do 8 hướng, 14 linh lực/s, trúng đòn là rơi.
- **Kungfu** (chiêu phổ từ `C:\dev\kungfu-manuscript` — bộ bagua 24 thế): chuỗi 3 nhịp
  **Thanh Long Xuất Thủy** (chém→đâm lao→hất lên ×1.35), **Yến Tử Xuyên Lâm** (Chém khi lướt —
  đâm xuyên dọc đường), **Thu Phong Tảo Diệp** (ngồi+Chém quét 360 hai bên), popup tên chiêu.
- **Tuyệt kĩ mới**: **Lưu Tinh Cản Nguyệt** (Lưu Tinh Phiến, boss L5: Kiếm khí khi lướt — quạt 3 đạo),
  **Thiên Ngoại Kiếm Vũ** (Kiếm Vũ Quyết, boss L9: trên không XUỐNG+Kiếm khí — mưa kiếm của MC).
- **BOSS CUỐI MỖI MÀN** (Boss.gd tổng quát + BossArena trận môn đỏ): Sói Vương Hắc Phong (triệu sói),
  Quỷ Ảnh U Cốc (bay, loạt cầu), Điểu Vương Phong Vũ (bay, bổ nhào), Cương Thi Vương (sóng chấn),
  Hồ Tiên Cửu Vĩ (sprite boss ninetail), Giao Long Vân Hải (sprite boss jiaolong), Thiết Vệ Nguyên
  Soái (cơ quan, triệu khôi lỗi), Thiết Cự Linh (thăng cấp boss), Kiếm Linh Vương (mưa kiếm),
  Ma Kiếm Tiên. **PHASE 2 cuồng nộ** <50% máu: nhanh ×1.35, hồi chiêu ×0.7, flash đỏ.
- **LINH ẢNH hộ pháp tuyệt kĩ** (yêu cầu chủ game): vòng trận **12 CON GIÁP** (chữ địa chi
  子丑寅卯辰巳午未申酉戌亥 — LanaPixel có chữ Hán — xếp vòng + 2 vành, xoay, cộng màu) +
  **5 LINH THẦN THÚ** hologram (Thanh Long=jiaolong/Bạch Hổ=sói trắng/Chu Tước=thunderbird/
  Huyền Vũ=toad/Kỳ Lân=foxdemon — bóng additive trong suốt hiện sau lưng rồi tan):
  nova=Huyền Vũ+vòng lớn, thăng thiên=Thanh Long, bổ xuống=Bạch Hổ+vòng, mưa kiếm=Chu Tước,
  lưu tinh=Kỳ Lân, ngự kiếm=vòng trận.
- **ĐẠO BÀO theo tiến trình**: điểm = cảnh giới + pháp bảo + tổng bậc kĩ năng → mốc 5/10/16 đổi
  y phục (variant pack swordsman): Lục Vân Đạo Bào (xanh) → Xích Diễm Chiến Bào (đỏ) →
  Huyền Thiên Thánh Y (đen), có popup + trụ sáng khi thay.

## Xuất EXE
Templates 4.7 đã cài. Xuất bằng:
```powershell
& "C:\tools\godot\Godot_v4.7-stable_win64.exe" --headless --path . --export-release "Windows" "build/windows/TienLoHanh.exe"
```
→ `build/windows/TienLoHanh.exe` (~140MB, pck nhúng, chạy độc lập). Preset trong `export_presets.cfg`
(gitignore) đã exclude vendor/_shot/_ref. EXE build tại máy chạy bình thường; đem máy khác có thể bị
Smart App Control soi vì chưa ký số.

## Save/Load (12/2026)
Autosave đầu mỗi màn (`user://save.cfg`: màn + cảnh giới + tu vi + linh thạch + skill).
Menu có nút **Tiếp tục** khi có save. Chết → "Tu luyện lại" khôi phục mốc đầu màn (giữ cảnh giới/
kĩ năng — không về trắng tay như trước, cần thiết khi có 10 màn). "Bắt đầu tu luyện" = ván mới
(save bị ghi đè khi vào Màn 1). Driver test không đụng save thật (guard `_is_test_run` +
backup/restore trong `_verify_save.gd`).

## Còn lại (gợi ý)
- Nhạc riêng theo vùng (tre/đá/mây/ma khí), cân bằng 10 màn theo playtest thật.
- Nén BGM sang OGG cho EXE gọn (~-35MB). Confirm khi bấm "Bắt đầu" lúc đang có save.

## Git
Mỗi milestone 1 commit (xem `git log --oneline`). Art ở `assets/xianxia/` (CC0), nhạc `assets/audio/` (synth).
