#!/system/bin/sh
# ============================================================
#  vivo / iQOO · OriginOS Fast-Charge Hardware Adapter (HAL)
#  Author: huyzxr (Huy)
#  Repo  : https://github.com/huyzxr/v2352a-charge-boost-vi
# ------------------------------------------------------------
#  Pure POSIX /system/bin/sh · Zero external deps · Play Integrity clean
#  Dedicated multi-model HAL for ALL vivo & iQOO devices (OriginOS / FuntouchOS):
#    1. vivo_voter  (Snapdragon: pmic-votable DCHG_FCC / FCC / MAIN_FCC / USER_*)
#    2. vivo_vfcs   (Dimensity / MTK: /sys/class/vfcs_class/fchg_fcc_ma)
#    3. vivo_cms    (Legacy OriginOS/FuntouchOS: /sys/class/cms_class/fchg_fcc_ma)
#    4. vivo_psy    (vivo V/Y/T series: power_supply/battery/constant_charge_current*)
#    5. readonly    (Non-vivo device or locked kernel -> safe monitor-only)
# ============================================================

VIVO_SYS_ROOT="${VIVO_SYS_ROOT:-}"
VIVO_DATA_DIR="${VIVO_DATA_DIR:-/data/adb}"
VIVO_ORIG_FILE="${VIVO_DATA_DIR}/v2352a_charge_boost.vivo_orig"

VIVO_INIT_DONE=0
VIVO_IS_VIVO_DEV=0
VIVO_BACKEND="readonly"
VIVO_CHANNEL="monitor-only"
VIVO_NODE=""
VIVO_UNIT="mA"
VIVO_SCALE=1
VIVO_VOT_TARGET=""
VIVO_VOT_EFF_MA=""
VIVO_CAN_WRITE=0
VIVO_WROTE=0
VIVO_LAST_WANT=""
VIVO_WHY=""
VIVO_VOT_DIAG=""
VIVO_IDLE_ZERO=0

VIVO_BRAND=""
VIVO_BRAND_LC=""
VIVO_MODEL=""
VIVO_MARKET=""
VIVO_SOC=""
VIVO_ANDROID=""
VIVO_ORIGIN_OS=""
VIVO_CELLS=1
VIVO_DESIGN_MAH=5000
VIVO_HW_CAP_MA=10000
VIVO_HW_CAP_SRC="fallback"
VIVO_EST_W=40
VIVO_VALID_CURRENTS="4765 5765 7720 9720 11720 14100"

VIVO_VOT_KNOWN="DCHG_FCC FCC MAIN_FCC CP_FCC USER_FCC USER_IBAT USER_IBUS USER_INPUT USB_ICL"

# ---- Helpers (pure POSIX) ----

_v_prop() {
	local _k="$1" _v=""
	if [ -n "${VIVO_MOCK_PROPS:-}" ] && [ -f "$VIVO_MOCK_PROPS" ]; then
		_v=$(awk -F'=' -v k="$_k" '$1==k { sub(/^[^=]*=/, ""); print; exit }' "$VIVO_MOCK_PROPS" 2>/dev/null)
	elif command -v getprop >/dev/null 2>&1; then
		_v=$(getprop "$_k" 2>/dev/null)
	fi
	printf '%s' "$_v" | tr -d '\r\n'
}

_v_lower() {
	printf '%s' "$1" | tr 'ABCDEFGHIJKLMNOPQRSTUVWXYZ' 'abcdefghijklmnopqrstuvwxyz'
}

_v_read_first() {
	local _p="$1" _v=""
	[ -r "$_p" ] || return 1
	read -r _v < "$_p" 2>/dev/null || return 1
	printf '%s' "$_v" | tr -d '\r\n'
}

# Verify write permission bit even under UID 0 (prevents selecting 0444 read-only sysfs)
_v_node_writable() {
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

_v_abs_int() {
	local _v="$1"
	case "$_v" in -*) _v="${_v#-}" ;; esac
	case "$_v" in ''|*[!0-9]*) echo ""; return 1 ;; esac
	echo "$_v"
	return 0
}

_v_detect_cur_scale() {
	local _raw _def="${2:-1000}"
	_raw=$(_v_abs_int "$1")
	if [ -z "$_raw" ] || [ "$_raw" -eq 0 ]; then
		echo "$_def"; return 0
	fi
	if [ "$_raw" -ge 100000 ]; then
		echo 1000; return 0
	fi
	if [ "$_raw" -ge 500 ]; then
		echo 1; return 0
	fi
	echo "$_def"
}

