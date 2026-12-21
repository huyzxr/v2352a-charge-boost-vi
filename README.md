<div align="center">

# ⚡ iQOO Z9 Turbo (V2352A) Charge Boost
### **Turbo 80W Edition · Pure V2352A Engine · iOS 18 Liquid Glass UI · 4 Languages (VI / EN / RU / ZH) · Play Integrity Clean**

<p>
  <a href="https://huyzxr.github.io/v2352a-charge-boost-vi/">
    <img src="https://img.shields.io/badge/Live%20Website-huyzxr.github.io-007AFF?style=for-the-badge&logo=apple&logoColor=white" alt="Live Website"/>
  </a>
  <a href="https://github.com/huyzxr/v2352a-charge-boost-vi/releases/latest">
    <img src="https://img.shields.io/badge/Release-v4.3.7--z9turbo--80w-FF9500?style=for-the-badge&logo=github&logoColor=white" alt="Latest Release"/>
  </a>
  <img src="https://img.shields.io/badge/Device-iQOO%20Z9%20Turbo%20(V2352A)-FFB800?style=for-the-badge" alt="iQOO Z9 Turbo"/>
  <img src="https://img.shields.io/badge/Play%20Integrity-Clean-30D158?style=for-the-badge&logo=googleplay&logoColor=white" alt="Play Integrity Clean"/>
</p>

<p>
  <b>Tiếng Việt</b> · <b>English</b> · <b>Русский</b> · <b>简体中文</b> · by <b>huyzxr (Huy)</b>
</p>

<p>
  Module tăng tốc sạc <b>Turbo 80W tối ưu riêng 100% cho iQOO Z9 Turbo (V2352A · Snapdragon 8s Gen 3 · FlashCharge 80W)</b> trên KernelSU / SukiSU / APatch / Magisk.<br/>
  Tiêm trực tiếp kênh gốc <code>DCHG_FCC</code>, mở khóa ép xung <b><code>17500 mA</code></b> + <b>3 cấu hình nhiệt độ pin (<code>43°C / 49.5°C / 51°C</code>)</b> + <b>1 chạm Turbo 80W</b>, giao diện <b>iOS 18 Liquid Glass 4 ngôn ngữ</b> và <b>sạch 100% Play Integrity</b>.
</p>

<p>
  <a href="https://github.com/huyzxr/v2352a-charge-boost-vi/releases/latest/download/v2352a_charge_boost_v4.3.7_z9turbo_80w.zip"><b>⬇️ Tải bản Turbo 80W v4.3.7 (.zip)</b></a>
  &nbsp;·&nbsp;
  <a href="https://huyzxr.github.io/v2352a-charge-boost-vi/"><b>🌐 Trang chủ &amp; Dùng thử iOS WebUI</b></a>
  &nbsp;·&nbsp;
  <a href="https://huyzxr.github.io/v2352a-charge-boost-vi/webui.html"><b>📱 Mở toàn màn hình WebUI</b></a>
</p>

</div>

---

## ✨ Điểm nổi bật bản `v4.3.7-z9turbo-80w`

| Hạng mục | Chi tiết |
|---|---|
| **Hào quang sạc 3D & Avatar GitHub (`v4.3.7`)** | Hào quang ánh sáng tối giản chuẩn iOS 18 tự động bật bao quanh mô hình 3D iQOO Z9 Turbo ngay khi cắm sạc (đổi sắc theo công suất: Xanh dương → Xanh lá → Ngọc lam Turbo 80W, tắt `0% GPU` khi rút sạc) + **Avatar tác giả GitHub (`huyzxr`)** đồng bộ tự động theo thời gian thực. |
| **Mô hình 3D 360° trực tiếp (`v4.3.6`)** | Hiển thị trực tiếp mô hình **iQOO Z9 Turbo 3D 360° nền trong suốt** ngay cạnh tên máy trên Trang chủ (PlayCanvas WebGL chính chủ Vivo, tự lưu đệm 30 ngày, zip nhẹ ~233 KB). Hỗ trợ kéo xoay 360°, đổi **3 màu zin** (Xanh / Trắng / Đen), lật mặt 180°, phóng to toàn màn hình kèm Live HUD sạc và tự ngắt `0% GPU` khi ẩn. |
| **Nhận sạc tức thì & WebUI 1s (`v4.3.3`)** | Nhận cắm sạc trong **`0.5–2s`** (nhịp chờ thông minh `2s` bật màn / `5s` tắt màn + đánh thức `SIGUSR1` `<20ms` + thử lại `1s` khi bắt tay). WebUI đọc thẳng cảm biến kernel mỗi **`1 giây`** (`~20ms`), lên Công suất/V/A ngay cùng lúc với Dynamic Island. |
| **Chế độ Turbo 80W (1 chạm)** | Nút **Kích hoạt Turbo 80W** ngay đầu tab **Sạc**: tự chuyển chế độ **Mạnh**, mở trần ép xung **`17500 mA`**, chuyển ngưỡng nhiệt pin sang **Turbo (`45.0–49.5°C`)** và đặt mức dừng **`95%`** (có thể quay về chuẩn DT `14100 mA` bất kỳ lúc nào). |
| **3 Cấu hình Nhiệt độ Pin tùy chỉnh** | Giải quyết triệt để tình trạng bóp sớm ở `41–42°C` của bản gốc: chọn trực tiếp trên WebUI giữa **An toàn (`40.5–43.0°C`)**, **Turbo 80W (`45.0–49.5°C`, mặc định mới)** và **Sò lạnh (`47.5–51.0°C`)**. |
| **Ép xung trần dòng (`CAL_OC` 17500 mA)** | Mở lại công tắc `CAL_OC` trên WebUI, nâng trần từ `14100 mA` (DT) lên tới **`17500 mA`** để kéo công suất đầu vào sát **75–80W** khi pin thấp (<50%) với củ & cáp FlashCharge 80W zin. |
| **Lõi thuần V2352A nguyên bản** | Tiêm thẳng tầng phán quyết **`DCHG_FCC`** (`pmic-votable`) không qua lớp trung gian đa máy, ổn định điện áp Charge Pump `9–11V` không bị tụt áp giao thức. |
| **Giao diện iOS 18 / Liquid Glass** | Thanh tiêu đề kính mờ, thẻ Công suất & Nhiệt độ kiểu Apple Battery Health, lưới widget 2×2 thời gian thực, Floating Glass Capsule, iOS Slider, iOS Alert & 4 ngôn ngữ tức thì (**VI / EN / RU / ZH**) + **Tự động / Tối OLED / Sáng**. |
| **Sạch 100% Play Integrity** | **Không có thư mục `system/`** (dùng `core/bin/vfcs_boost` + `skip_mount` + `customize.sh`) → **0 mount đè `/system`**. Cô lập `debugfs` trong **private mount namespace** (`unshare -m` + `rprivate`) nên không rò rỉ `/sys/kernel/debug` ra `/proc/1/mountinfo`. |

