#!/system/bin/sh
# Universal Charge Boost · Installer Hook (Play Integrity Clean)
# Sets 0755 permissions on core/bin & module scripts (no system/ overlay)

set_perm "$MODPATH/core/bin/vfcs_boost" 0 0 0755
set_perm "$MODPATH/core/bin/univ_hal.sh" 0 0 0755
set_perm "$MODPATH/service.sh" 0 0 0755
set_perm "$MODPATH/action.sh" 0 0 0755
set_perm "$MODPATH/logdump.sh" 0 0 0755
set_perm "$MODPATH/uninstall.sh" 0 0 0755

ui_print "=========================================="
ui_print "  Universal Charge Boost v4.0 [iOS 18 UI]"
ui_print "  Author : huyzxr (Huy)"
ui_print "  GitHub : github.com/huyzxr/v2352a-charge-boost-vi"
ui_print "=========================================="

if [ -f "$MODPATH/core/bin/univ_hal.sh" ]; then
	(
		. "$MODPATH/core/bin/univ_hal.sh" 2>/dev/null
		univ_init 2>/dev/null
		ui_print "  Device  : ${UNIV_MARKET:-?} (${UNIV_MODEL:-?})"
		ui_print "  SoC     : ${UNIV_SOC:-?} · Android ${UNIV_ANDROID:-?}"
		ui_print "  Backend : ${UNIV_BACKEND:-?} (${UNIV_CHANNEL:-?})"
		ui_print "  Safe Cap: ${UNIV_HW_CAP_MA:-?} mA (~${UNIV_EST_W:-?}W, ${UNIV_CELLS:-1}S)"
		if [ "${UNIV_CAN_WRITE:-0}" = "1" ]; then
			ui_print "  Status  : Ready · Play Integrity Clean"
		else
			ui_print "  Status  : Read-only monitor (locked kernel)"
		fi
	) || true
fi
ui_print "=========================================="
