#!/system/bin/sh
# ============================================================
#  Universal Android Fast-Charge Hardware Adapter Layer (HAL)
#  Author: huyzxr (Huy)
#  Repo  : https://github.com/huyzxr/v2352a-charge-boost-vi
# ------------------------------------------------------------
#  Pure POSIX /system/bin/sh · Zero external deps · Play Integrity clean
#  Dynamically probes device hardware & OEM charging interfaces:
#    1. vivo_voter / vivo_sysfs  (vivo / iQOO Qualcomm & Dimensity)
#    2. oplus_chg                (OPPO / OnePlus / Realme SuperVOOC/VOOC)
#    3. samsung_siop             (Samsung Galaxy SIOP thermal/charge control)
#    4. xiaomi_sysfs             (Xiaomi / Redmi / POCO HyperOS/MIUI)
#    5. qcom_voter               (Generic Qualcomm PMIC pmic-votable, auto uA/mA)
#    6. mtk_sysfs                (MediaTek mtk-master-charger / mtk_battery_cmd)
#    7. generic_psy              (Standard Linux power_supply ABI)
#    8. readonly                 (Safe monitor-only fallback)
# ============================================================

UNIV_SYS_ROOT="${UNIV_SYS_ROOT:-}"
UNIV_DATA_DIR="${UNIV_DATA_DIR:-/data/adb}"
UNIV_ORIG_FILE="${UNIV_DATA_DIR}/v2352a_charge_boost.univ_orig"

UNIV_INIT_DONE=0
UNIV_IS_VIVO=0
UNIV_BACKEND="readonly"
UNIV_CHANNEL="monitor-only"
UNIV_NODE=""
UNIV_AUX_NODE=""
UNIV_AUX_TYPE=""
UNIV_UNIT="mA"
UNIV_SCALE=1
UNIV_AUX_SCALE=1
UNIV_VOT_TARGET=""
UNIV_VOT_EFF_MA=""
UNIV_CAN_WRITE=0
UNIV_WROTE=0
UNIV_LAST_WANT=""
UNIV_WHY=""

UNIV_BRAND=""
UNIV_BRAND_LC=""
UNIV_MODEL=""
UNIV_MARKET=""
UNIV_SOC=""
UNIV_ANDROID=""
UNIV_CELLS=1
UNIV_DESIGN_MAH=5000
UNIV_HW_CAP_MA=6000
UNIV_HW_CAP_SRC="fallback"
UNIV_EST_W=25
UNIV_VALID_CURRENTS="2100 2700 3600 4500 5400 6000"

# All Qualcomm votables that may ever be touched across OEMs (used for cleanup)
UNIV_VOT_KNOWN="DCHG_FCC FCC MAIN_FCC CP_FCC USER_FCC USER_IBAT USER_IBUS USER_INPUT USB_ICL"

# ---- Helpers (pure POSIX, zero bashisms) ----

_u_prop() {
	local _k="$1" _v=""
	if [ -n "${UNIV_MOCK_PROPS:-}" ] && [ -f "$UNIV_MOCK_PROPS" ]; then
		_v=$(awk -F'=' -v k="$_k" '$1==k { sub(/^[^=]*=/, ""); print; exit }' "$UNIV_MOCK_PROPS" 2>/dev/null)
	elif command -v getprop >/dev/null 2>&1; then
		_v=$(getprop "$_k" 2>/dev/null)
	fi
	printf '%s' "$_v" | tr -d '\r\n'
}

_u_lower() {
	printf '%s' "$1" | tr 'ABCDEFGHIJKLMNOPQRSTUVWXYZ' 'abcdefghijklmnopqrstuvwxyz'
}

_u_read_first() {
	local _p="$1" _v=""
	[ -r "$_p" ] || return 1
	read -r _v < "$_p" 2>/dev/null || return 1
	printf '%s' "$_v" | tr -d '\r\n'
}

# Check if a sysfs/proc file is actually writable even when running as UID 0
# (UID 0 passes `test -w` on 0444 files in some shells; verify write permission bit too)
_u_node_writable() {
	local _p="$1" _perm _ls
	[ -e "$_p" ] || return 1
	[ -d "$_p" ] && return 1
	[ -w "$_p" ] || return 1
	_perm=$(stat -L -c '%a' "$_p" 2>/dev/null)
	case "$_perm" in
		*[2367]*) return 0 ;;
		'')
			_ls=$(ls -lL "$_p" 2>/dev/null)
			case "$_ls" in
				-?w*|????w*|???????w*) return 0 ;;
				*) return 1 ;;
			esac
			;;
		*) return 1 ;;
	esac
}

# Normalize numeric value to positive integer; empty on invalid
_u_abs_int() {
	local _v="$1"
	case "$_v" in
		-*) _v="${_v#-}" ;;
	esac
	case "$_v" in
		''|*[!0-9]*) echo ""; return 1 ;;
	esac
	echo "$_v"
	return 0
}

# Detect current node scale: returns 1000 (uA) or 1 (mA)
# $1=raw value  $2=default scale (1000 for Linux power_supply ABI, 1 for OEM mA nodes)
_u_detect_cur_scale() {
	local _raw _def="${2:-1000}"
	_raw=$(_u_abs_int "$1")
	if [ -z "$_raw" ] || [ "$_raw" -eq 0 ]; then
		echo "$_def"
		return 0
	fi
	if [ "$_raw" -ge 100000 ]; then
		echo 1000
		return 0
	fi
	if [ "$_raw" -ge 500 ]; then
		echo 1
		return 0
	fi
	echo "$_def"
	return 0
}

