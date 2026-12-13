#!/system/bin/sh
# vivo / iQOO OriginOS Charge Boost · Installer Hook (Play Integrity Clean)
# Sets 0755 permissions on core/bin & module scripts (zero system/ overlay)

set_perm "$MODPATH/core/bin/vfcs_boost" 0 0 0755
set_perm "$MODPATH/core/bin/vivo_hal.sh" 0 0 0755
set_perm "$MODPATH/service.sh" 0 0 0755
set_perm "$MODPATH/action.sh" 0 0 0755
set_perm "$MODPATH/logdump.sh" 0 0 0755
set_perm "$MODPATH/uninstall.sh" 0 0 0755

ui_print "=========================================="
ui_print "  vivo / iQOO Charge Boost v4.1 [OriginOS]"
ui_print "  iOS 18 Liquid Glass UI · VI/EN/RU/ZH"
ui_print "  Author : huyzxr (Huy)"
ui_print "  GitHub : github.com/huyzxr/v2352a-charge-boost-vi"
ui_print "=========================================="

if [ -f "$MODPATH/core/bin/vivo_hal.sh" ]; then
	(
		. "$MODPATH/core/bin/vivo_hal.sh" 2>/dev/null
		vivo_init 2>/dev/null
		ui_print "  Device  : ${VIVO_MARKET:-?} (${VIVO_MODEL:-?})"
		ui_print "  System  : ${VIVO_ORIGIN_OS:-OriginOS} · Android ${VIVO_ANDROID:-?}"
		ui_print "  SoC     : ${VIVO_SOC:-?} · ${VIVO_CELLS:-1}S"
		ui_print "  Backend : ${VIVO_BACKEND:-?} (${VIVO_CHANNEL:-?})"
		ui_print "  DT Cap  : ${VIVO_HW_CAP_MA:-?} mA (~${VIVO_EST_W:-?}W)"
		if [ "${VIVO_IS_VIVO_DEV:-0}" != "1" ]; then
			ui_print "  WARNING : Non-vivo/iQOO device detected!"
			ui_print "            Module will run in Safe Read-Only Monitor mode."
		elif [ "${VIVO_CAN_WRITE:-0}" = "1" ]; then
			ui_print "  Status  : Ready · Play Integrity Clean"
		else
			ui_print "  Status  : Read-only monitor (locked kernel)"
		fi
	) || true
fi
ui_print "=========================================="
