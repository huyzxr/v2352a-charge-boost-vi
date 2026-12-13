## v4.1-vivo-iqoo-ios (41000) — vivo & iQOO OriginOS Edition

- **Tối ưu chuyên biệt cho toàn bộ hệ sinh thái vivo & iQOO (OriginOS / FuntouchOS)** với lớp **vivo/iQOO HAL (`core/bin/vivo_hal.sh`)**:
  - **Snapdragon (`vivo_voter`)**: tự động móc `pmic-votable` (ưu tiên `DCHG_FCC`, tự động dự phòng `FCC` / `MAIN_FCC` / `CP_FCC` / `USER_FCC`), tự nhận diện `mA`/`µA` và lọc bỏ hoàn toàn các voter miền phần trăm (`<500` như `USER_IBAT=120`).
  - **Dimensity / MediaTek (`vivo_vfcs`)**: tự động móc `/sys/class/vfcs_class/fchg_fcc_ma`, tự sao lưu nguyên bản `.vivo_orig` và **khôi phục đúng giá trị gốc khác 0** khi dừng / rút sạc / quá nhiệt / gỡ module (khắc phục lỗi ghi 0 làm tụt sạc trên dòng vivo Dimensity như X200 Pro / X100 Pro).
  - **iQOO Z9 Turbo (`V2352A`)**: giữ nguyên **100% chuẩn đo đạc DT `14100 mA` + `DCHG_FCC` + `fchg_fcc_ma=0`**.
  - **Tự nhận diện đầy đủ**: tên thương mại (`ro.vivo.market.name` + bảng mã model vivo/iQOO), phiên bản **OriginOS / FuntouchOS**, **pin 1S / 2S Dual-Cell**, và **trần dòng Device Tree (`vivo,fchg-curr-max-ma`)** riêng từng máy.
  - **Cổng an toàn**: tự động chuyển sang chế độ **Chỉ giám sát (`readonly`)** nếu cài trên thiết bị ngoài vivo/iQOO hoặc kernel khóa ghi.
- **WebUI iOS 18 Liquid Glass động**: hiển thị tên máy, SoC, phiên bản OriginOS, pin `1S`/`2S`, huy hiệu HAL và công suất ước tính · **4 ngôn ngữ (`VI` / `EN` / `RU` / `ZH`)**.
- **Sạch 100% Play Integrity**: 0 mount `/system` (`core/bin/` + `skip_mount` + `customize.sh`) + cô lập `debugfs` trong mount namespace riêng (`unshare -m` + `rprivate`).

## v3578-vi-ios-ml3 (35786)

- Bổ sung thông tin Tác giả (`huyzxr`) & liên kết GitHub ngay trong WebUI, `action.sh` và `module.prop`.
- 4 ngôn ngữ tích hợp sẵn (`VI` / `EN` / `RU` / `ZH`) trong giao diện iOS 18 Liquid Glass.