# Normalize a current reading (mA or uA) to mA
_u_to_ma() {
	local _raw
	_raw=$(_u_abs_int "$1")
	[ -n "$_raw" ] || { echo ""; return 1; }
	[ "$_raw" -le 0 ] && { echo ""; return 1; }
	if [ "$_raw" -ge 100000 ]; then
		echo $((_raw / 1000))
	else
		echo "$_raw"
	fi
}

# Map common SoC model/platform codes to readable marketing names
_u_pretty_soc() {
	local _raw="$1" _lc
	_lc=$(_u_lower "$_raw")
	case "$_lc" in
		sm8750*|sun)       echo "Snapdragon 8 Elite" ;;
		sm8650*|pineapple) echo "Snapdragon 8 Gen 3" ;;
		sm8635*|cliffs)    echo "Snapdragon 8s Gen 3" ;;
		sm8735*)           echo "Snapdragon 8s Gen 4" ;;
		sm8550*|kalama)    echo "Snapdragon 8 Gen 2" ;;
		sm8475*)           echo "Snapdragon 8+ Gen 1" ;;
		sm8450*|taro)      echo "Snapdragon 8 Gen 1" ;;
		sm8350*|lahaina)   echo "Snapdragon 888" ;;
		sm8250*|kona)      echo "Snapdragon 865" ;;
		sm7675*)           echo "Snapdragon 7+ Gen 3" ;;
		sm7550*)           echo "Snapdragon 7 Gen 3" ;;
		sm7475*)           echo "Snapdragon 7+ Gen 2" ;;
		sm7450*)           echo "Snapdragon 7s Gen 2" ;;
		sm7635*)           echo "Snapdragon 7s Gen 3" ;;
		mt6991*)           echo "Dimensity 9400" ;;
		mt6989*)           echo "Dimensity 9300" ;;
		mt6985*)           echo "Dimensity 9200" ;;
		mt6983*)           echo "Dimensity 9000" ;;
		mt6899*)           echo "Dimensity 8400" ;;
		mt6897*)           echo "Dimensity 8300" ;;
		mt6895*)           echo "Dimensity 8100" ;;
		mt6893*)           echo "Dimensity 1200" ;;
		mt6886*)           echo "Dimensity 7200" ;;
		s5e9945*)          echo "Exynos 2400" ;;
		s5e9925*)          echo "Exynos 2200" ;;
		s5e8845*)          echo "Exynos 1480" ;;
		zumapro)           echo "Google Tensor G4" ;;
		zuma)              echo "Google Tensor G3" ;;
		gs201)             echo "Google Tensor G2" ;;
		gs101)             echo "Google Tensor" ;;
		*)                 echo "$_raw" ;;
	esac
}

# ---- Device Metadata Probing ----

univ_detect_device() {
	local _s="$UNIV_SYS_ROOT" _v _b _m _mk _soc _soc2 _and _vb _vmax _cfd

	_b=$(_u_prop ro.product.vendor.brand)
	[ -n "$_b" ] || _b=$(_u_prop ro.product.brand)
	[ -n "$_b" ] || _b=$(_u_prop ro.product.manufacturer)
	UNIV_BRAND="${_b:-Android}"
	UNIV_BRAND_LC=$(_u_lower "$UNIV_BRAND")

	_m=$(_u_prop ro.product.vendor.model)
	[ -n "$_m" ] || _m=$(_u_prop ro.product.model)
	[ -n "$_m" ] || _m=$(_u_prop ro.product.odm.model)
	[ -n "$_m" ] || _m=$(_u_prop ro.product.model.bbk)
	UNIV_MODEL="${_m:-Generic}"

	_mk=$(_u_prop ro.product.marketname)
	[ -n "$_mk" ] || _mk=$(_u_prop ro.product.vendor.marketname)
	[ -n "$_mk" ] || _mk=$(_u_prop ro.product.odm.marketname)
	[ -n "$_mk" ] || _mk=$(_u_prop ro.vivo.market.name)
	[ -n "$_mk" ] || _mk=$(_u_prop ro.vendor.oplus.market.name)
	[ -n "$_mk" ] || _mk=$(_u_prop ro.config.marketing_name)
	if [ -z "$_mk" ]; then
		case "$UNIV_MODEL" in
			V2352A) _mk="iQOO Z9 Turbo" ;;
			*)
				if [ -n "$UNIV_BRAND" ] && [ "$UNIV_BRAND" != "Android" ]; then
					case "$(_u_lower "$UNIV_MODEL")" in
						"${UNIV_BRAND_LC}"*) _mk="$UNIV_MODEL" ;;
						*) _mk="$UNIV_BRAND $UNIV_MODEL" ;;
					esac
				else
					_mk="$UNIV_MODEL"
				fi
				;;
		esac
	fi
	UNIV_MARKET="$_mk"

	_soc=$(_u_prop ro.soc.model)
	[ -n "$_soc" ] || _soc=$(_u_prop ro.board.platform)
	[ -n "$_soc" ] || _soc=$(_u_prop ro.hardware)
	[ -n "$_soc" ] || _soc=$(_u_prop ro.chipname)
	_soc2=$(_u_pretty_soc "$_soc")
	UNIV_SOC="${_soc2:-Unknown SoC}"

	_and=$(_u_prop ro.build.version.release)
	UNIV_ANDROID="${_and:-?}"

	# Detect 1S vs 2S dual-cell battery
	UNIV_CELLS=1
	for _v in \
		"$_s/sys/class/power_supply/battery/voltage_now" \
		"$_s/sys/class/power_supply/battery/voltage_max_design" \
		"$_s/sys/class/power_supply/bms/voltage_now"
	do
		_vb=$(_u_read_first "$_v" 2>/dev/null)
		_vb=$(_u_abs_int "$_vb")
		[ -n "$_vb" ] || continue
		[ "${#_vb}" -ge 6 ] && _vb=$((_vb / 1000))
		if [ "$_vb" -ge 6500 ] && [ "$_vb" -le 10500 ]; then
			UNIV_CELLS=2
			break
		fi
	done

	# Read design capacity in mAh
	UNIV_DESIGN_MAH=5000
	for _v in \
		"$_s/sys/class/power_supply/battery/charge_full_design" \
		"$_s/sys/class/power_supply/bms/charge_full_design" \
		"$_s/sys/class/power_supply/battery/charge_full"
	do
		_cfd=$(_u_read_first "$_v" 2>/dev/null)
		_cfd=$(_u_abs_int "$_cfd")
		[ -n "$_cfd" ] || continue
		[ "$_cfd" -ge 100000 ] && _cfd=$((_cfd / 1000))
		if [ "$_cfd" -ge 1500 ] && [ "$_cfd" -le 25000 ]; then
			UNIV_DESIGN_MAH="$_cfd"
			break
		fi
	done
}