_v_to_ma() {
	local _raw
	_raw=$(_v_abs_int "$1")
	[ -n "$_raw" ] && [ "$_raw" -gt 0 ] || { echo ""; return 1; }
	if [ "$_raw" -ge 100000 ]; then
		echo $((_raw / 1000))
	else
		echo "$_raw"
	fi
}

# Read big-endian uint32 from Device Tree binary property
_v_dt_u32() {
	local _f="$1"
	[ -r "$_f" ] || return 1
	od -An -tu1 -v "$_f" 2>/dev/null | awk '
		{ for (i = 1; i <= NF; i++) b[++c] = $i }
		END {
			if (c < 4) exit 1
			printf "%d\n", b[1]*16777216 + b[2]*65536 + b[3]*256 + b[4]
		}'
}

# Friendly SoC names for vivo & iQOO Snapdragon / Dimensity lineup
_v_pretty_soc() {
	local _raw="$1" _lc
	_lc=$(_v_lower "$_raw")
	case "$_lc" in
		sm8850*)           echo "Snapdragon 8 Elite 2" ;;
		sm8750*|sun)       echo "Snapdragon 8 Elite" ;;
		sm8735*)           echo "Snapdragon 8s Gen 4" ;;
		sm8650*|pineapple) echo "Snapdragon 8 Gen 3" ;;
		sm8635*|cliffs)    echo "Snapdragon 8s Gen 3" ;;
		sm8550*|kalama)    echo "Snapdragon 8 Gen 2" ;;
		sm8475*)           echo "Snapdragon 8+ Gen 1" ;;
		sm8450*|taro)      echo "Snapdragon 8 Gen 1" ;;
		sm8350*|lahaina)   echo "Snapdragon 888" ;;
		sm7675*)           echo "Snapdragon 7+ Gen 3" ;;
		sm7550*)           echo "Snapdragon 7 Gen 3" ;;
		sm7475*)           echo "Snapdragon 7+ Gen 2" ;;
		sm7450*)           echo "Snapdragon 7s Gen 2" ;;
		sm7635*)           echo "Snapdragon 7s Gen 3" ;;
		mt6993*)           echo "Dimensity 9500" ;;
		mt6991*)           echo "Dimensity 9400" ;;
		mt6989*)           echo "Dimensity 9300" ;;
		mt6985*)           echo "Dimensity 9200" ;;
		mt6983*)           echo "Dimensity 9000" ;;
		mt6899*)           echo "Dimensity 8400" ;;
		mt6897*)           echo "Dimensity 8300" ;;
		mt6895*)           echo "Dimensity 8100" ;;
		mt6886*)           echo "Dimensity 7200" ;;
		*)                 echo "$_raw" ;;
	esac
}

# Known vivo / iQOO model -> marketing name fallback table
_v_model_to_market() {
	case "$1" in
		V2352A)          echo "iQOO Z9 Turbo" ;;
		V2417A)          echo "iQOO Z9 Turbo+" ;;
		V2353A)          echo "iQOO Z9" ;;
		V2452A|V2453A)   echo "iQOO Z10 Turbo" ;;
		V2408A)          echo "iQOO 13" ;;
		V2324A)          echo "iQOO 12" ;;
		V2329A)          echo "iQOO 12 Pro" ;;
		V2425A)          echo "iQOO Neo10" ;;
		V2426A)          echo "iQOO Neo10 Pro" ;;
		V2463A)          echo "iQOO Neo10 Pro+" ;;
		V2338A)          echo "iQOO Neo9" ;;
		V2339A)          echo "iQOO Neo9 Pro" ;;
		V2339FA)         echo "iQOO Neo9S Pro" ;;
		V2403A)          echo "iQOO Neo9S Pro+" ;;
		V2405A|V2405DA)  echo "vivo X200 Pro" ;;
		V2415A)          echo "vivo X200" ;;
		V2429A)          echo "vivo X200 Pro mini" ;;
		V2454A)          echo "vivo X200 Ultra" ;;
		V2458A)          echo "vivo X200s" ;;
		V2309A)          echo "vivo X100" ;;
		V2324HA)         echo "vivo X100 Pro" ;;
		V2359A)          echo "vivo X100s" ;;
		V2366GA)         echo "vivo X100 Ultra" ;;
		V2337A)          echo "vivo X Fold3 Pro" ;;
		V2303A)          echo "vivo X Fold3" ;;
		*)               echo "" ;;
	esac
}

# ---- Device Metadata Probing ----

