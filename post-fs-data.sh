#!/system/bin/sh
# Pre-boot stage: ensure ru-RU locale property unless user switched to manual mode.
MODDIR="${0%/*}"
DATA_DIR="/data/adb/hyperos_cn_to_ru"

[ -f "${MODDIR}/disable" ] && exit 0
[ -f "${DATA_DIR}/manual_locale" ] && exit 0

RP="$(command -v resetprop 2>/dev/null)"
if [ -z "$RP" ]; then
    for CAND in /data/adb/ksu/bin/resetprop /data/adb/ap/bin/resetprop /data/adb/magisk/resetprop; do
        [ -x "$CAND" ] && { RP="$CAND"; break; }
    done
fi

if [ -n "$RP" ]; then
    CUR=$(getprop persist.sys.locale 2>/dev/null)
    case "$CUR" in
        ru|ru-*) ;;
        *)
            "$RP" -n persist.sys.locale ru-RU 2>/dev/null
            ;;
    esac
fi

exit 0