# ---- Qualcomm PMIC Votable Domain Analyzer ----
# Inspects $1/$2/status without writing anything.
# Outputs: "live|scale|unit|eff_ma" or empty if rejected/unavailable.
_u_probe_votable() {
	local _vroot="$1" _name="$2" _d _st _res _live _val _scale _unit _ma
	_d="$_vroot/$_name"
	[ -d "$_d" ] || return 1
	_u_node_writable "$_d/force_active" || return 1
	_u_node_writable "$_d/force_val" || return 1

	_st=""
	[ -r "$_d/status" ] && _st=$(cat "$_d/status" 2>/dev/null)

	if [ -n "$_st" ]; then
		_res=$(printf '%s\n' "$_st" | awk '
			BEGIN { live=0; eff=0; max_en=0; max_any=0 }
			{
				line = $0
				if (index(line, "DEBUG_FORCE") > 0) next
				# Extract value after v= or val=
				val = -1
				if (match(line, /v=[0-9]+/)) {
					val = substr(line, RSTART+2, RLENGTH-2) + 0
				} else if (match(line, /val=[0-9]+/)) {
					val = substr(line, RSTART+4, RLENGTH-4) + 0
				}
				if (tolower(line) ~ /effective/) {
					if (val <= 0 && match(line, /[0-9]+/)) {
						val = substr(line, RSTART, RLENGTH) + 0
					}
					if (val > 0 && eff == 0) eff = val
					next
				}
				is_en = (line ~ /en[ \t]*=[ \t]*1/) ? 1 : 0
				if (is_en) {
					live = 1
					if (val > max_en) max_en = val
				}
				if (val > max_any) max_any = val
			}
			END {
				# Prefer max active client (e.g. BATT_PROFILE / FCHG_DEFAULT) over thermally throttled effective
				rep = max_en
				if (rep <= 0) rep = eff
				if (rep <= 0) rep = max_any
				printf "%d|%d\n", live, rep
			}
		')
		_live="${_res%%|*}"
		_val="${_res#*|}"
	else
		_live=0
		_val=0
	fi

	case "$_val" in ''|*[!0-9]*) _val=0 ;; esac
	case "$_live" in ''|*[!0-9]*) _live=0 ;; esac

	# Reject percentage/boolean/multiplier domain voters (e.g. 1..499 like USER_IBAT=120)
	if [ "$_val" -gt 0 ] && [ "$_val" -lt 500 ]; then
		return 1
	fi

	if [ "$_val" -ge 100000 ]; then
		_scale=1000
		_unit="uA"
		_ma=$((_val / 1000))
	elif [ "$_val" -ge 500 ]; then
		_scale=1
		_unit="mA"
		_ma="$_val"
	else
		# Unplugged/empty status: use known ABI default
		case "$_name" in
			DCHG_FCC) _scale=1; _unit="mA"; _ma="" ;;
			*)        _scale=1000; _unit="uA"; _ma="" ;;
		esac
	fi

	echo "${_live}|${_scale}|${_unit}|${_ma}"
	return 0
}

# ---- Multi-OEM Backend Probing ----

