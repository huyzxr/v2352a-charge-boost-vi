#!/system/bin/sh
# Cô lập mount namespace để không rò rỉ debugfs ra global mountinfo (Play Integrity)
if [ "${_VFCS_MNTNS:-0}" != "1" ] && [ ! -d /sys/kernel/debug/pmic-votable ]; then
	_ld_bb=""
	for _b in /data/adb/ksu/bin/busybox /data/adb/ap/bin/busybox /data/adb/magisk/busybox; do
		[ -x "$_b" ] && { _ld_bb="$_b"; break; }
	done
	if [ -n "$_ld_bb" ] && "$_ld_bb" unshare -m true 2>/dev/null; then
		export _VFCS_MNTNS=1
		exec "$_ld_bb" unshare -m /system/bin/sh "$0" "$@"
	elif command -v unshare >/dev/null 2>&1 && unshare -m true 2>/dev/null; then
		export _VFCS_MNTNS=1
		exec unshare -m /system/bin/sh "$0" "$@"
	fi
	unset _ld_bb _b
fi
#
# vivo V2352A 充电加速 · 日志导出（调试版）
#
# 触发方式：
#   1) 模块管理器里点【操作】按钮        (action.sh -> logs)
#   2) WebUI 里点「导出调试日志」
#   3) 命令行: su -c 'sh /data/adb/modules/v2352a_charge_boost/logdump.sh'
#
# 安全：全程只读。只往 /sdcard 写一个包，不动任何节点、
#       不改任何配置、不碰任何分区、不启停守护。
#
# 打包：本机无 zip 命令，用 toybox tar + gzip 生成 .tar.gz
# ------------------------------------------------------------------

MODDIR="${0%/*}"
# 模块目录三重探测：脚本可能被拷到别处执行（WebUI 调起等）
if [ ! -f "$MODDIR/module.prop" ]; then
	for _c in /data/adb/modules/v2352a_charge_boost /data/adb/modules_update/v2352a_charge_boost; do
		[ -f "$_c/module.prop" ] && { MODDIR="$_c"; break; }
	done
fi

BOOST="$MODDIR/core/bin/vfcs_boost"
[ -f "$BOOST" ] || BOOST="$MODDIR/system/bin/vfcs_boost"
[ -f "$BOOST" ] || BOOST="/system/bin/vfcs_boost"

LOG=/data/adb/v2352a_charge_boost.log
STAMP=$(date '+%Y%m%d_%H%M%S' 2>/dev/null)
[ -n "$STAMP" ] || STAMP=$(date '+%s' 2>/dev/null)

OUTDIR=/sdcard/Download
mkdir -p "$OUTDIR" 2>/dev/null
if ! : > "$OUTDIR/.wtest_v2352a" 2>/dev/null; then
	OUTDIR=/data/local/tmp
else
	rm -f "$OUTDIR/.wtest_v2352a" 2>/dev/null
fi

NAME="v2352a_dbg_$STAMP"
WORK="/data/local/tmp/$NAME"
OUT="$OUTDIR/$NAME.tar.gz"

mkdir -p "$WORK" 2>/dev/null || exit 1

say() { echo "$*"; }

