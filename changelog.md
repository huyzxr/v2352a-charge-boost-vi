## v3578-vi-ios-ml3 (35786)

- **Bổ sung thông tin Tác giả (`huyzxr`) & liên kết GitHub** ngay trong WebUI (thẻ Giới thiệu + nút mở Repo / Trang chủ + nút sao chép link nhanh), menu phím âm lượng (`action.sh`) và `module.prop`.
- **Sửa lỗi đơ WebUI** do trùng tên biến cục bộ `var tr` với hàm dịch (đổi sang `_tr()` và kiểm thử toàn bộ 4 ngôn ngữ).
- **4 ngôn ngữ tích hợp sẵn** (`VI` / `EN` / `RU` / `ZH`) chuyển đổi tức thì ngay trong giao diện **iOS 18 / Liquid Glass**.
- **Sạch Play Integrity**: không mount `/system` (`core/bin/vfcs_boost` + `skip_mount` + `customize.sh`) + cô lập `debugfs` trong mount namespace riêng (`unshare -m` + `rprivate`).
