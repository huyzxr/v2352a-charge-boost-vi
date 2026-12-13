<div align="center">

# ⚡ vivo & iQOO OriginOS Charge Boost
### **Snapdragon & Dimensity · 1S & 2S FlashCharge · iOS 18 Liquid Glass UI · 4 Languages · Play Integrity Clean**

<p>
  <a href="https://huyzxr.github.io/v2352a-charge-boost-vi/">
    <img src="https://img.shields.io/badge/Live%20Showcase-huyzxr.github.io-007AFF?style=for-the-badge&logo=apple&logoColor=white" alt="Live Website"/>
  </a>
  <a href="https://github.com/huyzxr/v2352a-charge-boost-vi/releases/latest">
    <img src="https://img.shields.io/badge/Release-v4.1.1--vivo--iqoo--ios-34C759?style=for-the-badge&logo=github&logoColor=white" alt="Latest Release"/>
  </a>
  <img src="https://img.shields.io/badge/OS-OriginOS%20%2F%20FuntouchOS-415FFF?style=for-the-badge" alt="OriginOS"/>
  <img src="https://img.shields.io/badge/Play%20Integrity-Clean-30D158?style=for-the-badge&logo=googleplay&logoColor=white" alt="Play Integrity Clean"/>
</p>

<p>
  <b>Tiếng Việt</b> · <b>English</b> · <b>Русский</b> · <b>简体中文</b> · by <b>huyzxr (Huy)</b>
</p>

<p>
  Module tăng tốc sạc <b>chuyên biệt cho toàn bộ điện thoại vivo &amp; iQOO (OriginOS / FuntouchOS)</b> chạy KernelSU / SukiSU / APatch / Magisk.<br/>
  Tự động đọc <b>Device Tree (`vivo,fchg-curr-max-ma`)</b> riêng của từng model, tự phân luồng chính xác giữa <b>Snapdragon PMIC Voter</b> và <b>Dimensity VFCS Sysfs</b>, giao diện <b>iOS 18 Liquid Glass</b> và sạch <b>100% Play Integrity</b>.
</p>

<p>
  <a href="https://github.com/huyzxr/v2352a-charge-boost-vi/releases/latest/download/vivo_iqoo_charge_boost_v4.1.1_ios.zip"><b>⬇️ Tải bản vivo / iQOO v4.1.1 (.zip)</b></a>
  &nbsp;·&nbsp;
  <a href="https://huyzxr.github.io/v2352a-charge-boost-vi/"><b>🌐 Trang chủ &amp; Dùng thử 5 máy vivo/iQOO</b></a>
  &nbsp;·&nbsp;
  <a href="https://huyzxr.github.io/v2352a-charge-boost-vi/webui.html"><b>📱 Mở toàn màn hình iOS WebUI</b></a>
</p>

</div>

---

## 📱 Kiến trúc chuyên sâu cho vivo & iQOO (`core/bin/vivo_hal.sh`)

Vì toàn bộ máy **vivo & iQOO** dùng chung nền tảng **OriginOS / FuntouchOS** (`vfcs_class`, `cms_class`, bảng DT `cms_v5`), module tự nhận diện chính xác từng dòng máy mà không cần chỉnh sửa thủ công:

| Kiến trúc phần cứng | Dòng máy tiêu biểu | Backend tự chọn | Cơ chế điều khiển & Khôi phục |
|---|---|---|---|
| **Snapdragon · PMIC Voter** | iQOO Z9 Turbo (`V2352A`), iQOO 12 / 13 (`V2408A`), Neo9 / Neo10 Pro+ (`V2463A`), vivo X100 / X200 Ultra, X Fold3 Pro | `vivo_voter` | Tiêm trực tiếp `DCHG_FCC` (hoặc `FCC`/`MAIN_FCC` tự nhận `mA`/`µA`, lọc bỏ voter `%`). Nhả `force_active=0` sạch sẽ. |
| **Dimensity · VFCS Sysfs** | vivo X200 / X200 Pro (`V2405A`), X200 Pro mini, X100 / X100 Pro, iQOO Neo9S Pro / Neo10 Pro, Z9 Turbo+ | `vivo_vfcs` | Ghi `/sys/class/vfcs_class/fchg_fcc_ma` theo trần DT từng máy. **Sao lưu & trả đúng giá trị gốc khác 0** khi dừng/gỡ (không làm tụt sạc). |
| **OriginOS / FuntouchOS đời cũ** | vivo S / V / Y / T series, iQOO Z7 / Z8 | `vivo_cms` / `vivo_psy` | Tự dò `cms_class/fchg_fcc_ma` hoặc `battery/constant_charge_current*` (`µA`/`mA`), sao lưu & khôi phục đối xứng. |
| **Máy ngoài vivo/iQOO** | Thiết bị hãng khác | `readonly` | **Cổng an toàn**: tự khóa ghi, chỉ hiển thị giám sát để tránh xung đột phần cứng. |