vivo_detect_device() {
	local _s="$VIVO_SYS_ROOT" _b _m _mk _soc _soc2 _and _os _osv _v _vb _cfd

	_b=$(_v_prop ro.product.vendor.brand)
	[ -n "$_b" ] || _b=$(_v_prop ro.product.brand)
	[ -n "$_b" ] || _b=$(_v_prop ro.product.manufacturer)
	VIVO_BRAND="${_b:-vivo}"
	VIVO_BRAND_LC=$(_v_lower "$VIVO_BRAND")

	_m=$(_v_prop ro.product.vendor.model)
	[ -n "$_m" ] || _m=$(_v_prop ro.product.model.bbk)
	[ -n "$_m" ] || _m=$(_v_prop ro.product.model)
	[ -n "$_m" ] || _m=$(_v_prop ro.product.odm.model)
	VIVO_MODEL="${_m:-Unknown}"

	# Confirm vivo / iQOO device (by brand OR kernel vfcs_class/cms_class presence)
	VIVO_IS_VIVO_DEV=0
	case "$VIVO_BRAND_LC" in
		*vivo*|*iqoo*|*bbk*) VIVO_IS_VIVO_DEV=1 ;;
	esac
	if [ -d "$_s/sys/class/vfcs_class" ] || [ -d "$_s/sys/class/cms_class" ]; then
		VIVO_IS_VIVO_DEV=1
	fi

	_mk=$(_v_prop ro.vivo.market.name)
	[ -n "$_mk" ] || _mk=$(_v_prop ro.product.marketname)
	[ -n "$_mk" ] || _mk=$(_v_prop ro.product.vendor.marketname)
	[ -n "$_mk" ] || _mk=$(_v_prop ro.product.odm.marketname)
	[ -n "$_mk" ] || _mk=$(_v_model_to_market "$VIVO_MODEL")
	if [ -z "$_mk" ]; then
		case "$(_v_lower "$VIVO_MODEL")" in
			"${VIVO_BRAND_LC}"*) _mk="$VIVO_MODEL" ;;
			*) _mk="$VIVO_BRAND $VIVO_MODEL" ;;
		esac
	fi
	VIVO_MARKET="$_mk"

	_soc=$(_v_prop ro.soc.model)
	[ -n "$_soc" ] || _soc=$(_v_prop ro.board.platform)
	[ -n "$_soc" ] || _soc=$(_v_prop ro.hardware)
	_soc2=$(_v_pretty_soc "$_soc")
	VIVO_SOC="${_soc2:-Unknown SoC}"

	_and=$(_v_prop ro.build.version.release)
	VIVO_ANDROID="${_and:-?}"

	# Detect OriginOS / FuntouchOS version
	_os=$(_v_prop ro.vivo.os.build.display.id)
	[ -n "$_os" ] || _os=$(_v_prop ro.vivo.os.name)
	_osv=$(_v_prop ro.vivo.os.version)
	[ -n "$_osv" ] || _osv=$(_v_prop ro.vivo.rom.version)
	if [ -n "$_os" ]; then
		case "$_os" in
			*OriginOS*|*Funtouch*) VIVO_ORIGIN_OS="$_os" ;;
			*)
				if [ -n "$_osv" ]; then
					VIVO_ORIGIN_OS="OriginOS ${_osv}"
				else
					VIVO_ORIGIN_OS="$_os"
				fi
				;;
		esac
	elif [ -n "$_osv" ]; then
		VIVO_ORIGIN_OS="OriginOS ${_osv}"
	elif [ "$VIVO_IS_VIVO_DEV" = "1" ]; then
		VIVO_ORIGIN_OS="OriginOS"
	else
		VIVO_ORIGIN_OS=""
	fi

	# Detect 1S vs 2S dual-cell FlashCharge battery
	VIVO_CELLS=1
	for _v in \
		"$_s/sys/class/power_supply/battery/voltage_now" \
		"$_s/sys/class/power_supply/battery/voltage_max_design" \
		"$_s/sys/class/power_supply/bms/voltage_now"
	do
		_vb=$(_v_read_first "$_v" 2>/dev/null)
		_vb=$(_v_abs_int "$_vb")
		[ -n "$_vb" ] || continue
		[ "${#_vb}" -ge 6 ] && _vb=$((_vb / 1000))
		if [ "$_vb" -ge 6500 ] && [ "$_vb" -le 10500 ]; then
			VIVO_CELLS=2
			break
		fi
	done

	# Read design capacity in mAh
	VIVO_DESIGN_MAH=5000
	for _v in \
		"$_s/sys/class/power_supply/battery/charge_full_design" \
		"$_s/sys/class/power_supply/bms/charge_full_design" \
		"$_s/sys/class/power_supply/battery/charge_full"
	do
		_cfd=$(_v_read_first "$_v" 2>/dev/null)
		_cfd=$(_v_abs_int "$_cfd")
		[ -n "$_cfd" ] || continue
		[ "$_cfd" -ge 100000 ] && _cfd=$((_cfd / 1000))
		if [ "$_cfd" -ge 1500 ] && [ "$_cfd" -le 25000 ]; then
			VIVO_DESIGN_MAH="$_cfd"
			break
		fi
	done
}