univ_probe_backend() {
	local _s="$UNIV_SYS_ROOT" _p _raw _sc _vroot _t _info _live _unit _ma
	local _best_t="" _best_sc="" _best_u="" _best_ma="" _best_live=0

	UNIV_IS_VIVO=0
	UNIV_BACKEND="readonly"
	UNIV_CHANNEL="monitor-only"
	UNIV_NODE=""
	UNIV_AUX_NODE=""
	UNIV_AUX_TYPE=""
	UNIV_UNIT="mA"
	UNIV_SCALE=1
	UNIV_AUX_SCALE=1
	UNIV_VOT_TARGET=""
	UNIV_VOT_EFF_MA=""
	UNIV_CAN_WRITE=0
	UNIV_WHY=""

	# 1. vivo / iQOO native path (100% compatible with existing V2352A / vivo logic)
	if [ -e "$_s/sys/class/vfcs_class/fchg_fcc_ma" ]; then
		UNIV_IS_VIVO=1
		UNIV_CAN_WRITE=1
		UNIV_NODE="$_s/sys/class/vfcs_class/fchg_fcc_ma"
		UNIV_UNIT="mA"
		UNIV_SCALE=1
		_vroot="$_s/sys/kernel/debug/pmic-votable"
		if [ -z "$_s" ] && [ ! -d "$_vroot" ] && command -v _dbg_mount >/dev/null 2>&1; then
			_dbg_mount
		fi
		if [ -d "$_vroot/DCHG_FCC" ] && [ -f "$_vroot/DCHG_FCC/force_active" ]; then
			UNIV_BACKEND="vivo_voter"
			UNIV_VOT_TARGET="DCHG_FCC"
			UNIV_CHANNEL="DCHG_FCC"
		else
			UNIV_BACKEND="vivo_sysfs"
			UNIV_CHANNEL="vfcs_class/fchg_fcc_ma"
		fi
		return 0
	fi

	# 2. OPPO / OnePlus / Realme (oplus_chg cool_down + optional current node)
	for _p in \
		"$_s/sys/class/oplus_chg/battery/cool_down" \
		"$_s/sys/class/oplus_chg/common/cool_down" \
		"$_s/proc/charger/cool_down"
	do
		if _u_node_writable "$_p"; then
			UNIV_BACKEND="oplus_chg"
			UNIV_NODE="$_p"
			UNIV_UNIT="cool_down"
			UNIV_SCALE=1
			UNIV_CHANNEL="oplus_chg/cool_down"
			UNIV_CAN_WRITE=1
			for _ap in \
				"$_s/sys/class/oplus_chg/battery/bcc_current" \
				"$_s/sys/class/power_supply/battery/constant_charge_current_max"
			do
				if _u_node_writable "$_ap"; then
					UNIV_AUX_NODE="$_ap"
					UNIV_AUX_TYPE="oplus_cur"
					_raw=$(_u_read_first "$_ap" 2>/dev/null)
					case "$_ap" in
						*bcc_current) UNIV_AUX_SCALE=$(_u_detect_cur_scale "$_raw" 1) ;;
						*)            UNIV_AUX_SCALE=$(_u_detect_cur_scale "$_raw" 1000) ;;
					esac
					break
				fi
			done
			return 0
		fi
	done

	# 3. Samsung Galaxy (siop_level 0..100%)
	_p="$_s/sys/class/power_supply/battery/siop_level"
	if _u_node_writable "$_p"; then
		UNIV_BACKEND="samsung_siop"
		UNIV_NODE="$_p"
		UNIV_UNIT="pct"
		UNIV_SCALE=1
		UNIV_CHANNEL="battery/siop_level"
		UNIV_CAN_WRITE=1
		return 0
	fi

	# 4. Xiaomi / Redmi / POCO (qcom-battery/restricted_current or battery/constant_charge_current*)
	_p="$_s/sys/class/qcom-battery/restricted_current"
	if _u_node_writable "$_p"; then
		_raw=$(_u_read_first "$_p" 2>/dev/null)
		_sc=$(_u_detect_cur_scale "$_raw" 1000)
		UNIV_BACKEND="xiaomi_sysfs"
		UNIV_NODE="$_p"
		UNIV_SCALE="$_sc"
		[ "$_sc" = "1000" ] && UNIV_UNIT="uA" || UNIV_UNIT="mA"
		UNIV_CHANNEL="qcom-battery/restricted_current"
		UNIV_CAN_WRITE=1
		if _u_node_writable "$_s/sys/class/power_supply/battery/charge_control_limit"; then
			UNIV_AUX_NODE="$_s/sys/class/power_supply/battery/charge_control_limit"
			UNIV_AUX_TYPE="xiaomi_therm_limit"
		fi
		return 0
	fi
	case "$UNIV_BRAND_LC" in
		xiaomi|redmi|poco|blackshark)
			for _p in \
				"$_s/sys/class/power_supply/battery/constant_charge_current" \
				"$_s/sys/class/power_supply/battery/constant_charge_current_max" \
				"$_s/sys/class/power_supply/main/constant_charge_current_max"
			do
				if _u_node_writable "$_p"; then
					_raw=$(_u_read_first "$_p" 2>/dev/null)
					_sc=$(_u_detect_cur_scale "$_raw" 1000)
					UNIV_BACKEND="xiaomi_sysfs"
					UNIV_NODE="$_p"
					UNIV_SCALE="$_sc"
					[ "$_sc" = "1000" ] && UNIV_UNIT="uA" || UNIV_UNIT="mA"
					UNIV_CHANNEL="${_p#*/power_supply/}"
					UNIV_CAN_WRITE=1
					if _u_node_writable "$_s/sys/class/power_supply/battery/charge_control_limit"; then
						UNIV_AUX_NODE="$_s/sys/class/power_supply/battery/charge_control_limit"
						UNIV_AUX_TYPE="xiaomi_therm_limit"
					fi
					return 0
				fi
			done
			;;
	esac

	# 5. Generic Qualcomm PMIC Votable (isolated debugfs namespace!)
	_vroot="$_s/sys/kernel/debug/pmic-votable"
	if [ -z "$_s" ] && [ ! -d "$_vroot" ] && command -v _dbg_mount >/dev/null 2>&1; then
		_dbg_mount
	fi
	if [ -d "$_vroot" ]; then
		for _t in DCHG_FCC FCC MAIN_FCC CP_FCC USER_FCC USB_ICL; do
			_info=$(_u_probe_votable "$_vroot" "$_t") || continue
			_live="${_info%%|*}"; _info="${_info#*|}"
			_sc="${_info%%|*}";   _info="${_info#*|}"
			_unit="${_info%%|*}"; _ma="${_info#*|}"
			if [ "$_live" = "1" ]; then
				_best_t="$_t"; _best_sc="$_sc"; _best_u="$_unit"; _best_ma="$_ma"; _best_live=1
				break
			elif [ -z "$_best_t" ]; then
				_best_t="$_t"; _best_sc="$_sc"; _best_u="$_unit"; _best_ma="$_ma"
			fi
		done
		if [ -n "$_best_t" ]; then
			UNIV_BACKEND="qcom_voter"
			UNIV_VOT_TARGET="$_best_t"
			UNIV_SCALE="$_best_sc"
			UNIV_UNIT="$_best_u"
			UNIV_VOT_EFF_MA="$_best_ma"
			UNIV_CHANNEL="pmic-votable/$_best_t"
			UNIV_CAN_WRITE=1
			return 0
		fi
	fi

	# 6. MediaTek (mtk-master-charger / mtk_battery_cmd)
	for _p in \
		"$_s/sys/class/power_supply/mtk-master-charger/constant_charge_current" \
		"$_s/sys/class/power_supply/mtk-master-charger/constant_charge_current_max" \
		"$_s/sys/class/power_supply/mtk-master-charger/input_current_limit"
	do
		if _u_node_writable "$_p"; then
			_raw=$(_u_read_first "$_p" 2>/dev/null)
			_sc=$(_u_detect_cur_scale "$_raw" 1000)
			UNIV_BACKEND="mtk_sysfs"
			UNIV_NODE="$_p"
			UNIV_SCALE="$_sc"
			[ "$_sc" = "1000" ] && UNIV_UNIT="uA" || UNIV_UNIT="mA"
			UNIV_CHANNEL="${_p#*/power_supply/}"
			UNIV_CAN_WRITE=1
			return 0
		fi
	done
	_p="$_s/proc/mtk_battery_cmd/current_cmd"
	if _u_node_writable "$_p"; then
		UNIV_BACKEND="mtk_sysfs"
		UNIV_NODE="$_p"
		UNIV_UNIT="mtk_cmd"
		UNIV_SCALE=1
		UNIV_CHANNEL="mtk_battery_cmd/current_cmd"
		UNIV_CAN_WRITE=1
		return 0
	fi

	# 7. Generic Linux power_supply ABI (Pixel / Tensor / Honor / Unisoc / Exynos / AOSP)
	for _p in \
		"$_s/sys/class/power_supply/battery/constant_charge_current" \
		"$_s/sys/class/power_supply/battery/constant_charge_current_max" \
		"$_s/sys/class/power_supply/main/constant_charge_current_max" \
		"$_s/sys/class/power_supply/main/constant_charge_current" \
		"$_s/sys/class/power_supply/usb/input_current_limit" \
		"$_s/sys/class/power_supply/usb/current_max"
	do
		if _u_node_writable "$_p"; then
			_raw=$(_u_read_first "$_p" 2>/dev/null)
			_sc=$(_u_detect_cur_scale "$_raw" 1000)
			case "$(_u_lower "$UNIV_SOC")" in
				*dimensity*|*mt6*) UNIV_BACKEND="mtk_sysfs" ;;
				*)                 UNIV_BACKEND="generic_psy" ;;
			esac
			UNIV_NODE="$_p"
			UNIV_SCALE="$_sc"
			[ "$_sc" = "1000" ] && UNIV_UNIT="uA" || UNIV_UNIT="mA"
			UNIV_CHANNEL="${_p#*/power_supply/}"
			UNIV_CAN_WRITE=1
			return 0
		fi
	done

	# 8. Safe Read-Only Monitor Fallback
	UNIV_BACKEND="readonly"
	UNIV_CHANNEL="monitor-only"
	UNIV_CAN_WRITE=0
	UNIV_WHY="Kernel máy không mở giao diện điều khiển dòng sạc (chế độ chỉ giám sát)"
	return 1
}