# ------------------------------------------------------------------
# 0. 说明
# ------------------------------------------------------------------
{
	echo "Universal Charge Boost · Gói nhật ký gỡ lỗi"
	echo "Thiết bị: $(getprop ro.product.marketname 2>/dev/null) ($(getprop ro.product.model 2>/dev/null))"
	echo "Thời gian tạo: $(date '+%Y-%m-%d %H:%M:%S')"
	echo "Thư mục module: $MODDIR"
	echo ""
	echo "Danh sách nội dung:"
	echo "  00_README.txt          Tệp hướng dẫn này"
	echo "  01_module_prop.txt     module.prop"
	echo "  02_debugdump.txt       Bản chụp đầy đủ vfcs_boost debugdump"
	echo "  03_daemon.log          Nhật ký tiến trình nền (gồm bản xoay vòng .1)"
	echo "  04_config.txt          Cấu hình hiện tại + toàn bộ tệp trạng thái runtime"
	echo "  05_votable.txt         Toàn bộ mục tiêu tầng phán quyết + status đầy đủ"
	echo "  06_dt_tables.txt       Giải mã byte thô bảng DT"
	echo "  07_sysfs_snapshot.txt  Giá trị hiện tại các node sysfs quan trọng"
	echo "  08_dmesg.txt           Các dòng liên quan trong dmesg"
	echo "  09_getprop.txt         Các thuộc tính hệ thống liên quan"
	echo "  10_processes.txt       Tiến trình liên quan + trạng thái daemon"
	echo "  11_logcat.txt          logcat liên quan đến module (nếu có)"
	echo "  12_meta.txt            Phiên bản / Thiết bị / Kernel"
	echo ""
	echo "Chỉ cần gửi nguyên gói này để chẩn đoán."
} > "$WORK/00_README.txt" 2>/dev/null

if [ -f "$MODDIR/module.prop" ]; then
	cp -f "$MODDIR/module.prop" "$WORK/01_module_prop.txt" 2>/dev/null
else
	echo "Không tồn tại module.prop" > "$WORK/01_module_prop.txt"
fi

# ------------------------------------------------------------------
# 1. Bản chụp chính
# ------------------------------------------------------------------
if [ -f "$BOOST" ]; then
	sh "$BOOST" debugdump > "$WORK/02_debugdump.txt" 2>&1
else
	echo "vfcs_boost không tồn tại hoặc không có quyền chạy: $BOOST" > "$WORK/02_debugdump.txt"
fi

# ------------------------------------------------------------------
# 2. Nhật ký daemon
# ------------------------------------------------------------------
if [ -f "$LOG" ]; then
	cp -f "$LOG" "$WORK/03_daemon.log" 2>/dev/null
	[ -f "$LOG.1" ] && cat "$LOG.1" >> "$WORK/03_daemon.log" 2>/dev/null
else
	echo "(Không có tệp nhật ký $LOG)" > "$WORK/03_daemon.log"
fi

# ------------------------------------------------------------------
# 3. Cấu hình + bản ghi trạng thái runtime
# ------------------------------------------------------------------
{
	echo "===== profile ====="
	if [ -f /data/adb/v2352a_charge_boost.profile ]; then
		cat /data/adb/v2352a_charge_boost.profile 2>/dev/null
	else
		echo "(Không có tệp profile, đang dùng mặc định)"
	fi
	echo ""
	echo "===== Các tệp trạng thái runtime ====="
	for f in /data/adb/v2352a_charge_boost.*; do
		[ -f "$f" ] || continue
		case "$f" in
			*.status.json)
				echo "--- $f ($(wc -c < "$f" 2>/dev/null) bytes, xem nội dung tại 02_debugdump.txt)"
				continue ;;
			esac
		echo "--- $f ($(wc -c < "$f" 2>/dev/null) bytes)"
		sed 's/^/    /' "$f" 2>/dev/null | head -80
	done
} > "$WORK/04_config.txt" 2>&1

