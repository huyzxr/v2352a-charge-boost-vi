<div align="center">

# ⚡ Universal Android Charge Boost
### **Auto-Probing Multi-OEM HAL · iOS 18 Liquid Glass UI · 4 Languages (VI / EN / RU / ZH) · Play Integrity Clean**

<p>
  <a href="https://huyzxr.github.io/v2352a-charge-boost-vi/">
    <img src="https://img.shields.io/badge/Live%20Website-huyzxr.github.io-007AFF?style=for-the-badge&logo=apple&logoColor=white" alt="Live Website"/>
  </a>
  <a href="https://github.com/huyzxr/v2352a-charge-boost-vi/releases/latest">
    <img src="https://img.shields.io/badge/Release-v4.0--universal--ios-34C759?style=for-the-badge&logo=github&logoColor=white" alt="Latest Release"/>
  </a>
  <img src="https://img.shields.io/badge/Platform-Universal%20Android-5856D6?style=for-the-badge&logo=android&logoColor=white" alt="Universal Android"/>
  <img src="https://img.shields.io/badge/Play%20Integrity-Clean-30D158?style=for-the-badge&logo=googleplay&logoColor=white" alt="Play Integrity Clean"/>
</p>

<p>
  <b>Tiếng Việt</b> · <b>English</b> · <b>Русский</b> · <b>简体中文</b> · by <b>huyzxr (Huy)</b>
</p>

<p>
  Module tăng tốc sạc thông minh cho <b>mọi thiết bị Android root</b> (KernelSU / SukiSU / APatch / Magisk).<br/>
  Tự động nhận diện phần cứng từng máy để móc đúng kênh sạc an toàn, thiết kế WebUI chuẩn <b>iOS 18 / Liquid Glass</b>, hỗ trợ <b>4 ngôn ngữ</b> tức thì và giữ nguyên <b>Play Integrity sạch 100%</b>.
</p>

<p>
  <a href="https://github.com/huyzxr/v2352a-charge-boost-vi/releases/latest/download/universal_charge_boost_v4.0_ios.zip"><b>⬇️ Tải bản Universal v4.0 (.zip)</b></a>
  &nbsp;·&nbsp;
  <a href="https://huyzxr.github.io/v2352a-charge-boost-vi/"><b>🌐 Trang chủ &amp; Xem trước đa máy</b></a>
  &nbsp;·&nbsp;
  <a href="https://huyzxr.github.io/v2352a-charge-boost-vi/webui.html"><b>📱 Mở toàn màn hình iOS WebUI</b></a>
</p>

</div>

---

## 📱 Ma trận tương thích Multi-OEM (`core/bin/univ_hal.sh`)

Module tự động kiểm tra kernel & sysfs khi khởi chạy, tự nhận diện đơn vị (`µA` / `mA` / `%` / `cool_down`), tự suy **trần dòng an toàn theo phần cứng từng máy**, sao lưu giá trị gốc trước khi ghi và khôi phục đối xứng khi rút sạc / quá nhiệt / tạm dừng / gỡ module:

| Hãng / Nền tảng | Backend HAL | Kênh phần cứng tự động móc | Hỗ trợ đặc biệt |
|---|---|---|---|
| **vivo / iQOO** (Snapdragon & Dimensity) | `vivo_voter` / `vivo_sysfs` | `pmic-votable/DCHG_FCC` · `vfcs_class/fchg_fcc_ma` | Giữ nguyên 100% chuẩn V2352A (DT `14100 mA`) |
| **Xiaomi / Redmi / POCO** (HyperOS / MIUI) | `xiaomi_sysfs` | `qcom-battery/restricted_current` · `battery/constant_charge_current*` | Tự nhận diện `µA`/`mA` + đồng bộ `charge_control_limit` |
| **OPPO / OnePlus / Realme** (SuperVOOC / VOOC) | `oplus_chg` | `oplus_chg/cool_down` · `bcc_current` / `constant_charge_current_max` | Tự nhận diện pin **1S / 2S Dual-Cell** (`>6.5V`) & VOOC `4.5V+` |
| **Samsung Galaxy** (Snapdragon & Exynos) | `samsung_siop` | `battery/siop_level` (`0–100%`) | Ánh xạ trực tiếp theo bậc nhiệt & khôi phục nguyên gốc |
| **Qualcomm tổng quát** (Nothing, Pixel, Motorola, ASUS, Nubia, AOSP) | `qcom_voter` | `pmic-votable/{FCC,MAIN_FCC,CP_FCC,USB_ICL}` | Namespace cô lập + tự lọc bỏ voter miền `%` + dung sai bước PMIC |
| **MediaTek** (Dimensity / Helio) | `mtk_sysfs` | `mtk-master-charger/*` · `/proc/mtk_battery_cmd/current_cmd` | Tự động trả `-1 -1` cho `mtk_battery_cmd` khi ngừng |
| **Android tổng quát** (Tensor, Honor, Unisoc, Custom Kernel) | `generic_psy` | `power_supply/battery/constant_charge_current*` · `usb/input_current_limit` | Chuẩn ABI Linux `power_supply` (`µA`/`mA`) |
| **Kernel khóa ghi (`0444`)** | `readonly` | `monitor-only` | Tự chuyển chế độ **Chỉ giám sát an toàn**, không báo lỗi |