---

## 🔬 Thông số chuẩn trên iQOO Z9 Turbo (`V2352A`)

- **Thiết bị:** iQOO Z9 Turbo (`V2352A`) · Snapdragon 8s Gen 3 (`SM8635`) · FlashCharge 80W (`11V / 7.3A`)
- **Trần dòng:** Chuẩn DT **`14100 mA`** (`vivo,fchg-curr-max-ma`) · Ép xung OC **`17500 mA`** (`CAL_OC=1`)
- **Kênh tiêm phần cứng:** `DCHG_FCC` (`/sys/kernel/debug/pmic-votable/DCHG_FCC`)
- **Bảo vệ nhiệt độ Bo mạch:** `65.0°C → 79.0°C` (tùy chỉnh trên WebUI)
- **Bảo vệ nhiệt độ Pin (3 cấu hình):**
  - `0` **An toàn (Gốc):** `40.5 / 41.0 / 42.0 / 43.0°C` (`CAP_A=9720 mA`, `CAP_B=5765 mA`)
  - `1` **Turbo 80W (Mặc định):** `45.0 / 46.5 / 48.0 / 49.5°C` (`CAP_A=13500 mA`, `CAP_B=10500 mA`)
  - `2` **Sò lạnh / Tối đa:** `47.5 / 49.0 / 50.0 / 51.0°C` (`CAP_A=14100 mA`, `CAP_B=11720 mA`)
- **Khôi phục nguyên bản:** `force_active=0` + `fchg_fcc_ma=0`

---

## 📦 Cài đặt & Cách kích hoạt sạc sát 80W

1. Tải tệp **[`v2352a_charge_boost_v4.3.7_z9turbo_80w.zip`](https://github.com/huyzxr/v2352a-charge-boost-vi/releases/latest/download/v2352a_charge_boost_v4.3.7_z9turbo_80w.zip)** (hoặc bấm **Cập nhật** trực tiếp qua `updateJson`).
2. Mở **KernelSU / SukiSU / APatch / Magisk** → **Module** → flash tệp `.zip`.
3. **Khởi động lại máy** (bắt buộc).
4. Mở **WebUI** → sang tab **Sạc** → bấm **Kích hoạt Turbo 80W** (1 chạm).
5. Cắm củ + cáp **FlashCharge 80W zin** khi pin thấp (**10%–50%**) để đạt công suất thực sát **75–80W** *(lưu ý: từ >65% pin, điện áp cell sát `vfloat` nên vật lý pin tự hạ dòng dần để bảo vệ cell)*.

---

## 🛠️ Lệnh nhanh (Root Terminal)

```sh
# Bật / tắt Turbo 80W 1 dòng
sh /data/adb/modules/v2352a_charge_boost/core/bin/vfcs_boost turbo80 on
sh /data/adb/modules/v2352a_charge_boost/core/bin/vfcs_boost turbo80 off

# Xem trạng thái & kênh PMIC Voter (DCHG_FCC)
sh /data/adb/modules/v2352a_charge_boost/core/bin/vfcs_boost status
sh /data/adb/modules/v2352a_charge_boost/core/bin/vfcs_boost votdiag

# Kiểm tra sức khỏe & xuất gói chẩn đoán ra /sdcard/Download
sh /data/adb/modules/v2352a_charge_boost/core/bin/vfcs_boost health
sh /data/adb/modules/v2352a_charge_boost/logdump.sh
```