# ---- Safe Hardware Ceiling Auto-Derivation (Balanced & Safe) ----

_u_build_valid_steps() {
	local _cap="$1" _out="" _pct _v _prev=""
	for _pct in 35 45 60 75 90 100; do
		if [ "$_pct" = "100" ]; then
			_v="$_cap"
		else
			_v=$(( (_cap * _pct / 100 + 50) / 100 * 100 ))
			[ "$_v" -lt 1000 ] && _v=1000
			[ "$_v" -ge "$_cap" ] && continue
		fi
		[ "$_v" = "$_prev" ] && continue
		_prev="$_v"
		_out="$_out $_v"
	done
	echo "${_out# }"
}

univ_calc_hw_cap() {
	local _s="$UNIV_SYS_ROOT" _best=0 _src="" _p _raw _ma

	# vivo devices use their native DT calibration (handled by vfcs_boost cal_dt_max)
	if [ "$UNIV_IS_VIVO" = "1" ]; then
		UNIV_HW_CAP_SRC="vivo_dt"
		if [ "$UNIV_MODEL" = "V2352A" ]; then
			UNIV_HW_CAP_MA=14100
			UNIV_EST_W=40
		else
			UNIV_HW_CAP_MA=14100
			UNIV_EST_W=$((UNIV_HW_CAP_MA * UNIV_CELLS * 42 / 10000))
		fi
		return 0
	fi

	# Priority 1: Kernel-declared *_max / fast-charge ceiling nodes
	for _p in \
		"$_s/sys/class/power_supply/battery/constant_charge_current_max" \
		"$_s/sys/class/power_supply/main/constant_charge_current_max" \
		"$_s/sys/class/power_supply/mtk-master-charger/constant_charge_current_max" \
		"$_s/sys/class/power_supply/battery/batt_tune_fast_charge_current" \
		"$_s/sys/class/oplus_chg/battery/bcc_current"
	do
		_raw=$(_u_read_first "$_p" 2>/dev/null) || continue
		_ma=$(_u_to_ma "$_raw") || continue
		if [ "$_ma" -ge 1500 ] && [ "$_ma" -le 25000 ]; then
			if [ "$_ma" -gt "$_best" ]; then
				_best="$_ma"
				_src="psy_max"
			fi
		fi
	done

	# Priority 2: Qualcomm voter effective/max non-DEBUG client value
	case "$UNIV_VOT_EFF_MA" in
		''|*[!0-9]*) ;;
		*)
			if [ "$UNIV_VOT_EFF_MA" -ge 1500 ] && [ "$UNIV_VOT_EFF_MA" -le 25000 ]; then
				if [ "$UNIV_VOT_EFF_MA" -gt "$_best" ]; then
					_best="$UNIV_VOT_EFF_MA"
					_src="voter_eff"
				fi
			fi
			;;
	esac

	# Priority 3: Current active limit node if no *_max was present
	if [ "$_best" -le 0 ]; then
		for _p in \
			"$_s/sys/class/qcom-battery/restricted_current" \
			"$_s/sys/class/power_supply/battery/constant_charge_current" \
			"$_s/sys/class/power_supply/mtk-master-charger/constant_charge_current"
		do
			_raw=$(_u_read_first "$_p" 2>/dev/null) || continue
			_ma=$(_u_to_ma "$_raw") || continue
			if [ "$_ma" -ge 2000 ] && [ "$_ma" -le 25000 ]; then
				_best="$_ma"
				_src="psy_cur"
				break
			fi
		done
	fi

	# Priority 4: Battery design capacity heuristic (safe 1.2C rate)
	if [ "$_best" -le 0 ]; then
		_best=$(( (UNIV_DESIGN_MAH * 12 / 10 + 50) / 100 * 100 ))
		[ "$_best" -lt 3000 ] && _best=3000
		[ "$_best" -gt 12000 ] && _best=12000
		_src="design_cap"
	fi

	# Global safety clamp: [2000, 20000] mA
	[ "$_best" -lt 2000 ] && _best=2000
	[ "$_best" -gt 20000 ] && _best=20000

	UNIV_HW_CAP_MA="$_best"
	UNIV_HW_CAP_SRC="${_src:-fallback}"
	UNIV_VALID_CURRENTS=$(_u_build_valid_steps "$UNIV_HW_CAP_MA")
	UNIV_EST_W=$((UNIV_HW_CAP_MA * UNIV_CELLS * 42 / 10000))
	[ "$UNIV_EST_W" -lt 10 ] && UNIV_EST_W=10
	return 0
}