# ---- Qualcomm PMIC Votable Domain Analyzer (vivo / iQOO Snapdragon) ----
# Strictly rejects percentage/multiplier voters (< 500, e.g. USER_IBAT=120)
# Never rejects DCHG_FCC on vivo/iQOO, and never misparses negative -22 (-EINVAL)
_v_probe_votable() {
	local _vroot="$1" _name="$2" _d _st _res _live _val _scale _unit _ma
	_d="$_vroot/$_name"
	[ -d "$_d" ] || return 1
	[ -f "$_d/force_active" ] && [ -f "$_d/force_val" ] || return 1

	_st=""
	[ -r "$_d/status" ] && _st=$(cat "$_d/status" 2>/dev/null)

	if [ -n "$_st" ]; then
		_res=$(printf '%s\n' "$_st" | awk '
			BEGIN { live=0; eff=0; max_en=0; max_any=0 }
			{
				line = $0
				if (index(line, "DEBUG_FORCE") > 0) next
				# Ignore negative kernel errno values like v=-22 or val=-22
				val = -1
				if (match(line, /(^|[^a-zA-Z0-9_])v=-?[0-9]+/)) {
					s = substr(line, RSTART, RLENGTH)
					sub(/^.*v=/, "", s)
					val = s + 0
				} else if (match(line, /(^|[^a-zA-Z0-9_])val=-?[0-9]+/)) {
					s = substr(line, RSTART, RLENGTH)
					sub(/^.*val=/, "", s)
					val = s + 0
				} else if (tolower(line) ~ /effective/ && match(line, /(:[ \t]*|now[ \t]+)-?[0-9]+/)) {
					s = substr(line, RSTART, RLENGTH)
					sub(/^[^0-9-]*/, "", s)
					val = s + 0
				}
				if (tolower(line) ~ /effective/) {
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

	# Reject percentage/multiplier domain voters (e.g. vivo USER_IBAT=61..135)
	# Exception: DCHG_FCC is always the official mA current votable on vivo/iQOO
	if [ "$_name" != "DCHG_FCC" ] && [ "$_val" -gt 0 ] && [ "$_val" -lt 500 ]; then
		return 1
	fi

	if [ "$_val" -ge 100000 ]; then
		_scale=1000; _unit="uA"; _ma=$((_val / 1000))
	elif [ "$_val" -ge 500 ]; then
		_scale=1; _unit="mA"; _ma="$_val"
	else
		case "$_name" in
			DCHG_FCC|USER_IBAT|USER_IBUS) _scale=1; _unit="mA"; _ma="" ;;
			*)                            _scale=1000; _unit="uA"; _ma="" ;;
		esac
	fi

	echo "${_live}|${_scale}|${_unit}|${_ma}"
	return 0
}

# ---- vivo / iQOO Backend Probing ----

vivo_probe_backend() {
	local _s="$VIVO_SYS_ROOT" _vroot _t _info _live _sc _unit _ma _p _raw
	local _best_t="" _best_sc="" _best_u="" _best_ma=""

	VIVO_BACKEND="readonly"
	VIVO_CHANNEL="monitor-only"
	VIVO_NODE=""
	VIVO_UNIT="mA"
	VIVO_SCALE=1
	VIVO_VOT_TARGET=""
	VIVO_VOT_EFF_MA=""
	VIVO_CAN_WRITE=0
	VIVO_IDLE_ZERO=0
	VIVO_WHY=""

	# Strict vivo / iQOO device gate: do NOT hook non-vivo OEM hardware
	if [ "$VIVO_IS_VIVO_DEV" != "1" ]; then
		VIVO_BACKEND="readonly"
		VIVO_CHANNEL="non-vivo"
		VIVO_CAN_WRITE=0
		VIVO_WHY="Module này được thiết kế chuyên biệt cho thiết bị vivo / iQOO (OriginOS / FuntouchOS)"
		return 1
	fi

	# Record whether fchg_fcc_ma is idle=0 (V2352A / modern voter architecture)
	if [ -e "$_s/sys/class/vfcs_class/fchg_fcc_ma" ]; then
		_raw=$(_v_read_first "$_s/sys/class/vfcs_class/fchg_fcc_ma" 2>/dev/null)
		[ "$_raw" = "0" ] && VIVO_IDLE_ZERO=1
	fi

	# 1. vivo / iQOO Snapdragon PMIC Voter (highest priority — avoids protocol renegotiation!)
	_vroot="$_s/sys/kernel/debug/pmic-votable"
	VIVO_VOT_DIAG="mntns=${_VFCS_MNTNS:-0}"
	if [ -z "$_s" ] && [ ! -d "$_vroot" ] && command -v _dbg_mount >/dev/null 2>&1; then
		_dbg_mount
		VIVO_VOT_DIAG="${VIVO_VOT_DIAG} dbg_rc=$?"
	fi
	if [ -d "$_vroot" ]; then
		VIVO_VOT_DIAG="${VIVO_VOT_DIAG} vroot=1"
		for _t in DCHG_FCC FCC MAIN_FCC CP_FCC USER_FCC USER_IBAT USER_IBUS USB_ICL; do
			_info=$(_v_probe_votable "$_vroot" "$_t") || continue
			_live="${_info%%|*}"; _info="${_info#*|}"
			_sc="${_info%%|*}";   _info="${_info#*|}"
			_unit="${_info%%|*}"; _ma="${_info#*|}"
			if [ "$_t" = "DCHG_FCC" ]; then
				_best_t="$_t"; _best_sc="$_sc"; _best_u="$_unit"; _best_ma="$_ma"
				break
			fi
			if [ "$_live" = "1" ]; then
				_best_t="$_t"; _best_sc="$_sc"; _best_u="$_unit"; _best_ma="$_ma"
				break
			elif [ -z "$_best_t" ]; then
				_best_t="$_t"; _best_sc="$_sc"; _best_u="$_unit"; _best_ma="$_ma"
			fi
		done
		if [ -n "$_best_t" ]; then
			VIVO_BACKEND="vivo_voter"
			VIVO_VOT_TARGET="$_best_t"
			VIVO_SCALE="$_best_sc"
			VIVO_UNIT="$_best_u"
			VIVO_VOT_EFF_MA="$_best_ma"
			VIVO_CHANNEL="$_best_t"
			[ -e "$_s/sys/class/vfcs_class/fchg_fcc_ma" ] && VIVO_NODE="$_s/sys/class/vfcs_class/fchg_fcc_ma"
			VIVO_CAN_WRITE=1
			return 0
		fi
		VIVO_VOT_DIAG="${VIVO_VOT_DIAG} match=0"
	else
		VIVO_VOT_DIAG="${VIVO_VOT_DIAG} vroot=0"
	fi

	# 2. vivo / iQOO VFCS FlashCharge Sysfs (/sys/class/vfcs_class/fchg_fcc_ma)
	_p="$_s/sys/class/vfcs_class/fchg_fcc_ma"
	if _v_node_writable "$_p"; then
		VIVO_BACKEND="vivo_vfcs"
		VIVO_NODE="$_p"
		VIVO_UNIT="mA"
		VIVO_SCALE=1
		VIVO_CHANNEL="fchg_fcc_ma"
		VIVO_CAN_WRITE=1
		return 0
	fi

	# 3. Legacy OriginOS / FuntouchOS CMS Sysfs
	for _p in \
		"$_s/sys/class/cms_class/fchg_fcc_ma" \
		"$_s/sys/class/cms_class/chg_cur_limit"
	do
		if _v_node_writable "$_p"; then
			_raw=$(_v_read_first "$_p" 2>/dev/null)
			_sc=$(_v_detect_cur_scale "$_raw" 1)
			VIVO_BACKEND="vivo_cms"
			VIVO_NODE="$_p"
			VIVO_SCALE="$_sc"
			[ "$_sc" = "1000" ] && VIVO_UNIT="uA" || VIVO_UNIT="mA"
			VIVO_CHANNEL="cms_class/${_p##*/}"
			VIVO_CAN_WRITE=1
			return 0
		fi
	done

	# 4. vivo V/Y/T series or FuntouchOS standard power_supply fallback
	for _p in \
		"$_s/sys/class/power_supply/battery/constant_charge_current" \
		"$_s/sys/class/power_supply/battery/constant_charge_current_max" \
		"$_s/sys/class/power_supply/main/constant_charge_current_max"
	do
		if _v_node_writable "$_p"; then
			_raw=$(_v_read_first "$_p" 2>/dev/null)
			_sc=$(_v_detect_cur_scale "$_raw" 1000)
			VIVO_BACKEND="vivo_psy"
			VIVO_NODE="$_p"
			VIVO_SCALE="$_sc"
			[ "$_sc" = "1000" ] && VIVO_UNIT="uA" || VIVO_UNIT="mA"
			VIVO_CHANNEL="${_p#*/power_supply/}"
			VIVO_CAN_WRITE=1
			return 0
		fi
	done

	VIVO_BACKEND="readonly"
	VIVO_CHANNEL="monitor-only"
	VIVO_CAN_WRITE=0
	VIVO_WHY="Kernel máy vivo/iQOO này không mở node điều khiển sạc (chế độ chỉ giám sát)"
	return 1
}

# ---- vivo / iQOO Device Tree & Safe Hardware Ceiling Derivation ----

_v_build_valid_steps() {
	local _cap="$1" _out="" _pct _v _prev=""
	if [ "$VIVO_MODEL" = "V2352A" ] && [ "$_cap" = "14100" ]; then
		echo "4765 5765 7720 9720 11720 14100"
		return 0
	fi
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

vivo_dt_cur_max() {
	local _s="$VIVO_SYS_ROOT" _f _v
	for _f in \
		"$_s/sys/firmware/devicetree/base/soc/vfcs/vivo,fchg-curr-max-ma" \
		"$_s/sys/firmware/devicetree/base/vfcs/vivo,fchg-curr-max-ma" \
		"$_s/sys/firmware/devicetree/base/vivo,fchg-curr-max-ma" \
		"$_s/sys/firmware/devicetree/base/soc/qcom,pmic_glink/cms_v5/vivo,fchg-curr-max-ma" \
		"$_s/sys/firmware/devicetree/base/soc/qcom,pmic_glink/cms_v5/single_charger_board/vivo,fchg-curr-max-ma"
	do
		[ -r "$_f" ] || continue
		_v=$(_v_dt_u32 "$_f" 2>/dev/null)
		case "$_v" in ''|*[!0-9]*|0) continue ;; esac
		if [ "$_v" -ge 1500 ] && [ "$_v" -le 25000 ]; then
			echo "$_v"
			return 0
		fi
	done
	return 1
}

vivo_calc_hw_cap() {
	local _s="$VIVO_SYS_ROOT" _best=0 _src="" _dt _p _raw _ma

	# Priority 1: Official vivo Device Tree calibration (vivo,fchg-curr-max-ma)
	_dt=$(vivo_dt_cur_max 2>/dev/null)
	case "$_dt" in ''|*[!0-9]*) _dt="" ;; esac
	if [ -n "$_dt" ] && [ "$_dt" -ge 1500 ] && [ "$_dt" -le 22000 ]; then
		_best="$_dt"
		_src="vivo_dt"
	fi

	# Priority 2: Qualcomm voter effective / active FCHG_DEFAULT value
	if [ "$_best" -le 0 ]; then
		case "$VIVO_VOT_EFF_MA" in
			''|*[!0-9]*) ;;
			*)
				if [ "$VIVO_VOT_EFF_MA" -ge 1500 ] && [ "$VIVO_VOT_EFF_MA" -le 22000 ]; then
					_best="$VIVO_VOT_EFF_MA"
					_src="voter_eff"
				fi
				;;
		esac
	fi

	# Priority 3: power_supply max current
	if [ "$_best" -le 0 ]; then
		for _p in \
			"$_s/sys/class/power_supply/battery/constant_charge_current_max" \
			"$_s/sys/class/power_supply/main/constant_charge_current_max"
		do
			_raw=$(_v_read_first "$_p" 2>/dev/null) || continue
			_ma=$(_v_to_ma "$_raw") || continue
			if [ "$_ma" -ge 1500 ] && [ "$_ma" -le 22000 ]; then
				_best="$_ma"; _src="psy_max"; break
			fi
		done
	fi

	# Priority 4: Known V2352A fallback or battery design capacity 1.2C
	if [ "$_best" -le 0 ]; then
		if [ "$VIVO_MODEL" = "V2352A" ]; then
			_best=14100; _src="v2352a_spec"
		else
			_best=$(( (VIVO_DESIGN_MAH * 12 / 10 + 50) / 100 * 100 ))
			[ "$_best" -lt 3000 ] && _best=3000
			[ "$_best" -gt 12000 ] && _best=12000
			_src="design_cap"
		fi
	fi

	[ "$_best" -lt 2000 ] && _best=2000
	[ "$_best" -gt 20000 ] && _best=20000

	VIVO_HW_CAP_MA="$_best"
	VIVO_HW_CAP_SRC="${_src:-fallback}"
	VIVO_VALID_CURRENTS=$(_v_build_valid_steps "$VIVO_HW_CAP_MA")

	if [ "$VIVO_MODEL" = "V2352A" ]; then
		VIVO_EST_W=40
	else
		VIVO_EST_W=$((VIVO_HW_CAP_MA * VIVO_CELLS * 42 / 10000))
		[ "$VIVO_EST_W" -lt 15 ] && VIVO_EST_W=15
	fi
	return 0
}

