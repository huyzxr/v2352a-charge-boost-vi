## v4.0-universal-ios (40000) — Universal Multi-OEM Edition

- **Port toàn diện cho mọi thiết bị Android** thông qua lớp **Universal HAL (`core/bin/univ_hal.sh`)** tự động dò phần cứng từng máy và móc đúng giao diện điều khiển sạc:
  - **vivo / iQOO** (`vivo_voter` / `vivo_sysfs`): giữ nguyên 100% logic gốc đã chuẩn hóa trên V2352A (`DT 14100mA` + `DCHG_FCC`).
  - **Xiaomi / Redmi / POCO** (`xiaomi_sysfs`): tự động móc `qcom-battery/restricted_current` hoặc `battery/constant_charge_current*` (tự nhận diện `µA`/`mA`) + đồng bộ `charge_control_limit`.
  - **OPPO / OnePlus / Realme** (`oplus_chg`): tự nhận diện pin `1S`/`2S` Dual-Cell, điều phối `oplus_chg/cool_down` + `bcc_current` / `constant_charge_current_max`.
  - **Samsung Galaxy** (`samsung_siop`): điều phối `battery/siop_level` (0–100%) theo ngưỡng nhiệt 2 cảm biến.
  - **Qualcomm tổng quát** (`qcom_voter`): quét `pmic-votable` (`FCC` / `MAIN_FCC` / `CP_FCC` / `DCHG_FCC` / `USB_ICL`) trong namespace riêng, tự nhận diện đơn vị `µA`/`mA` và tự lọc bỏ voter miền phần trăm.
  - **MediaTek** (`mtk_sysfs`): hỗ trợ `mtk-master-charger` và `/proc/mtk_battery_cmd/current_cmd` (khôi phục `-1 -1` khi ngừng).
  - **Generic Linux `power_supply` (`generic_psy`)** & **Chế độ Chỉ giám sát an toàn (`readonly`)** nếu kernel khóa toàn bộ node ghi (`0444`).
- **Cân bằng & An toàn**: tự suy trần dòng từ thông số phần cứng của từng máy (tự sinh bậc chọn nhanh và trần nhiệt `CAP_A`/`CAP_B` theo tỷ lệ), sao lưu nguyên giá trị gốc vào `.univ_orig` trước lần ghi đầu tiên và khôi phục đối xứng khi rút sạc / quá nhiệt / tạm dừng / gỡ module.
- **WebUI iOS 18 Liquid Glass động theo thiết bị**: tự hiển thị tên máy, model, SoC, pin `1S`/`2S`, huy hiệu OEM HAL, kênh tiêm thực tế và công suất ước tính trên cả 4 ngôn ngữ (`VI` / `EN` / `RU` / `ZH`).
- **Sạch Play Integrity**: không có thư mục `system/` (`core/bin/` + `skip_mount` + `customize.sh`) và cô lập `debugfs` bằng `unshare -m` + `rprivate`.

## v3578-vi-ios-ml3 (35786)

- Bổ sung thông tin Tác giả (`huyzxr`) & liên kết GitHub ngay trong WebUI, `action.sh` và `module.prop`.
- Sửa lỗi đơ WebUI do trùng tên biến cục bộ `var tr` với hàm dịch (đổi sang `_tr()`).
- 4 ngôn ngữ tích hợp sẵn (`VI` / `EN` / `RU` / `ZH`) trong giao diện iOS 18 Liquid Glass.