# ---- Initialization ----

univ_init() {
	[ "$UNIV_INIT_DONE" = "1" ] && return 0
	UNIV_INIT_DONE=1
	univ_detect_device
	univ_probe_backend >/dev/null 2>&1
	univ_calc_hw_cap >/dev/null 2>&1
	return 0
}

# ---- First-Time Atomic Original Value Backup ----

univ_backup_node() {
	local _tag="$1" _path="$2" _val="" _line
	[ -n "$_path" ] && [ -r "$_path" ] || return 0

	# Already backed up this path? Never overwrite!
	if [ -f "$UNIV_ORIG_FILE" ]; then
		while IFS= read -r _line; do
			case "$_line" in
				"${_tag}|${_path}|"*) return 0 ;;
			esac
		done < "$UNIV_ORIG_FILE" 2>/dev/null
	fi

	_val=$(_u_read_first "$_path" 2>/dev/null)
	[ -n "$_val" ] || return 0
	mkdir -p "$UNIV_DATA_DIR" 2>/dev/null
	printf '%s|%s|%s\n' "$_tag" "$_path" "$_val" >> "$UNIV_ORIG_FILE" 2>/dev/null
	return 0
}

# ---- Universal Apply (Non-Vivo Backends) ----
# Args: $1=target_ma  $2=therm_state(0..3)
# Returns 0 on success, 1 on failure/readonly/circuit-breaker
univ_apply() {
	local _ma="$1" _tstate="${2:-0}" _raw _cur _d _diff _tol _cd _pct _aux_raw _fa
	local _s _vroot
	_s="$UNIV_SYS_ROOT"
	_vroot="$_s/sys/kernel/debug/pmic-votable"

	case "$_ma" in ''|*[!0-9]*) return 1 ;; esac
	[ "$_ma" -lt 500 ] && return 1
	[ "$_ma" -gt "$UNIV_HW_CAP_MA" ] && _ma="$UNIV_HW_CAP_MA"

	case "$UNIV_BACKEND" in
		qcom_voter)
			[ -n "$UNIV_VOT_TARGET" ] || return 1
			_d="$_vroot/$UNIV_VOT_TARGET"
			[ -d "$_d" ] || return 1
			_raw=$((_ma * UNIV_SCALE))

			# Backup voter once if caller provides vot_backup
			if [ "${VOT_WROTE:-0}" = "0" ] && command -v vot_backup >/dev/null 2>&1; then
				vot_backup
			fi

			_cur=$(_u_read_first "$_d/force_val" 2>/dev/null)
			_fa=$(_u_read_first "$_d/force_active" 2>/dev/null)
			if [ "$_cur" = "$_raw" ] && [ "$_fa" = "1" ]; then
				UNIV_WROTE=1; VOT_WROTE=1; UNIV_LAST_WANT="$_ma"; VOT_LAST_WANT="$_ma"
				return 0
			fi

			printf '%s\n' "$_raw" > "$_d/force_val" 2>/dev/null || return 1
			printf '1\n' > "$_d/force_active" 2>/dev/null || return 1

			_cur=$(_u_read_first "$_d/force_val" 2>/dev/null)
			_fa=$(_u_read_first "$_d/force_active" 2>/dev/null)
			case "$_cur" in ''|*[!0-9]*) _cur="" ;; esac
			if [ "$_fa" != "1" ] || [ -z "$_cur" ]; then
				univ_restore >/dev/null 2>&1
				return 1
			fi
			# Allow ±15% quantization tolerance (PMIC 25mA/50mA step rounding)
			_diff=$((_cur - _raw))
			[ "$_diff" -lt 0 ] && _diff=$((- _diff))
			_tol=$((_raw * 15 / 100 + 100 * UNIV_SCALE))
			if [ "$_diff" -gt "$_tol" ]; then
				univ_restore >/dev/null 2>&1
				return 1
			fi
			UNIV_WROTE=1; VOT_WROTE=1; UNIV_LAST_WANT="$_ma"; VOT_LAST_WANT="$_ma"
			return 0
			;;

		xiaomi_sysfs|mtk_sysfs|generic_psy)
			[ -n "$UNIV_NODE" ] && [ -e "$UNIV_NODE" ] || return 1
			if [ "$UNIV_UNIT" = "mtk_cmd" ]; then
				univ_backup_node "mtk_cmd" "$UNIV_NODE"
				printf '0 %s\n' "$_ma" > "$UNIV_NODE" 2>/dev/null || return 1
			else
				univ_backup_node "main" "$UNIV_NODE"
				_raw=$((_ma * UNIV_SCALE))
				_cur=$(_u_read_first "$UNIV_NODE" 2>/dev/null)
				if [ "$_cur" != "$_raw" ]; then
					printf '%s\n' "$_raw" > "$UNIV_NODE" 2>/dev/null || return 1
				fi
			fi
			# Optional Xiaomi thermal charge_control_limit synchronization
			if [ "$UNIV_AUX_TYPE" = "xiaomi_therm_limit" ] && [ -n "$UNIV_AUX_NODE" ] && [ -e "$UNIV_AUX_NODE" ]; then
				univ_backup_node "aux" "$UNIV_AUX_NODE"
				case "$_tstate" in
					0) _cd=0 ;;
					1) _cd=1 ;;
					2) _cd=2 ;;
					*) _cd=3 ;;
				esac
				_cur=$(_u_read_first "$UNIV_AUX_NODE" 2>/dev/null)
				[ "$_cur" != "$_cd" ] && printf '%s\n' "$_cd" > "$UNIV_AUX_NODE" 2>/dev/null
			fi
			UNIV_WROTE=1; UNIV_LAST_WANT="$_ma"
			return 0
			;;

		oplus_chg)
			[ -n "$UNIV_NODE" ] && [ -e "$UNIV_NODE" ] || return 1
			univ_backup_node "oplus_cd" "$UNIV_NODE"
			case "$_tstate" in
				0) _cd=0 ;;
				1) _cd=1 ;;
				2) _cd=2 ;;
				*) _cd=3 ;;
			esac
			_cur=$(_u_read_first "$UNIV_NODE" 2>/dev/null)
			if [ "$_cur" != "$_cd" ]; then
				printf '%s\n' "$_cd" > "$UNIV_NODE" 2>/dev/null || return 1
			fi
			# Optional secondary current cap node on OPPO/OnePlus/Realme
			if [ "$UNIV_AUX_TYPE" = "oplus_cur" ] && [ -n "$UNIV_AUX_NODE" ] && [ -e "$UNIV_AUX_NODE" ]; then
				univ_backup_node "oplus_cur" "$UNIV_AUX_NODE"
				_aux_raw=$((_ma * UNIV_AUX_SCALE))
				_cur=$(_u_read_first "$UNIV_AUX_NODE" 2>/dev/null)
				[ "$_cur" != "$_aux_raw" ] && printf '%s\n' "$_aux_raw" > "$UNIV_AUX_NODE" 2>/dev/null
			fi
			UNIV_WROTE=1; UNIV_LAST_WANT="$_ma"
			return 0
			;;

		samsung_siop)
			[ -n "$UNIV_NODE" ] && [ -e "$UNIV_NODE" ] || return 1
			univ_backup_node "siop" "$UNIV_NODE"
			if [ "$UNIV_HW_CAP_MA" -gt 0 ]; then
				_pct=$((_ma * 100 / UNIV_HW_CAP_MA))
			else
				_pct=100
			fi
			[ "$_pct" -gt 100 ] && _pct=100
			[ "$_pct" -lt 10 ] && _pct=10
			case "$_tstate" in
				1) [ "$_pct" -gt 90 ] && _pct=90 ;;
				2) [ "$_pct" -gt 80 ] && _pct=80 ;;
				3) [ "$_pct" -gt 70 ] && _pct=70 ;;
			esac
			_cur=$(_u_read_first "$UNIV_NODE" 2>/dev/null)
			if [ "$_cur" != "$_pct" ]; then
				printf '%s\n' "$_pct" > "$UNIV_NODE" 2>/dev/null || return 1
			fi
			UNIV_WROTE=1; UNIV_LAST_WANT="$_ma"
			return 0
			;;

		*)
			return 1
			;;
	esac
}

