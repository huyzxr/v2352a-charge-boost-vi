## v4.2-z9turbo-ios (42000) — Bản thuần iQOO Z9 Turbo (V2352A)

- **Quay về lõi thuần tối ưu riêng 100% cho iQOO Z9 Turbo (`V2352A · Snapdragon 8s Gen 3`)**: loại bỏ hoàn toàn lớp trung gian đa máy để đảm bảo hiệu quả sạc tối đa, phản hồi nhanh, không bị lùi kênh và khớp chuẩn gốc `DCHG_FCC` + trần Device Tree `14100 mA`.
- **Cứng hóa `_dbg_mount()` sạch Play Integrity**: hỗ trợ đầy đủ cả `busybox` lẫn `toybox` (`--make-rprivate` / `-o rprivate`) trong private mount namespace (`unshare -m`), kèm `core/bin/vfcs_boost` + `skip_mount` (0 mount `/system`).
- **Giữ trọn bộ giao diện iOS 18 Liquid Glass · 4 Ngôn ngữ (`VI` / `EN` / `RU` / `ZH`)** cùng thẻ Tác giả `huyzxr (Huy)` & liên kết GitHub ngay trong WebUI.
- **Tự dọn tệp tạm bản đa máy cũ** (`.vivo_orig` / `.univ_orig`) ngay khi cài đặt nâng cấp.

## v3578-vi-ios-ml3 (35786)

- Bổ sung thông tin Tác giả (`huyzxr`) & liên kết GitHub ngay trong WebUI, `action.sh` và `module.prop`.
- Sửa lỗi đơ WebUI do trùng tên biến cục bộ `var tr` với hàm dịch (`_tr()`).
- 4 ngôn ngữ tích hợp sẵn (`VI` / `EN` / `RU` / `ZH`) trong giao diện iOS 18 Liquid Glass.
