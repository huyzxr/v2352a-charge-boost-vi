<div align="center">

# ⚡ iQOO Z9 Turbo (V2352A) Charge Boost
### **Pure V2352A Engine · iOS 18 Liquid Glass UI · 4 Languages (VI / EN / RU / ZH) · Play Integrity Clean**

<p>
  <a href="https://huyzxr.github.io/v2352a-charge-boost-vi/">
    <img src="https://img.shields.io/badge/Live%20Website-huyzxr.github.io-007AFF?style=for-the-badge&logo=apple&logoColor=white" alt="Live Website"/>
  </a>
  <a href="https://github.com/huyzxr/v2352a-charge-boost-vi/releases/latest">
    <img src="https://img.shields.io/badge/Release-v4.2--z9turbo--ios-34C759?style=for-the-badge&logo=github&logoColor=white" alt="Latest Release"/>
  </a>
  <img src="https://img.shields.io/badge/Device-iQOO%20Z9%20Turbo%20(V2352A)-FFB800?style=for-the-badge" alt="iQOO Z9 Turbo"/>
  <img src="https://img.shields.io/badge/Play%20Integrity-Clean-30D158?style=for-the-badge&logo=googleplay&logoColor=white" alt="Play Integrity Clean"/>
</p>

<p>
  <b>Tiếng Việt</b> · <b>English</b> · <b>Русский</b> · <b>简体中文</b> · by <b>huyzxr (Huy)</b>
</p>

<p>
  Module tăng tốc sạc <b>thuần túy tối ưu riêng 100% cho iQOO Z9 Turbo (V2352A · Snapdragon 8s Gen 3 · FlashCharge 80W)</b> trên KernelSU / SukiSU / APatch / Magisk.<br/>
  Lõi gốc `DCHG_FCC` + trần Device Tree `14100 mA` không qua lớp trung gian, giao diện <b>iOS 18 Liquid Glass</b>, chuyển đổi tức thì <b>4 ngôn ngữ</b> và <b>sạch 100% Play Integrity</b>.
</p>

<p>
  <a href="https://github.com/huyzxr/v2352a-charge-boost-vi/releases/latest/download/v2352a_charge_boost_v4.2_z9turbo_ios.zip"><b>⬇️ Tải bản iQOO Z9 Turbo v4.2 (.zip)</b></a>
  &nbsp;·&nbsp;
  <a href="https://huyzxr.github.io/v2352a-charge-boost-vi/"><b>🌐 Trang chủ &amp; Dùng thử iOS WebUI</b></a>
  &nbsp;·&nbsp;
  <a href="https://huyzxr.github.io/v2352a-charge-boost-vi/webui.html"><b>📱 Mở toàn màn hình WebUI</b></a>
</p>

</div>

---

## ✨ Điểm nổi bật

| Hạng mục | Chi tiết |
|---|---|
| **Lõi thuần V2352A nguyên bản** | Đọc trực tiếp trần dòng Device Tree `14100 mA` (`vivo,fchg-curr-max-ma`), tiêm thẳng tầng phán quyết `DCHG_FCC` (`pmic-votable`), không qua lớp trung gian nên ổn định và giữ trọn hiệu năng sạc nhanh FlashCharge 80W. |
| **Giao diện iOS 18 / Liquid Glass** | Thanh tiêu đề kính mờ, thẻ Công suất & Nhiệt độ kiểu Apple Battery Health, lưới widget 2×2 thời gian thực, thanh điều hướng Floating Glass Capsule, iOS Slider, iOS Alert & Dynamic Island Toast. Hỗ trợ **Tự động / Tối OLED / Sáng iOS**. |
| **4 Ngôn ngữ tích hợp sẵn** | Chuyển đổi tức thì ngay trong WebUI (không cần khởi động lại): **Tiếng Việt (`VI`)**, **English (`EN`)**, **Русский (`RU`)**, **简体中文 (`ZH`)**. |
| **Sạch 100% Play Integrity** | **Không có thư mục `system/`** (dùng `core/bin/vfcs_boost` + `skip_mount` + `customize.sh`) → **0 mount đè `/system`**. Cô lập `debugfs` trong **private mount namespace** (`unshare -m` + `rprivate`, hỗ trợ cả `busybox` lẫn `toybox`) nên không rò rỉ `/sys/kernel/debug` ra `/proc/1/mountinfo`. |
| **Bảo vệ nhiệt độ 2 cảm biến** | Theo dõi đồng thời **Bo mạch** (`65.0°C → 79.0°C`) và **Pin** (`40.5°C / 41.0°C / 42.0°C / 43.0°C`), lọc trung vị 3 mẫu chống nhiễu, tự động hạ dòng hoặc nhả về hệ thống khi quá nóng. |
| **Siêu nhẹ & Chống đóng băng** | Ngủ sâu gần 0% pin nền khi rút sạc, tự chuyển tiến trình sang `/sys/fs/cgroup/unfrozen`, đo CPU thời gian thực 10 giây và xuất gói chẩn đoán 1 chạm. |

---

## 🔬 Thông số chuẩn đo đạc trên iQOO Z9 Turbo (`V2352A`)

- **Thiết bị:** iQOO Z9 Turbo (`V2352A`) · Snapdragon 8s Gen 3 (`SM8635`)
- **Trần dòng Device Tree:** `14100 mA` (`vivo,fchg-curr-max-ma`)
- **Kênh tiêm phần cứng:** `DCHG_FCC` (`/sys/kernel/debug/pmic-votable/DCHG_FCC`)
- **Công thức tiêm:** `min(Phân đoạn SOC, Dòng tổng × Giảm nhiệt 97 / 91 / 81 / 72 / 63%)`
- **Bảo vệ nhiệt độ:** Bo mạch `65.0°C → 79.0°C` · Pin `40.5°C → 43.0°C`
- **Khôi phục nguyên bản:** `force_active=0` + `fchg_fcc_ma=0` (trả về trạng thái tĩnh xuất xưởng `FCHG_DEFAULT_EVENT`)

---

## 📦 Cài đặt

1. Tải tệp **[`v2352a_charge_boost_v4.2_z9turbo_ios.zip`](https://github.com/huyzxr/v2352a-charge-boost-vi/releases/latest/download/v2352a_charge_boost_v4.2_z9turbo_ios.zip)** (hoặc bấm **Cập nhật** trực tiếp qua `updateJson`).
2. Mở **KernelSU / SukiSU / APatch / Magisk** → **Module** → flash tệp `.zip`.
3. **Khởi động lại máy** (bắt buộc).
4. Mở **WebUI** để chọn chế độ (**Mạnh / Êm dịu / Nguyên bản**), tùy chỉnh ngưỡng dừng SOC và ngôn ngữ (**VI / EN / RU / ZH**).

---

## 🛠️ Lệnh chẩn đoán nhanh (Root Terminal)

```sh
# Xem trạng thái tổng quan
sh /data/adb/modules/v2352a_charge_boost/core/bin/vfcs_boost status

# Kiểm tra kênh PMIC Voter (DCHG_FCC)
sh /data/adb/modules/v2352a_charge_boost/core/bin/vfcs_boost votdiag

# Kiểm tra sức khỏe & mức chiếm CPU (lấy mẫu 10 giây)
sh /data/adb/modules/v2352a_charge_boost/core/bin/vfcs_boost health

# Xuất gói chẩn đoán đầy đủ ra /sdcard/Download
sh /data/adb/modules/v2352a_charge_boost/logdump.sh
```