# ---- Symmetric Universal Restore ----

univ_restore() {
	local _s _vroot
	local _restored="" _tag _path _orig _t _d _scope
	_s="$UNIV_SYS_ROOT"
	_vroot="$_s/sys/kernel/debug/pmic-votable"

	# 1. Release Qualcomm votables if active (or sweep all when VOT_SWEEP_ALL=1)
	if [ "$UNIV_BACKEND" = "qcom_voter" ] || [ "${VOT_SWEEP_ALL:-0}" = "1" ]; then
		if [ "${VOT_SWEEP_ALL:-0}" = "1" ]; then
			_scope="$UNIV_VOT_TARGET $UNIV_VOT_KNOWN"
		else
			_scope="$UNIV_VOT_TARGET"
		fi
		for _t in $_scope; do
			[ -n "$_t" ] || continue
			_d="$_vroot/$_t"
			[ -f "$_d/force_active" ] || continue
			if [ "$(_u_read_first "$_d/force_active" 2>/dev/null)" = "1" ]; then
				printf '0\n' > "$_d/force_active" 2>/dev/null
				_restored="${_restored} voter:${_t}=0"
			fi
		done
		VOT_WROTE=0
	fi

	# 2. Restore every backed-up universal sysfs/proc node
	if [ -s "$UNIV_ORIG_FILE" ]; then
		while IFS='|' read -r _tag _path _orig; do
			[ -n "$_path" ] && [ -e "$_path" ] || continue
			if [ "$_tag" = "mtk_cmd" ]; then
				printf '%s\n' "-1 -1" > "$_path" 2>/dev/null && \
					_restored="${_restored} mtk_cmd=-1"
			elif [ -n "$_orig" ]; then
				printf '%s\n' "$_orig" > "$_path" 2>/dev/null && \
					_restored="${_restored} ${_tag}=${_orig}"
			fi
		done < "$UNIV_ORIG_FILE" 2>/dev/null
	fi

	UNIV_WROTE=0
	_restored="${_restored# }"
	if [ -n "$_restored" ]; then
		echo "Khôi phục Universal HAL (${UNIV_BACKEND}): ${_restored}"
	else
		echo "Trả về hệ thống Universal HAL (${UNIV_BACKEND}, không có thay đổi tồn dư)"
	fi
	return 0
}

