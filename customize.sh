#!/system/bin/sh
SKIPUNZIP=0

ui_print " "
ui_print "*****************************************"
ui_print "  HyperOS CN to RU (Universal RRO) v1.0"
ui_print "*****************************************"
ui_print " "

if [ -n "$KSU" ]; then
    ui_print "- KernelSU $KSU_VER detected"
elif [ -n "$APATCH" ]; then
    ui_print "- APatch $APATCH_VER detected"
elif [ -n "$MAGISK_VER_CODE" ]; then
    ui_print "- Magisk $MAGISK_VER detected"
else
    abort "! Install via KernelSU, APatch, or Magisk manager"
fi

API=$(getprop ro.build.version.sdk 2>/dev/null)
ui_print "- Device: $(getprop ro.product.device 2>/dev/null) (Android SDK ${API:-?})"
[ -n "$API" ] && [ "$API" -lt 31 ] && abort "! Requires Android 12 (API 31) or newer"

OVR_COUNT=$(ls "$MODPATH"/system/product/overlay/*.apk 2>/dev/null | wc -l | tr -d ' ')
ui_print "- Installing ${OVR_COUNT} validated Russian RRO overlays..."
ui_print "- Non-destructive: original system APKs stay untouched"

mkdir -p /data/adb/hyperos_cn_to_ru 2>/dev/null
chmod 700 /data/adb/hyperos_cn_to_ru 2>/dev/null

set_perm_recursive "$MODPATH" 0 0 0755 0644
set_perm_recursive "$MODPATH/system/product/overlay" 0 0 0755 0644 u:object_r:system_file:s0
set_perm_recursive "$MODPATH/common" 0 0 0755 0755
set_perm "$MODPATH/post-fs-data.sh" 0 0 0755
set_perm "$MODPATH/service.sh" 0 0 0755
set_perm "$MODPATH/uninstall.sh" 0 0 0755
set_perm "$MODPATH/action.sh" 0 0 0755

ui_print "- Clearing resource/overlay idmap cache..."
rm -rf /data/resource-cache/ru.hyperos.cn2ru* 2>/dev/null

if [ "$BOOTMODE" = "true" ] && [ ! -f /data/adb/hyperos_cn_to_ru/manual_locale ]; then
    CUR_SYS=$(settings get system system_locales 2>/dev/null | tr -d '\r')
    case "$CUR_SYS" in
        ru-RU*|ru_RU*|ru,*) ;;
        *)
            if [ ! -f /data/adb/hyperos_cn_to_ru/orig_locale ] && [ -n "$CUR_SYS" ] && [ "$CUR_SYS" != "null" ]; then
                printf '%s\n' "$CUR_SYS" > /data/adb/hyperos_cn_to_ru/orig_locale 2>/dev/null
            fi
            settings put system system_locales "ru-RU,en-US" 2>/dev/null
            ui_print "- Pre-configured system_locales=ru-RU,en-US (ready on first reboot)"
            ;;
    esac
fi

ui_print "- Done! Reboot to apply full Russian localization."
ui_print " "
