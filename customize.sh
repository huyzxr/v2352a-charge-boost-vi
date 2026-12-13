#!/system/bin/sh
# iQOO Z9 Turbo (V2352A) Charge Boost · Installer Hook (Play Integrity Clean)
# Sets 0755 permissions on core/bin & module scripts (zero system/ overlay)

set_perm "$MODPATH/core/bin/vfcs_boost" 0 0 0755
set_perm "$MODPATH/service.sh" 0 0 0755
set_perm "$MODPATH/action.sh" 0 0 0755
set_perm "$MODPATH/logdump.sh" 0 0 0755
set_perm "$MODPATH/uninstall.sh" 0 0 0755

# Dọn tệp tạm cũ nếu nâng cấp từ bản v4.0/v4.1
rm -f /data/adb/v2352a_charge_boost.vivo_orig /data/adb/v2352a_charge_boost.univ_orig 2>/dev/null

ui_print "=========================================="
ui_print "  iQOO Z9 Turbo (V2352A) Charge Boost"
ui_print "  Version : v4.2-z9turbo-ios (Pure V2352A)"
ui_print "  UI      : iOS 18 Liquid Glass · VI/EN/RU/ZH"
ui_print "  Channel : DCHG_FCC · DT Cap 14100 mA"
ui_print "  Author  : huyzxr (Huy)"
ui_print "  GitHub  : github.com/huyzxr/v2352a-charge-boost-vi"
ui_print "  Status  : Play Integrity Clean (0 /system mount)"
ui_print "=========================================="