---

## ✨ Điểm nổi bật

- **Giao diện iOS 18 / Liquid Glass động theo thiết bị**: tự hiển thị tên thương mại, mã máy, SoC, cấu trúc pin `1S`/`2S`, huy hiệu HAL, kênh tiêm và công suất ước tính. Hỗ trợ **Tự động / Tối OLED / Sáng iOS**.
- **4 Ngôn ngữ tích hợp sẵn**: chuyển đổi tức thì ngay trên WebUI (**Tiếng Việt `VI`**, **English `EN`**, **Русский `RU`**, **简体中文 `ZH`**).
- **Sạch 100% Play Integrity**:
  - Loại bỏ hoàn toàn thư mục `system/` (dùng `core/bin/` + `skip_mount` + `customize.sh`) → **0 mount đè lên `/system`**.
  - Cô lập `debugfs` trong **private mount namespace** (`unshare -m` + `mount --make-rprivate /`) → không rò rỉ `/sys/kernel/debug` vào `/proc/1/mountinfo` của Google Play Services.
- **Bảo vệ nhiệt độ 2 cảm biến (Bo mạch + Pin)**: tự tìm cảm biến bo mạch/skin/PMIC/charger theo tên (tuyệt đối không đọc nhầm CPU core trên máy ngoài vivo) kết hợp cảm biến pin cố định `40.5°C → 43.0°C`, tự hạ dòng hoặc trả về hệ thống khi quá nóng.
- **Siêu nhẹ & Chống đóng băng**: ngủ sâu khi không cắm sạc, tự chuyển tiến trình sang `/sys/fs/cgroup/unfrozen`, có công cụ **Kiểm tra mức chiếm CPU** và **Xuất gói chẩn đoán** 1 chạm.

---

## 📦 Cài đặt

1. Tải tệp **[`universal_charge_boost_v4.0_ios.zip`](https://github.com/huyzxr/v2352a-charge-boost-vi/releases/latest/download/universal_charge_boost_v4.0_ios.zip)**.
2. Mở **KernelSU / SukiSU / APatch / Magisk** → **Module** → **Cài đặt từ bộ nhớ** và flash tệp `.zip`.
   - Màn hình flash sẽ tự in ngay **Tên máy · SoC · Backend HAL · Trần dòng an toàn** vừa dò được!
3. **Khởi động lại máy** (bắt buộc).
4. Mở **WebUI** trong trình quản lý để tùy chỉnh chế độ sạc, nhiệt độ và ngôn ngữ (**VI / EN / RU / ZH**).

---

## 🛠️ Lệnh chẩn đoán nhanh (Root Terminal)

```sh
# Xem thông tin phần cứng & Backend HAL tự động dò được trên máy bạn
sh /data/adb/modules/v2352a_charge_boost/core/bin/vfcs_boost hwinfo

# Xem trạng thái tổng quan
sh /data/adb/modules/v2352a_charge_boost/core/bin/vfcs_boost status

# Kiểm tra sức khỏe & mức chiếm CPU (lấy mẫu 10 giây)
sh /data/adb/modules/v2352a_charge_boost/core/bin/vfcs_boost health

# Xuất gói chẩn đoán đầy đủ ra /sdcard/Download
sh /data/adb/modules/v2352a_charge_boost/logdump.sh
```

---

## ⚠️ An toàn & Gỡ bỏ

- 100% userspace, không chỉnh sửa phân vùng `boot` / `system` / `vendor`.
- Trần dòng mặc định luôn tuân theo cấu hình phần cứng từng máy (**Cân bằng & An toàn**).
- Khi gỡ module, `uninstall.sh` tự động dừng daemon/watchdog, khôi phục toàn bộ giá trị gốc từ `.univ_orig`, nhả toàn bộ Qualcomm votables (`force_active=0`), đặt lại `fchg_fcc_ma=0` (trên vivo) và dọn sạch tệp runtime.
