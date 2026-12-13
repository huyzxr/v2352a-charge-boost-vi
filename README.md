<div align="center">

# ⚡ iQOO Z9 Turbo Charge Boost
### **iOS 18 Liquid Glass UI · 4 Languages (VI / EN / RU / ZH) · Play Integrity Clean**

<p>
  <a href="https://huyzxr.github.io/v2352a-charge-boost-vi/">
    <img src="https://img.shields.io/badge/Live%20Website-huyzxr.github.io-007AFF?style=for-the-badge&logo=apple&logoColor=white" alt="Live Website"/>
  </a>
  <a href="https://github.com/huyzxr/v2352a-charge-boost-vi/releases/latest">
    <img src="https://img.shields.io/badge/Release-v3578--vi--ios--ml-34C759?style=for-the-badge&logo=github&logoColor=white" alt="Latest Release"/>
  </a>
  <img src="https://img.shields.io/badge/Device-V2352A%20(SM8635)-5856D6?style=for-the-badge" alt="Device"/>
  <img src="https://img.shields.io/badge/Play%20Integrity-Clean-30D158?style=for-the-badge&logo=googleplay&logoColor=white" alt="Play Integrity Clean"/>
</p>

<p>
  <b>Tiếng Việt</b> · <b>English</b> · <b>Русский</b> · <b>简体中文</b>
</p>

<p>
  Module tăng tốc sạc tối ưu riêng cho <b>iQOO Z9 Turbo (V2352A · Snapdragon 8s Gen 3)</b> chạy trên KernelSU / SukiSU / APatch / Magisk.<br/>
  Thiết kế lại toàn bộ WebUI chuẩn <b>iOS 18 / Liquid Glass</b>, chuyển đổi tức thì <b>4 ngôn ngữ</b> và xử lý triệt để các nguyên nhân tụt tích xanh <b>Play Integrity</b>.
</p>

<p>
  <a href="https://github.com/huyzxr/v2352a-charge-boost-vi/releases/latest/download/v2352a_charge_boost_v3578-vi-ios-ml3.zip"><b>⬇️ Tải bản cài đặt mới nhất (.zip)</b></a>
  &nbsp;·&nbsp;
  <a href="https://huyzxr.github.io/v2352a-charge-boost-vi/"><b>🌐 Xem trang giới thiệu &amp; dùng thử WebUI</b></a>
  &nbsp;·&nbsp;
  <a href="https://huyzxr.github.io/v2352a-charge-boost-vi/webui.html"><b>📱 Mở toàn màn hình Demo iOS UI</b></a>
</p>

</div>

---

## ✨ Điểm nổi bật

| Hạng mục | Chi tiết |
|---|---|
| **Giao diện iOS 18 / Liquid Glass** | Thanh tiêu đề kính mờ, thẻ Công suất & Nhiệt độ kiểu Apple Battery Health, lưới widget 2×2 thời gian thực, thanh điều hướng Floating Glass Capsule, iOS Slider, iOS Alert & Dynamic Island Toast. Hỗ trợ **Tự động / Sáng / Tối (True OLED Black)**. |
| **4 Ngôn ngữ tích hợp sẵn** | Chuyển đổi tức thì ngay trong WebUI (không cần khởi động lại): **Tiếng Việt (`VI`)**, **English (`EN`)**, **Русский (`RU`)**, **简体中文 (`ZH`)**. |
| **Sạch Play Integrity** | **Không có thư mục `system/`** (dùng `core/bin/vfcs_boost` + `skip_mount` + `customize.sh`) nên không mount OverlayFS/Magic Mount đè `/system/bin`. Cô lập lệnh gắn `debugfs` vào **mount namespace riêng** (`unshare -m` + `rprivate`) để không rò rỉ `/sys/kernel/debug` ra `/proc/1/mountinfo`. |
| **Đúng phần cứng V2352A** | Đọc trực tiếp trần dòng Device Tree (`14100 mA`), tiêm kênh `DCHG_FCC` (`pmic-votable`), tính dòng theo công thức `min(Phân đoạn SOC, Dòng tổng × Giảm nhiệt)`. |
| **Bảo vệ nhiệt độ 2 nguồn** | Theo dõi đồng thời nhiệt độ **Bo mạch** (`65°C → 79°C`) và **Pin** (`40.5°C / 41°C / 42°C / 43°C`), lấy trung vị chống nhiễu, tự động hạ dòng hoặc nhả về hệ thống khi quá nóng. |
| **Chạy nền siêu nhẹ** | Ngủ sâu khi rút sạc, tự chuyển tiến trình sang `cgroup /unfrozen` tránh bị đóng băng, có công cụ **Kiểm tra mức chiếm CPU** và **Xuất gói chẩn đoán** 1 chạm. |

