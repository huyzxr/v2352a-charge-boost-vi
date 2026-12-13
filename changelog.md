## v3578-vi-ios (35783)

- **Thiết kế lại toàn bộ WebUI theo phong cách iOS 18 / Liquid Glass**:
  - Hỗ trợ chế độ Sáng (iOS Light), Tối (OLED Black) và Tự động theo hệ thống (có nút đổi nhanh ngay thanh tiêu đề).
  - Bố cục Inset Grouped Cards, thẻ công suất + nhiệt độ nổi bật, lưới thông số 2×2 kiểu Widget iOS, thanh điều hướng kính mờ nổi, thanh trượt iOS Slider, thông báo Dynamic Island và hộp thoại chuẩn iOS Alert.
  - Bổ sung chế độ xem trước trực tiếp trên trình duyệt cho trang GitHub Pages (tự động dùng dữ liệu thật khi mở trong KernelSU).
- **Sạch Play Integrity**:
  - Xóa thư mục `system/` (dùng `core/bin/vfcs_boost` + `skip_mount` + `customize.sh`) để không mount `/system/bin`.
  - Cô lập `debugfs` bằng `unshare -m` + `rprivate` để không rò rỉ vào global mountinfo.
- **Việt hóa 100%** toàn bộ WebUI, `module.prop`, `action.sh`, `service.sh`, `logdump.sh`, `uninstall.sh` và `vfcs_boost`.
- **Hỗ trợ cập nhật trực tiếp** qua `updateJson` từ GitHub.