---

## ✨ Điểm nổi bật

- **Chuẩn từng model qua Device Tree**: tự đọc `vivo,fchg-curr-max-ma`, tự nhận diện **1S / 2S Dual-Cell** (`>6.5V`), tự sinh bậc dòng chọn nhanh và trần nhiệt `CAP_A`/`CAP_B` theo tỷ lệ máy. Riêng **iQOO Z9 Turbo (`V2352A`)** giữ nguyên 100% chuẩn `14100 mA` + `DCHG_FCC`.
- **Giao diện iOS 18 Liquid Glass · 4 Ngôn ngữ**: tự hiển thị tên máy, mã model, SoC, phiên bản **OriginOS**, pin `1S`/`2S`, huy hiệu HAL & công suất ước tính. Chuyển tức thì **Tiếng Việt (`VI`) · English (`EN`) · Русский (`RU`) · 简体中文 (`ZH`)**, hỗ trợ **Tự động / Tối OLED / Sáng iOS**.
- **Sạch 100% Play Integrity**:
  - Loại bỏ hoàn toàn `system/` (dùng `core/bin/` + `skip_mount` + `customize.sh`) → **0 mount đè `/system`**.
  - Cô lập `debugfs` trong **mount namespace riêng** (`unshare -m` + `mount --make-rprivate /`) → không lộ `/sys/kernel/debug` vào `/proc/1/mountinfo` của Google Play Services.
- **Bảo vệ nhiệt độ 2 nguồn (Bo mạch + Pin)**: theo dõi song song Bo mạch (`65°C → 79°C`) & Pin (`40.5°C → 43.0°C`), lọc trung vị chống nhiễu, ngủ sâu gần 0% pin khi rút sạc và tự chuyển sang `cgroup /unfrozen`.

---

## 📦 Cài đặt

1. Tải tệp **[`vivo_iqoo_charge_boost_v4.1.1_ios.zip`](https://github.com/huyzxr/v2352a-charge-boost-vi/releases/latest/download/vivo_iqoo_charge_boost_v4.1.1_ios.zip)** (hoặc bấm Cập nhật trực tiếp qua `updateJson`).
2. Flash trong **KernelSU / SukiSU / APatch / Magisk** — màn hình cài đặt sẽ in ngay **Tên máy · OriginOS · SoC · Backend · Trần DT** dò được trên máy bạn.
3. **Khởi động lại máy**.
4. Mở **WebUI** để chọn chế độ sạc (**Mạnh / Êm dịu / Nguyên bản**), ngưỡng nhiệt, mức pin dừng và ngôn ngữ (**VI / EN / RU / ZH**).

---

## 🛠️ Lệnh chẩn đoán nhanh (Root Terminal)

```sh
# Xem thông tin phần cứng vivo/iQOO & Backend HAL dò được
sh /data/adb/modules/v2352a_charge_boost/core/bin/vfcs_boost hwinfo

# Xem trạng thái sạc & nhiệt độ tổng quan
sh /data/adb/modules/v2352a_charge_boost/core/bin/vfcs_boost status

# Kiểm tra sức khỏe & mức chiếm CPU (lấy mẫu 10 giây)
sh /data/adb/modules/v2352a_charge_boost/core/bin/vfcs_boost health

# Xuất gói chẩn đoán đầy đủ ra /sdcard/Download
sh /data/adb/modules/v2352a_charge_boost/logdump.sh
```