# ------------------------------------------------------------------
# 4. Toàn bộ tầng phán quyết (pmic-votable)
# ------------------------------------------------------------------
{
	V=/sys/kernel/debug/pmic-votable
	if [ ! -d "$V" ] && [ "${_VFCS_MNTNS:-0}" = "1" ]; then
		_bb=""
		for _b in /data/adb/ksu/bin/busybox /data/adb/ap/bin/busybox /data/adb/magisk/busybox; do
			[ -x "$_b" ] && { _bb="$_b"; break; }
		done
		if [ -n "$_bb" ]; then
			"$_bb" mount --make-rprivate / 2>/dev/null || "$_bb" mount --make-private /sys 2>/dev/null
		else
			mount --make-rprivate / 2>/dev/null || mount --make-private /sys 2>/dev/null
		fi
		_ns1=$(readlink /proc/1/ns/mnt 2>/dev/null)
		_nss=$(readlink /proc/self/ns/mnt 2>/dev/null)
		if [ -z "$_ns1" ] || [ -z "$_nss" ] || [ "$_ns1" != "$_nss" ]; then
			mount -t debugfs none /sys/kernel/debug 2>/dev/null
		fi
	fi
	if [ -d "$V" ]; then
		echo "Thư mục gốc: $V"
		for d in "$V"/*; do
			[ -d "$d" ] || continue
			n=${d##*/}
			echo ""
			echo "================ [$n] ================"
			echo "force_active = $(cat "$d/force_active" 2>/dev/null)"
			echo "force_val    = $(cat "$d/force_val" 2>/dev/null)"
			echo "--- status ---"
			cat "$d/status" 2>/dev/null
		done
	else
		echo "pmic-votable không tồn tại (debugfs chưa gắn hoặc không có kênh này)"
	fi
} > "$WORK/05_votable.txt" 2>&1

# ------------------------------------------------------------------
# 5. Giải mã thô bảng DT
# ------------------------------------------------------------------
{
	B=/sys/firmware/devicetree/base/soc/qcom,pmic_glink/cms_v5
	echo "===== Giải mã thô bảng DT của máy (big-endian uint32) ====="
	echo "Đường dẫn: $B"
	echo ""
	for sub in "" "/single_charger_board"; do
		D="$B$sub"
		[ -d "$D" ] || continue
		for f in "$D"/vivo,aging-normal-tc-data-* "$D"/vivo,normal-tc-data "$D"/vivo,batt-aging-cycle-range "$D"/vivo,soh-cycle-table; do
			[ -r "$f" ] || continue
			echo "---------- ${f##*/}  ($(wc -c < "$f" 2>/dev/null) bytes) ----------"
			od -An -tu1 -v "$f" 2>/dev/null | awk '{ for(i=1;i<=NF;i++) b[++c]=$i } END { n=int(c/4); for(k=0;k<n;k++){ p=k*4+1; v=b[p]*16777216+b[p+1]*65536+b[p+2]*256+b[p+3]; printf "%s ", v; if((k+1)%11==0) printf "\n" } printf "\n" }'
			echo ""
		done
	done
	echo "===== Node giới hạn toàn cục ====="
	for f in /sys/firmware/devicetree/base/soc/vfcs/vivo,fchg-curr-max-ma /sys/firmware/devicetree/base/vfcs/vivo,fchg-curr-max-ma /sys/firmware/devicetree/base/vivo,fchg-curr-max-ma; do
		[ -r "$f" ] || continue
		echo "$f = $(od -An -tu1 -v "$f" 2>/dev/null | awk '{print $1*16777216+$2*65536+$3*256+$4}')"
	done
} > "$WORK/06_dt_tables.txt" 2>&1

