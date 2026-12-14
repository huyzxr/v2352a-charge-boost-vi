## v4.3.3-z9turbo-80w (43300) — Nhận dạng sạc tức thì (<1–2s) & WebUI lên thông số ngay (~20ms)

- **Chấm dứt hoàn toàn cảnh cắm sạc rồi phải chờ 5–25 giây mới hiện thông số**:
  - **Rút ngắn nhịp chờ thông minh theo màn hình** trong `vfcs_boost`: khi màn hình BẬT chỉ ngủ **`2s`** (thay vì `20s`), màn hình TẮT ngủ **`5s`** (tiết kiệm pin), và bắt sớm `usb/present=1` kèm `VBUS >= 3.5V` (an toàn OTG).
  - **Vá lỗi ngủ 20s ngay lúc vừa cắm cáp**: trước đây khi vừa cắm sạc (`ONLINE_FAST=1`), dòng pin còn đang khởi động `< 300 mA` khiến `do_once()` trả `rc=4` và `interval_now 4` đẩy daemon đi ngủ tiếp **20 giây**! Giờ `rc=4` khi đã cắm cáp hoặc `rc=8` (đang thương lượng giao thức) thử lại mỗi **`1s`** để tiêm `DCHG_FCC` ngay lập tức.
  - **Cập nhật `status.json` tức thì khi có biến động**: bỏ độ trễ phải chờ đủ `CACHE_EVERY=5` (`10s`) sau khi cắm sạc — giờ ghi `status.json` ngay ở vòng đầu tiên lúc cắm/rút sạc hoặc đổi mức dòng/nhiệt, và hạ nhịp steady từ `10s` xuống `4s`.
  - **Đánh thức daemon trong `<20ms` qua `SIGUSR1` + Tối ưu 0-fork**: thêm bẫy `SIGUSR1` đánh thức `sleep_wait` ngay lập tức, lưu cache đường dẫn cảm biến bo mạch vào `.tzcache` (không quét lại 83 `thermal_zone*`), và chuyển `read_input_power` / `read_ibat` / `read_temp_batt` / `protocol_ready` sang `read -r` nội tại (0 fork).
- **WebUI cập nhật trực tiếp từ kernel mỗi `1 giây` (~20ms/lần)**:
  - Hạ `CACHE_MAX_AGE` từ `90s` xuống `12s` và bổ sung `readLiveSysfs()` đọc thẳng sysfs kernel song song với `status.json`.
  - Ngay khi cắm cáp (cùng lúc với Dynamic Island), WebUI lập tức đổi từ "Chưa cắm sạc" sang **Công suất W / Điện áp V / Dòng A / Nhiệt độ thời gian thực** trong `<1s` đồng thời gửi `SIGUSR1` gọi daemon dậy tiêm dòng ngay (vẫn tự dừng 0% CPU khi ẩn WebUI).

## v4.3.2-z9turbo-80w (43200) — Dứt điểm dao động lên xuống 6W ↔ 60W

- **Vá triệt để lỗi `read_online_fast()` gây báo giả "Đã rút bộ sạc"**: trước đây `read_online_fast()` chỉ đọc `battery/status`, bỏ qua `usb/online`. Khi pin chạm `46.8°C` hoặc Charge Pump chuyển pha nháy `battery/status="Not charging"` đúng 1 giây (dù `usb/online=1`), daemon tưởng rút cáp → tự hủy `DCHG_FCC` và đi ngủ `20` giây → tạo vòng lặp răng cưa `6W → 60W → 6W → 60W`. Nay kiểm tra `usb/online` & `wireless/online` trước (vẫn `0` fork) nên không bao giờ nhả sạc giả!
- **Hiệu chỉnh cấu hình nhiệt pin `Turbo 80W` (`BATT_THERM_PROF=1`) né vách cứng `DCHG_NTC_EVENT` `46.8°C` của vivo**: hạ nhẹ từ `45.0°C` (`10500 mA`, ~48W) và `46.2°C` (`8500 mA`, ~39W), dừng `48.5°C`, hồi nhanh sau `10` giây ở `43.5°C` — giữ công suất **đều và ổn định ở mức cao `45–60W` liên tục** thay vì nóng vọt qua `46.8°C` rồi bị vivo cắt thẳng về `6W`.

## v4.3.1-z9turbo-80w (43100) — Vá lỗi tụt/giật công suất thật trên V2352A + Giữ sạc nhanh khi gọi thoại

