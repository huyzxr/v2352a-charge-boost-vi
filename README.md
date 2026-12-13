# Tăng tốc sạc iQOO Z9 Turbo (V2352A) · iOS UI Edition

[![Version](https://img.shields.io/badge/Version-v3578--vi--ios-007AFF?style=for-the-badge)](https://github.com/huyzxr/v2352a-charge-boost-vi/releases/latest)
[![Device](https://img.shields.io/badge/Device-iQOO%20Z9%20Turbo%20(V2352A)-34C759?style=for-the-badge)](https://github.com/huyzxr/v2352a-charge-boost-vi)
[![Play Integrity](https://img.shields.io/badge/Play%20Integrity-Clean%20(No%20%2Fsystem%20mount)-30D158?style=for-the-badge)](https://github.com/huyzxr/v2352a-charge-boost-vi)
[![WebUI Preview](https://img.shields.io/badge/WebUI-Xem%20tr%C6%B0%E1%BB%9Bc%20iOS%20UI-5856D6?style=for-the-badge)](https://huyzxr.github.io/v2352a-charge-boost-vi/)

Module KernelSU / Magisk tăng tốc sạc tối ưu riêng cho **iQOO Z9 Turbo (V2352A · Snapdragon 8s Gen 3 / SM8635)**, đã **Việt hóa 100%**, thiết kế lại hoàn toàn WebUI theo phong cách **iOS 18 / Liquid Glass** và tối ưu sạch cho **Play Integrity**.

> **Xem trước trực tiếp WebUI phong cách iOS:** [https://huyzxr.github.io/v2352a-charge-boost-vi/](https://huyzxr.github.io/v2352a-charge-boost-vi/)

---

## Điểm nổi bật

- **Giao diện WebUI chuẩn iOS 18 / Liquid Glass**:
  - Hỗ trợ **Tự động / Sáng (iOS Light) / Tối (True OLED Black)** kèm nút đổi giao diện nhanh ngay trên thanh tiêu đề.
  - Thẻ **Công suất & Nhiệt độ** kiểu Apple Battery Health, lưới widget 2×2 thời gian thực, thanh điều hướng kính mờ nổi (floating glass capsule), thanh trượt `iOS Slider`, hộp thoại `UIAlertController` và thông báo nổi kiểu **Dynamic Island**.
  - Việt hóa 100% WebUI, menu phím âm lượng (`action.sh`), nhật ký, chẩn đoán và script gỡ cài đặt.
- **Sạch cho Play Integrity**:
  - Loại bỏ hoàn toàn thư mục `system/` (chuyển lõi sang `core/bin/vfcs_boost` + thêm `skip_mount`) → **không tạo OverlayFS / Magic Mount đè `/system/bin`**.
  - Cô lập lệnh gắn `debugfs` bằng **mount namespace riêng** (`unshare -m` + `rprivate`) → chỉ tiến trình module truy cập `pmic-votable`, không rò rỉ `/sys/kernel/debug` ra `/proc/1/mountinfo`.
- **Tối ưu phần cứng máy V2352A & an toàn pin**:
  - Đọc chuẩn trần dòng DT của máy (`14100 mA`), tiêm trực tiếp kênh `DCHG_FCC`.
  - 3 chế độ sạc (**Mạnh / Êm dịu / Nguyên bản**), giới hạn dòng tổng, 5 phân đoạn dòng theo mức pin (SOC), kiểm soát nhiệt độ 2 nguồn độc lập (bo mạch + pin), mức pin ngừng can thiệp tùy chỉnh (`40%–100%`), tạm dừng nhanh và khôi phục nguyên bản một chạm.
  - Hỗ trợ kiểm tra mức chiếm CPU một chạm và xuất gói chẩn đoán ra `/sdcard/Download`.

---

## Tải về & Cài đặt

1. Tải tệp `.zip` mới nhất tại mục **[Releases](https://github.com/huyzxr/v2352a-charge-boost-vi/releases/latest)** (`v2352a_charge_boost_v3578_vi_ios.zip`).
2. Cài đặt (flash) trong **KernelSU / SukiSU / APatch / Magisk**.
3. **Khởi động lại thiết bị**.
4. Mở **WebUI** trong trình quản lý module (hoặc bấm nút **Action** để chọn chế độ bằng phím âm lượng).
   - Nếu trước đó bạn từng chuyển về **Nguyên bản**, hãy vào tab **Sạc** chọn lại **Mạnh** hoặc **Êm dịu**.

---

## Chẩn đoán qua dòng lệnh (Root)

```sh
sh /data/adb/modules/v2352a_charge_boost/core/bin/vfcs_boost {status|getjson|table|votdiag|health|debugdump}
```

## An toàn & Gỡ cài đặt

- Toàn bộ chỉ thao tác userspace (`sysfs` / `debugfs`), không sửa phân vùng hệ thống.
- Gỡ module trong KernelSU / Magisk sẽ tự động kích hoạt `uninstall.sh` để trả `fchg_fcc_ma = 0`, nhả `force_active = 0` và dọn sạch tệp tạm.
