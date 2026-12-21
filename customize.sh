#!/system/bin/sh
# iQOO Z9 Turbo (V2352A) Charge Boost · Installer Hook (Play Integrity Clean)
# Sets 0755 permissions on core/bin & module scripts (zero system/ overlay)

set_perm "$MODPATH/core/bin/vfcs_boost" 0 0 0755
set_perm "$MODPATH/service.sh" 0 0 0755
set_perm "$MODPATH/action.sh" 0 0 0755
set_perm "$MODPATH/logdump.sh" 0 0 0755
set_perm "$MODPATH/uninstall.sh" 0 0 0755

# Dọn tệp tạm cũ nếu nâng cấp từ bản đa máy cũ
rm -f /data/adb/v2352a_charge_boost.vivo_orig /data/adb/v2352a_charge_boost.univ_orig 2>/dev/null

ui_print "=========================================="
ui_print "  iQOO Z9 Turbo (V2352A) Charge Boost"
ui_print "  Version : v4.3.7-z9turbo-80w (3D Charging Aura + Live GitHub Avatar)"
ui_print "  UI      : iOS 18 Liquid Glass · VI/EN/RU/ZH"
ui_print "  Channel : DCHG_FCC · 14100 mA DT / 17500 mA OC"
ui_print "  Thermal : 3 Battery Profiles (43 / 49.5 / 51C)"
ui_print "  Author  : huyzxr (Huy)"
ui_print "  GitHub  : github.com/huyzxr/v2352a-charge-boost-vi"
ui_print "  Status  : Play Integrity Clean (0 /system mount)"
ui_print "=========================================="