# ------------------------------------------------------------------
# 6. Bản chụp sysfs
# ------------------------------------------------------------------
{
	echo "===== /sys/class/vfcs_class ====="
	for f in /sys/class/vfcs_class/*; do
		[ -f "$f" ] || continue
		printf '%-24s = %s\n' "${f##*/}" "$(cat "$f" 2>/dev/null | head -c 200 | tr '\n' '|')"
	done
	echo ""
	echo "===== Các mục quan trọng của battery ====="
	for n in status present capacity voltage_now voltage_max voltage_max_design current_now current_avg temp health charge_counter charge_full charge_full_design cycle_count constant_charge_current constant_charge_current_max charge_control_limit siop_level batt_tune_fast_charge_current chg_voltage charger_voltage chg_type charging_speed soc_decimal power_now; do
		f="/sys/class/power_supply/battery/$n"
		[ -e "$f" ] || continue
		printf '%-30s = %s\n' "$n" "$(cat "$f" 2>/dev/null)"
	done
	echo ""
	echo "===== Universal OEM Charging Nodes ====="
	for p in \
		/sys/class/qcom-battery/restricted_current \
		/sys/class/oplus_chg/battery/cool_down \
		/sys/class/oplus_chg/common/cool_down \
		/sys/class/oplus_chg/battery/bcc_current \
		/proc/charger/cool_down \
		/sys/class/power_supply/main/constant_charge_current \
		/sys/class/power_supply/main/constant_charge_current_max \
		/sys/class/power_supply/mtk-master-charger/constant_charge_current \
		/sys/class/power_supply/mtk-master-charger/constant_charge_current_max \
		/sys/class/power_supply/mtk-master-charger/input_current_limit \
		/proc/mtk_battery_cmd/current_cmd
	do
		[ -e "$p" ] || continue
		printf '%-54s = %s\n' "$p" "$(cat "$p" 2>/dev/null | head -c 160 | tr '\n' '|')"
	done
	echo ""
	echo "===== usb ====="
	for n in online present voltage_now current_now voltage_max usb_type type; do
		f="/sys/class/power_supply/usb/$n"
		[ -e "$f" ] || continue
		printf '%-24s = %s\n' "usb/$n" "$(cat "$f" 2>/dev/null)"
	done
	echo ""
	echo "===== Các mục quan trọng của cms_class ====="
	for n in htccc_enable factory_mode_state scene_mode scene_level scene_disable fastchg_current_now fastchg_is_ok adapter_power vfloat_voltage charging_technology charging_speed primary_board_temp main_batt_temp sub_batt_temp bat_btb_therm chg_pmos_temp battery_health_cyclecount battery_health_learning_soh cms_enable disable_charge; do
		f="/sys/class/cms_class/$n"
		[ -e "$f" ] || continue
		printf '%-24s = %s\n' "$n" "$(cat "$f" 2>/dev/null | head -c 300 | tr '\n' '|')"
	done
	echo ""
	echo "===== thermal_zone ====="
	for z in /sys/class/thermal/thermal_zone*; do
		[ -d "$z" ] || continue
		t=$(cat "$z/type" 2>/dev/null)
		v=$(cat "$z/temp" 2>/dev/null)
		[ -n "$t" ] && printf '%-10s %-26s %s\n' "${z##*/}" "$t" "$v"
	done
} > "$WORK/07_sysfs_snapshot.txt" 2>&1

# ------------------------------------------------------------------
# 7. dmesg
# ------------------------------------------------------------------
{
	echo "===== Sạc / Lão hóa / voter (500 dòng gần nhất) ====="
	dmesg 2>/dev/null | grep -iE 'cms_v5|cms_check|aging|vfcs|voter|fchg_fcc|force_active|USER_FCC' | tail -n 500
} > "$WORK/08_dmesg.txt" 2>&1

# ------------------------------------------------------------------
# 8. Thuộc tính
# ------------------------------------------------------------------
{
	getprop 2>/dev/null | grep -iE 'vivo|bbk|charge|batt|ro.product.model|build.version|board.platform'
} > "$WORK/09_getprop.txt" 2>&1

# ------------------------------------------------------------------
# 9. Tiến trình
# ------------------------------------------------------------------
{
	echo "===== Tiến trình liên quan đến module ====="
	ps -A -o pid,ppid,args 2>/dev/null | grep -iE 'vfcs_boost|v2352a|__daemon' | grep -v grep
	echo ""
	echo "===== Kiểm tra daemon còn sống ====="
	if [ -f /data/adb/v2352a_charge_boost.pid ]; then
		p=$(cat /data/adb/v2352a_charge_boost.pid 2>/dev/null)
		echo "pidfile = $p"
		if kill -0 "$p" 2>/dev/null; then echo "Đang chạy: Có"; else echo "Đang chạy: Không (pidfile tồn dư)"; fi
	else
		echo "Không có pidfile (daemon chưa chạy hoặc đang ở chế độ Nguyên bản)"
	fi
} > "$WORK/10_processes.txt" 2>&1