---

## 🔒 Kiến trúc sạch Play Integrity

```text
Bản gốc (dễ tụt tích xanh)                Bản Clean iOS Edition
─────────────────────────────             ────────────────────────────────────────
system/bin/vfcs_boost (không skip_mount)  core/bin/vfcs_boost + skip_mount
  └─► KSU/Magisk mount đè /system/bin       └─► 0 mount vào /system

mount -t debugfs /sys/kernel/debug        unshare -m + mount --make-rprivate /
  └─► Lộ debugfs ở /proc/1/mountinfo        └─► Chỉ daemon thấy pmic-votable,
      cho Google Play Services                  Play Services hoàn toàn không thấy
```

---

## 📦 Cài đặt

1. Tải tệp **[`v2352a_charge_boost_v3578-vi-ios-ml3.zip`](https://github.com/huyzxr/v2352a-charge-boost-vi/releases/latest/download/v2352a_charge_boost_v3578-vi-ios-ml3.zip)**.
2. Mở **KernelSU / SukiSU / APatch / Magisk** → mục **Module** → chọn **Cài đặt từ bộ nhớ** và flash tệp `.zip`.
3. **Khởi động lại máy** (bắt buộc để xóa sạch lớp mount cũ nếu nâng cấp từ bản cũ).
4. Mở **WebUI** của module trong trình quản lý:
   - Bấm nút **🌐 VI** ở góc trên phải để đổi ngôn ngữ (**Tiếng Việt / English / Русский / 简体中文**).
   - Bấm nút **☀️/🌙** để chuyển **Tự động / Tối (OLED) / Sáng (iOS)**.
   - Nếu trước đó từng chuyển sang **Nguyên bản**, vào tab **Sạc** chọn lại **Mạnh** hoặc **Êm dịu**.

---

## 🛠️ Lệnh chẩn đoán nhanh (Root Terminal)

```sh
# Xem trạng thái tổng quan
sh /data/adb/modules/v2352a_charge_boost/core/bin/vfcs_boost status

# Kiểm tra kênh PMIC Voter (DCHG_FCC)
sh /data/adb/modules/v2352a_charge_boost/core/bin/vfcs_boost votdiag

# Kiểm tra sức khỏe & mức chiếm CPU (lấy mẫu 10 giây)
sh /data/adb/modules/v2352a_charge_boost/core/bin/vfcs_boost health

# Xuất toàn bộ gói chẩn đoán ra /sdcard/Download
sh /data/adb/modules/v2352a_charge_boost/logdump.sh
```

---

## ⚠️ An toàn & Gỡ bỏ

- 100% userspace (`sysfs` / `debugfs`), không chỉnh sửa phân vùng hệ thống.
- Luôn giữ bật **Kiểm soát nhiệt độ** khi sạc nhanh để bảo vệ tuổi thọ pin.
- Khi gỡ module, `uninstall.sh` tự động dừng daemon/watchdog, ghi `fchg_fcc_ma = 0`, nhả `force_active = 0` và dọn sạch tệp cấu hình/tạm.
