#!/system/bin/sh
DATA_DIR="/data/adb/hyperos_cn_to_ru"

# Disable all module overlays cleanly
cmd overlay list 2>/dev/null | grep '\[x\].*ru\.hyperos\.cn2ru\.' | awk '{print $NF}' | while IFS= read -r PKG; do
    [ -n "$PKG" ] && cmd overlay disable --user 0 "$PKG" >/dev/null 2>&1
done

# Restore original system locale if we saved one and user didn't override manually
if [ -f "${DATA_DIR}/orig_locale" ] && [ ! -f "${DATA_DIR}/manual_locale" ]; then
    ORIG=$(cat "${DATA_DIR}/orig_locale" 2>/dev/null | tr -d '\r\n')
    if [ -n "$ORIG" ]; then
        settings put system system_locales "$ORIG" 2>/dev/null
        RP=$(command -v resetprop 2>/dev/null)
        [ -x "$RP" ] || for CAND in /data/adb/ksu/bin/resetprop /data/adb/ap/bin/resetprop /data/adb/magisk/resetprop; do
            [ -x "$CAND" ] && { RP="$CAND"; break; }
        done
        [ -x "$RP" ] && "$RP" -p persist.sys.locale "${ORIG%%,*}" 2>/dev/null
    fi
fi

rm -rf /data/resource-cache/ru.hyperos.cn2ru* 2>/dev/null
rm -rf "$DATA_DIR" 2>/dev/null
exit 0