# ---- Diagnostic Summary ----

univ_hwinfo() {
	univ_init
	echo "=== Universal Charge Boost HAL ==="
	echo "Brand       : $UNIV_BRAND"
	echo "Market Name : $UNIV_MARKET"
	echo "Model       : $UNIV_MODEL"
	echo "SoC         : $UNIV_SOC"
	echo "Android     : $UNIV_ANDROID"
	echo "Battery     : ${UNIV_CELLS}S · ${UNIV_DESIGN_MAH} mAh"
	echo "Is Vivo     : $UNIV_IS_VIVO"
	echo "Backend     : $UNIV_BACKEND"
	echo "Channel     : $UNIV_CHANNEL"
	echo "Primary Node: ${UNIV_NODE:-(none)}"
	[ -n "$UNIV_AUX_NODE" ] && echo "Aux Node    : $UNIV_AUX_NODE ($UNIV_AUX_TYPE)"
	[ -n "$UNIV_VOT_TARGET" ] && echo "Voter Target: $UNIV_VOT_TARGET (eff=${UNIV_VOT_EFF_MA:-?}mA)"
	echo "Unit / Scale: $UNIV_UNIT (x$UNIV_SCALE)"
	echo "Can Write   : $UNIV_CAN_WRITE"
	echo "HW Cap (mA) : $UNIV_HW_CAP_MA (src=$UNIV_HW_CAP_SRC, est=${UNIV_EST_W}W)"
	echo "Presets (mA): $UNIV_VALID_CURRENTS"
	[ -n "$UNIV_WHY" ] && echo "Note        : $UNIV_WHY"
	return 0
}