- **Vá lỗi `protocol_ready()` đọc sai thứ tự node giao thức (`rc=8`)**: trên iQOO Z9 Turbo (`V2352A`), `/sys/class/vfcs_class/debug_chg_protocol_support` luôn là `0x0`, còn node thật `/sys/class/vfcs_class/chg_protocol_support` là `0x3f`. Đã đảo ưu tiên đọc `chg_protocol_support` trước, không dừng ở `0x0` và kiểm tra thêm `cms_class/fastchg_is_ok=1` — chấm dứt hoàn toàn lỗi tự nhả `DCHG_FCC` (`rc=8`) khi áp USB dao động thoáng dưới `5V`.
- **Vá lỗi nhận nhầm `rc=4` ("Không sạc") lúc Charge Pump chuyển pha**: trước đây dù `online=1` và đang sạc `32W+`, nếu `battery/current_now` thoáng tụt `< 300 mA` trong 1 nhịp chuyển mạch là daemon tự hủy `DCHG_FCC` làm rớt về `6W`. Nay kiểm tra chéo công suất đầu vào `>= 3W` và `fastchg_current_now >= 300 mA` trước khi ngắt.
- **Bổ sung công tắc `Giữ sạc nhanh khi gọi thoại` (`CALL_BYPASS`) & cảnh báo `calling_state=1` trực tiếp trên Trang chủ**: khi có cuộc gọi / app thoại (Zalo, Messenger, Discord...) OriginOS đặt `DCHG_DISABLE: CALLING_EVENT=1` cắt 80W xuống `12–16W`. WebUI giờ cảnh báo rõ nguyên nhân ngay trên Trang chủ và cho phép bật `CALL_BYPASS` (chỉ xóa cờ `calling_state`, giữ nguyên 100% bảo vệ quá áp/nhiệt/PMIC phần cứng; mặc định tắt cho an toàn).
- **Vá khóa dịch `confirm`** cho hộp thoại tắt Turbo 80W ở cả 4 ngôn ngữ (`VI` / `EN` / `RU` / `ZH`).

## v4.3-z9turbo-80w (43000) — Mở khóa Turbo 80W & 3 Cấu hình Nhiệt độ Pin

- **Giải quyết triệt để tình trạng bóp dòng sớm ở 41–42°C**: thay vì khóa cứng ngưỡng nhiệt pin ở `40.5 / 41.0 / 42.0 / 43.0°C`, thêm 3 cấu hình nhiệt độ pin tùy chọn ngay trong WebUI (`BATT_THERM_PROF`):
  - **An toàn (Gốc):** `40.5–43.0°C` (`CAP_A=9720 mA`, `CAP_B=5765 mA`)
  - **Turbo 80W (Mặc định mới):** `45.0–49.5°C` (`CAP_A=13500 mA`, `CAP_B=10500 mA`, hồi ở `43.5°C`)
  - **Sò lạnh / Tối đa:** `47.5–51.0°C` (`CAP_A=14100 mA`, `CAP_B=11720 mA`, hồi ở `45.5°C`)
- **Mở lại nút Ép xung trần dòng (`CAL_OC`) ngay trên WebUI & nâng trần lên `17500 mA`**: hỗ trợ kéo công suất đầu vào sát **75–80W** trên iQOO Z9 Turbo khi pin thấp (<50%) với củ & cáp FlashCharge 80W zin, đồng thời hiển thị thêm nút chọn nhanh `15600 / 16500 / 17500 mA` trong bảng phân đoạn SOC.
- **Thẻ Preset 1 chạm `Chế độ Turbo 80W`** trên tab **Sạc** (`vfcs_boost turbo80 on|off`): 1 chạm tự bật Mạnh + Ép xung `17500 mA` + Nhiệt pin Turbo `45–49.5°C` + Mức dừng `95%` (và 1 chạm quay về chuẩn DT `14100 mA` bất kỳ lúc nào).
- **Vá lỗi tiềm ẩn trong `set_cal()`**: nạp `load_profile` trước khi kiểm tra `cal_max`, khắc phục lỗi không lưu được dòng phân đoạn > `14100 mA` khi đang bật `CAL_OC=1`.
- **Giữ trọn 100% Play Integrity Clean** (`0` mount `/system`, `debugfs` cô lập trong `unshare -m`) và giao diện iOS 18 Liquid Glass 4 ngôn ngữ (`VI` / `EN` / `RU` / `ZH`).

## v4.2-z9turbo-ios (42000) — Bản thuần iQOO Z9 Turbo (V2352A)

- **Quay về lõi thuần tối ưu riêng 100% cho iQOO Z9 Turbo (`V2352A · Snapdragon 8s Gen 3`)**: loại bỏ hoàn toàn lớp trung gian đa máy để đảm bảo hiệu quả sạc tối đa, phản hồi nhanh, không bị lùi kênh và khớp chuẩn gốc `DCHG_FCC` + trần Device Tree `14100 mA`.
- **Cứng hóa `_dbg_mount()` sạch Play Integrity**: hỗ trợ đầy đủ cả `busybox` lẫn `toybox` (`--make-rprivate` / `-o rprivate`) trong private mount namespace (`unshare -m`), kèm `core/bin/vfcs_boost` + `skip_mount` (0 mount `/system`).
- **Giữ trọn bộ giao diện iOS 18 Liquid Glass · 4 Ngôn ngữ (`VI` / `EN` / `RU` / `ZH`)** cùng thẻ Tác giả `huyzxr (Huy)` & liên kết GitHub ngay trong WebUI.
- **Tự dọn tệp tạm bản đa máy cũ** (`.vivo_orig` / `.univ_orig`) ngay khi cài đặt nâng cấp.

## v3578-vi-ios-ml3 (35786)

- Bổ sung thông tin Tác giả (`huyzxr`) & liên kết GitHub ngay trong WebUI, `action.sh` và `module.prop`.
- Sửa lỗi đơ WebUI do trùng tên biến cục bộ `var tr` với hàm dịch (`_tr()`).
- 4 ngôn ngữ tích hợp sẵn (`VI` / `EN` / `RU` / `ZH`) trong giao diện iOS 18 Liquid Glass.
