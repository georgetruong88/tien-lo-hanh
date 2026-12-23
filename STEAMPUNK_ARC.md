# Arc Cơ Quan Môn — steampunk tiên hiệp (12/2026)

## Ý tưởng
Cơ Quan Môn — môn phái bỏ con đường tu luyện chậm chạp, chế **linh cơ** (máy móc chạy bằng
linh thạch) theo cơ quan thuật (truyền thống Mặc gia / Lỗ Ban). Chúng chiếm Hàn Phong Lĩnh,
khoan hút **linh mạch** của núi để nuôi máy. "Ma khí" ở rừng tre (màn 8) thực ra là
**khí thải linh lực** từ công xưởng hút mạch — retcon gọn, cốt truyện cũ không đổi.

## Phạm vi (chốt với chủ game 23/12)
Arc 2 màn giữa-cuối game, KHÔNG retheme toàn bộ. Màu cổ trang các màn khác giữ nguyên —
tương phản "tiên cảnh vs máy móc" là một beat cốt truyện.

- **Màn 7**: "Hàn Phong Lĩnh" → **"Thiết Phong Quan"** — tiền đồn cơ quan trên đỉnh gió lạnh.
  Ống đồng chạy dọc vách đá, bánh răng quay trên gờ, ống xả hơi (hazard mới), đội khôi lỗi
  phục kích trong lòng chảo. Đệ tử chạy nạn cảnh báo ở đầu màn.
- **Màn 8**: "Ma Khí Sâm Lâm" → **"Linh Hư Cơ Xưởng"** — công xưởng hút linh mạch giữa rừng
  tàn. Trời tím = khí thải; ống khói + máy hút mạch silhouette ở hậu cảnh; elite nhuộm đồng.
  Cuối màn: mini-boss **Thiết Cự Linh** (golem đồng) gác cổng.

## Quái cơ quan (chassis = mob có sẵn trong Xianxia Pixel Pack, đủ 5 anim)
| Tên | Chassis | Vai trò |
|---|---|---|
| Khôi Lỗi | paperdoll | lính cơ bản — búp bê cơ quan |
| Cơ Giáp Binh | soldier | lính nặng, đi tuần |
| Mộc Diên | thunderbird | bay (diều gỗ Lỗ Ban) |
| Thiết Cự Linh | golem | elite / mini-boss màn 8 |

Xử lý "máy": `Enemy.mechanical = true` → tint đồng thau, trúng đòn toé TIA LỬA + clank
(không mực), chết nổ BÁNH RĂNG + hơi nước (không hồn phách — máy không có hồn), thân xì
hơi định kỳ. Chất tiên hiệp giữ nguyên ở người chơi.

## Art: THUẦN PROCEDURAL (Mech.gd)
Đã thử pack ngoài (GameCraftErik 32×32, royalty-free, ở vendor/steampunk) — QUÁ thô so với
Xianxia Pack → chỉ để tham khảo, không dùng trong game. Tự vẽ bằng Image per-pixel:
bánh răng (răng + nan hoa + lỗ trục, 3 tông đồng thau quantize), ống đồng (đinh tán),
đồng hồ áp suất (kim dao động), xi lanh piston. Palette đồng: #E8C570 / #B08D3F / #7A5C2F /
#4A3820, đồng đỏ accent, gang xám cho khung.

## Hazard mới: ỐNG XẢ HƠI (SteamVent)
Chu kỳ: rò nhẹ → TELEGRAPH 0.7s (đèn ĐỎ sáng + hiss — đỏ = nguy hiểm, đúng luật màu) →
PHỤT 0.9s (cột hơi cao ~140px, 12 dmg + hất lên). Lệch pha từng ống để tạo nhịp platforming.

## Âm thanh (gen_audio.gd mở rộng)
SFX: `clank` (trúng máy), `steam_hiss` (telegraph/xì), `gear_break` (máy chết),
`piston` (ambient). BGM mới `machine`: nền "dark" + bộ gõ kim loại nhịp máy (guzheng vẫn chủ đạo).

## Thứ tự làm + commit
1. Mech.gd (kit art) + Enemy.mechanical + SteamVent → commit
2. Retheme L7 (nền, props, quái, NPC, title) + verify → commit
3. Retheme L8 + mini-boss Thiết Cự Linh + verify → commit
4. Audio steampunk + polish → commit