# ---- Init ----

vivo_init() {
	[ "$VIVO_INIT_DONE" = "1" ] && return 0
	VIVO_INIT_DONE=1
	vivo_detect_device
	vivo_probe_backend >/dev/null 2>&1
	vivo_calc_hw_cap >/dev/null 2>&1
	return 0
}

# ---- First-Time Atomic Original Value Backup ----

vivo_backup_node() {
	local _tag="$1" _path="$2" _val="" _line
	[ -n "$_path" ] && [ -r "$_path" ] || return 0
	if [ -f "$VIVO_ORIG_FILE" ]; then
		while IFS= read -r _line; do
			case "$_line" in "${_tag}|${_path}|"*) return 0 ;; esac
		done < "$VIVO_ORIG_FILE" 2>/dev/null
	fi
	_val=$(_v_read_first "$_path" 2>/dev/null)
	[ -n "$_val" ] || return 0
	mkdir -p "$VIVO_DATA_DIR" 2>/dev/null
	printf '%s|%s|%s\n' "$_tag" "$_path" "$_val" >> "$VIVO_ORIG_FILE" 2>/dev/null
	return 0
}

# ---- Apply Target Current (mA) for Any vivo / iQOO Backend ----

vivo_apply() {
	local _ma="$1" _raw _cur _fa _d _diff _tol _s _vroot
	_s="$VIVO_SYS_ROOT"
	_vroot="$_s/sys/kernel/debug/pmic-votable"

	case "$_ma" in ''|*[!0-9]*) return 1 ;; esac
	[ "$_ma" -lt 500 ] && return 1
	[ "$_ma" -gt "$VIVO_HW_CAP_MA" ] && _ma="$VIVO_HW_CAP_MA"

	case "$VIVO_BACKEND" in
		vivo_voter)
			[ -n "$VIVO_VOT_TARGET" ] || return 1
			_d="$_vroot/$VIVO_VOT_TARGET"
			[ -d "$_d" ] || return 1
			_raw=$((_ma * VIVO_SCALE))

			if [ "${VOT_WROTE:-0}" = "0" ] && command -v vot_backup >/dev/null 2>&1; then
				vot_backup
			fi

			_cur=$(_v_read_first "$_d/force_val" 2>/dev/null)
			_fa=$(_v_read_first "$_d/force_active" 2>/dev/null)
			if [ "$_cur" = "$_raw" ] && [ "$_fa" = "1" ]; then
				VIVO_WROTE=1; VOT_WROTE=1; VIVO_LAST_WANT="$_ma"; VOT_LAST_WANT="$_ma"
				return 0
			fi

			printf '%s\n' "$_raw" > "$_d/force_val" 2>/dev/null || return 1
			printf '1\n' > "$_d/force_active" 2>/dev/null || return 1

			_cur=$(_v_read_first "$_d/force_val" 2>/dev/null)
			_fa=$(_v_read_first "$_d/force_active" 2>/dev/null)
			case "$_cur" in ''|*[!0-9]*) _cur="" ;; esac
			if [ "$_fa" != "1" ] || [ -z "$_cur" ]; then
				vivo_restore >/dev/null 2>&1
				return 1
			fi
			_diff=$((_cur - _raw))
			[ "$_diff" -lt 0 ] && _diff=$((- _diff))
			_tol=$((_raw * 15 / 100 + 100 * VIVO_SCALE))
			if [ "$_diff" -gt "$_tol" ]; then
				vivo_restore >/dev/null 2>&1
				return 1
			fi
			VIVO_WROTE=1; VOT_WROTE=1; VIVO_LAST_WANT="$_ma"; VOT_LAST_WANT="$_ma"
			return 0
			;;

		vivo_vfcs|vivo_cms|vivo_psy)
			[ -n "$VIVO_NODE" ] && [ -e "$VIVO_NODE" ] || return 1
			vivo_backup_node "$VIVO_BACKEND" "$VIVO_NODE"
			_raw=$((_ma * VIVO_SCALE))
			_cur=$(_v_read_first "$VIVO_NODE" 2>/dev/null)
			if [ "$_cur" != "$_raw" ]; then
				printf '%s\n' "$_raw" > "$VIVO_NODE" 2>/dev/null || return 1
			fi
			VIVO_WROTE=1; VIVO_LAST_WANT="$_ma"
			return 0
			;;

		*)
			return 1
			;;
	esac
}

