#!/system/bin/sh
# Cấp quyền thực thi cho toàn bộ script trong module (vì core/bin nằm ngoài system/bin)
set_perm "$MODPATH/core/bin/vfcs_boost" 0 0 0755
set_perm "$MODPATH/service.sh" 0 0 0755
set_perm "$MODPATH/action.sh" 0 0 0755
set_perm "$MODPATH/logdump.sh" 0 0 0755
set_perm "$MODPATH/uninstall.sh" 0 0 0755
