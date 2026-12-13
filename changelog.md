## v3578-vi-ios-ml22 (35785)

- **Hỗ trợ đa ngôn ngữ (4 ngôn ngữ ngay trong WebUI)**:
  - **Tiếng Việt (VI)** · **English (EN)** · **Русский (RU)** · **简体中文 (ZH)**
  - Nút chuyển nhanh kiểu **iOS Action Sheet** ngay trên thanh tiêu đề + thẻ chọn nhanh trong mục **Nâng cao / Advanced**, chuyển đổi tức thì toàn bộ giao diện, cảnh báo, hộp thoại và báo cáo kiểm tra sức khỏe.
- **Giao diện iOS 18 / Liquid Glass**:
  - Hỗ trợ Tự động / Sáng (iOS Grouped) / Tối (True OLED Black).
  - Thẻ Công suất + Nhiệt độ kiểu Apple Battery Health, lưới widget 2×2, thanh điều hướng kính mờ nổi, iOS Slider, iOS Alert và thông báo kiểu Dynamic Island.
- **Sạch Play Integrity**:
  - Bỏ hoàn toàn thư mục `system/` (`core/bin/vfcs_boost` + `skip_mount` + `customize.sh`) → không mount `/system/bin`.
  - Cô lập `debugfs` trong mount namespace riêng (`unshare -m` + `rprivate`) → không rò rỉ `/sys/kernel/debug` vào `/proc/1/mountinfo`.
- **Trang giới thiệu GitHub Pages mới** với mô phỏng điện thoại tương tác trực tiếp WebUI (4 ngôn ngữ + Sáng/Tối).