# ---- Symmetric Model-Aware Restore ----
# · Snapdragon vivo_voter: releases force_active=0 (and resets V2352A fchg_fcc_ma=0 if non-0)
# · Dimensity vivo_vfcs  : restores exact backed-up non-0 original value (NEVER writes 0 and kills charging!)
# · Legacy vivo_cms/psy  : restores exact backed-up original value

vivo_restore() {
	local _s _vroot _restored="" _tag _path _orig _t _d _scope _cur
	_s="$VIVO_SYS_ROOT"
	_vroot="$_s/sys/kernel/debug/pmic-votable"

	# 1. Release PMIC votables
	if [ "$VIVO_BACKEND" = "vivo_voter" ] || [ "${VOT_SWEEP_ALL:-0}" = "1" ]; then
		if [ "${VOT_SWEEP_ALL:-0}" = "1" ]; then
			_scope="$VIVO_VOT_TARGET $VIVO_VOT_KNOWN"
		else
			_scope="$VIVO_VOT_TARGET"
		fi
		for _t in $_scope; do
			[ -n "$_t" ] || continue
			_d="$_vroot/$_t"
			[ -f "$_d/force_active" ] || continue
			if [ "$(_v_read_first "$_d/force_active" 2>/dev/null)" = "1" ]; then
				printf '0\n' > "$_d/force_active" 2>/dev/null
				# Reset force_val=0 on mA-domain DCHG_FCC cleanly
				[ "$_t" = "DCHG_FCC" ] && printf '0\n' > "$_d/force_val" 2>/dev/null
				_restored="${_restored} voter:${_t}=0"
			fi
		done
		VOT_WROTE=0
	fi

	# 2. Restore backed-up sysfs values (vivo_vfcs Dimensity non-0 / vivo_cms / vivo_psy)
	if [ -s "$VIVO_ORIG_FILE" ]; then
		while IFS='|' read -r _tag _path _orig; do
			[ -n "$_path" ] && [ -e "$_path" ] && [ -n "$_orig" ] || continue
			printf '%s\n' "$_orig" > "$_path" 2>/dev/null && \
				_restored="${_restored} ${_tag}=${_orig}"
		done < "$VIVO_ORIG_FILE" 2>/dev/null
	elif [ "$VIVO_BACKEND" = "vivo_voter" ] && [ -n "$VIVO_NODE" ] && [ -e "$VIVO_NODE" ]; then
		# V2352A / voter-based vivo: fchg_fcc_ma factory idle is 0
		_cur=$(_v_read_first "$VIVO_NODE" 2>/dev/null)
		if [ -n "$_cur" ] && [ "$_cur" != "0" ]; then
			printf '0\n' > "$VIVO_NODE" 2>/dev/null && \
				_restored="${_restored} fchg_fcc_ma=0"
		fi
	fi

	VIVO_WROTE=0
	_restored="${_restored# }"
	if [ -n "$_restored" ]; then
		echo "Khôi phục vivo/iQOO HAL (${VIVO_BACKEND}): ${_restored}"
	else
		echo "Trả về hệ thống vivo/iQOO (${VIVO_BACKEND}, trạng thái nguyên bản)"
	fi
	return 0
}