# ------------------------------------------------------------------
# 10. logcat
# ------------------------------------------------------------------
if command -v logcat >/dev/null 2>&1; then
	logcat -d -t 800 2>/dev/null | grep -iE 'vivo.*charg|vfcs|cms_v5|batt' | tail -n 400 > "$WORK/11_logcat.txt" 2>/dev/null
fi
[ -s "$WORK/11_logcat.txt" ] || echo "(logcat không có dòng liên quan hoặc không khả dụng)" > "$WORK/11_logcat.txt"

# ------------------------------------------------------------------
# 11. Thông tin chung
# ------------------------------------------------------------------
{
	echo "===== Module ====="
	echo "name        : $(sed -n 's/^name=//p' "$MODDIR/module.prop" 2>/dev/null)"
	echo "version     : $(sed -n 's/^version=//p' "$MODDIR/module.prop" 2>/dev/null)"
	echo "versionCode : $(sed -n 's/^versionCode=//p' "$MODDIR/module.prop" 2>/dev/null)"
	echo ""
	echo "===== Thiết bị ====="
	echo "ro.product.brand        = $(getprop ro.product.brand)"
	echo "ro.product.marketname   = $(getprop ro.product.marketname)"
	echo "ro.product.model        = $(getprop ro.product.model)"
	echo "ro.product.model.bbk    = $(getprop ro.product.model.bbk)"
	echo "ro.product.vendor.model = $(getprop ro.product.vendor.model)"
	echo "ro.soc.model            = $(getprop ro.soc.model)"
	echo "ro.build.version.release= $(getprop ro.build.version.release)"
	echo "ro.build.version.sdk    = $(getprop ro.build.version.sdk)"
	echo "ro.build.display.id     = $(getprop ro.build.display.id)"
	echo "ro.board.platform       = $(getprop ro.board.platform)"
	echo "ro.build.fingerprint    = $(getprop ro.build.fingerprint)"
	echo ""
	uname -a 2>/dev/null
	echo ""
	echo "boot_id: $(cat /proc/sys/kernel/random/boot_id 2>/dev/null)"
	echo "uptime : $(uptime 2>/dev/null)"
} > "$WORK/12_meta.txt" 2>&1

# ------------------------------------------------------------------
# 12. Đóng gói (toybox tar + gzip)
# ------------------------------------------------------------------
PARENT=$(dirname "$WORK")
BASE=$(basename "$WORK")
OUT="$OUTDIR/$BASE.tar.gz"

tar -czf "$OUT" -C "$PARENT" "$BASE" 2>/dev/null
RC=$?

if [ "$RC" = "0" ] && [ -s "$OUT" ]; then
	SZ=$(wc -c < "$OUT" 2>/dev/null)
	say "=================================================="
	say " Đã tạo gói nhật ký gỡ lỗi"
	say "=================================================="
	say ""
	say " Tệp: $OUT"
	say " Dung lượng: $SZ bytes"
	say " Thư mục gốc: $WORK"
	say ""
	say " Chỉ cần gửi tệp này đi (mở được bằng trình giải nén bất kỳ)"
	say " Có thể tự xóa thư mục gốc nếu không cần."
	say "=================================================="
	RESULT_PATH="$OUT"
else
	say "!! Đóng gói thất bại (rc=$RC). Các tệp gốc nằm tại: $WORK"
	say "   Có thể lấy trực tiếp từng tệp trong thư mục đó."
	RESULT_PATH="$WORK"
fi

# 供 WebUI / action.sh 解析的一行标记
echo "DUMP_PATH=$RESULT_PATH"

exit 0