# ---- Diagnostic Summary ----

vivo_hwinfo() {
	vivo_init
	echo "=== vivo / iQOO OriginOS Charge Boost HAL ==="
	echo "Brand       : $VIVO_BRAND (vivo/iQOO=${VIVO_IS_VIVO_DEV})"
	echo "Market Name : $VIVO_MARKET"
	echo "Model       : $VIVO_MODEL"
	echo "OS          : ${VIVO_ORIGIN_OS:-N/A} · Android $VIVO_ANDROID"
	echo "SoC         : $VIVO_SOC"
	echo "Battery     : ${VIVO_CELLS}S · ${VIVO_DESIGN_MAH} mAh"
	echo "Backend     : $VIVO_BACKEND"
	echo "Channel     : $VIVO_CHANNEL"
	echo "Primary Node: ${VIVO_NODE:-(none)}"
	[ -n "$VIVO_VOT_TARGET" ] && echo "Voter Target: $VIVO_VOT_TARGET (eff=${VIVO_VOT_EFF_MA:-?}mA)"
	echo "Unit / Scale: $VIVO_UNIT (x$VIVO_SCALE)"
	echo "Can Write   : $VIVO_CAN_WRITE"
	echo "HW Cap (mA) : $VIVO_HW_CAP_MA (src=$VIVO_HW_CAP_SRC, est=${VIVO_EST_W}W)"
	echo "Presets (mA): $VIVO_VALID_CURRENTS"
	[ -n "$VIVO_VOT_DIAG" ] && echo "Voter Diag  : $VIVO_VOT_DIAG"
	[ -n "$VIVO_WHY" ] && echo "Note        : $VIVO_WHY"
	return 0
}
