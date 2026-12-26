#!/system/bin/sh
# Control script for HyperOS CN to RU WebUI & CLI.

if [ "$1" = "--b64" ]; then
    shift
    command -v base64 >/dev/null 2>&1 || { echo "ERROR: base64 not found" >&2; exit 127; }
    {
        RC=$(
            {
                {
                    { /system/bin/sh "$0" "$@" 3>&- 4>&- 5>&-; echo "$?" >&3; } |
                        { B=$(base64) && echo "b64:$B" >&4; }
                } 2>&1 | { B=$(base64) && [ -n "$B" ] && echo "b64:$B" >&5; }
            } 3>&1
        )
    } 4>&1 5>&2
    exit "${RC:-1}"
fi

MODDIR="${0%/*}/.."
DATA_DIR="/data/adb/hyperos_cn_to_ru"
mkdir -p "$DATA_DIR" 2>/dev/null

json_esc() {
    printf '%s' "$1" | sed 's/\\/\\\\/g; s/"/\\"/g' | tr '\n\r\t' '   '
}

find_rp() {
    local P
    P=$(command -v resetprop 2>/dev/null)
    [ -x "$P" ] && { printf '%s' "$P"; return 0; }
    for P in /data/adb/ksu/bin/resetprop /data/adb/ap/bin/resetprop /data/adb/magisk/resetprop; do
        [ -x "$P" ] && { printf '%s' "$P"; return 0; }
    done
    return 1
}

cmd_status() {
    local VER DEV AND SYSL PROPL AUTO=true ACTIVE=0 TOTAL=0 FIRST=1 CUR_TGT="" LINE PKG ST OUT=""
    VER=$(grep -m1 '^version=' "${MODDIR}/module.prop" 2>/dev/null | cut -d= -f2)
    DEV=$(getprop ro.product.device 2>/dev/null)
    AND=$(getprop ro.build.version.release 2>/dev/null)
    SYSL=$(settings get system system_locales 2>/dev/null | tr -d '\r')
    [ "$SYSL" = "null" ] && SYSL=""
    PROPL=$(getprop persist.sys.locale 2>/dev/null)
    [ -f "${DATA_DIR}/manual_locale" ] && AUTO=false

    while IFS= read -r LINE; do
        case "$LINE" in
            '['*'] '*|'--- '*)
                case "$LINE" in
                    *ru.hyperos.cn2ru.*)
                        PKG=$(printf '%s' "$LINE" | awk '{print $NF}')
                        ST="disabled"
                        case "$LINE" in
                            '[x]'*) ST="enabled"; ACTIVE=$((ACTIVE + 1)) ;;
                            '---'*) ST="missing" ;;
                        esac
                        TOTAL=$((TOTAL + 1))
                        [ "$FIRST" -eq 1 ] || OUT="${OUT},"
                        FIRST=0
                        OUT="${OUT}{\"pkg\":\"$(json_esc "$PKG")\",\"target\":\"$(json_esc "$CUR_TGT")\",\"state\":\"${ST}\"}"
                        ;;
                esac
                ;;
            '') ;;
            *)
                CUR_TGT=$(printf '%s' "$LINE" | tr -d '\r')
                ;;
        esac
    done <<EOF
$(cmd overlay list 2>/dev/null)
EOF

    printf '{"ok":true,"version":"%s","device":"%s","android":"%s","sys_locale":"%s","prop_locale":"%s","auto_locale":%s,"active":%s,"total":%s,"overlays":[%s]}\n' \
        "$(json_esc "${VER:-v1.0}")" "$(json_esc "$DEV")" "$(json_esc "$AND")" \
        "$(json_esc "$SYSL")" "$(json_esc "$PROPL")" "$AUTO" "$ACTIVE" "$TOTAL" "$OUT"
}

cmd_set_locale() {
    local LOC="$1" RP
    case "$LOC" in
        ru-RU)
            rm -f "${DATA_DIR}/manual_locale" 2>/dev/null
            settings put system system_locales "ru-RU,en-US" 2>/dev/null
            RP=$(find_rp) && "$RP" -p persist.sys.locale ru-RU 2>/dev/null
            printf '{"ok":true,"reboot_required":true,"message":"Русский язык (ru-RU) применён. Перезагрузите устройство для полного эффекта."}\n'
            ;;
        en-US|zh-CN)
            : > "${DATA_DIR}/manual_locale" 2>/dev/null
            settings put system system_locales "$LOC" 2>/dev/null
            RP=$(find_rp) && "$RP" -p persist.sys.locale "$LOC" 2>/dev/null
            printf '{"ok":true,"reboot_required":true,"message":"Установлена локаль %s. Перезагрузите устройство."}\n' "$LOC"
            ;;
        *)
            printf '{"ok":false,"message":"Поддерживаются: ru-RU, en-US, zh-CN"}\n'
            return 1
            ;;
    esac
}

cmd_enable_all() {
    local CNT=0 LINE PKG
    while IFS= read -r LINE; do
        PKG=$(printf '%s' "$LINE" | awk '{print $NF}')
        [ -n "$PKG" ] || continue
        case "$LINE" in
            '[ ]'*)
                cmd overlay enable --user 0 "$PKG" >/dev/null 2>&1 && CNT=$((CNT + 1))
                ;;
        esac
    done <<EOF
$(cmd overlay list 2>/dev/null | grep 'ru\.hyperos\.cn2ru\.')
EOF
    printf '{"ok":true,"enabled":%s,"message":"Активировано дополнительных оверлеев: %s"}\n' "$CNT" "$CNT"
}

cmd_toggle_overlay() {
    local PKG="$1" ON="$2"
    case "$PKG" in
        ru.hyperos.cn2ru.*) ;;
        *) printf '{"ok":false,"message":"Недопустимый оверлей"}\n'; return 1 ;;
    esac
    if [ "$ON" = "1" ]; then
        cmd overlay enable --user 0 "$PKG" >/dev/null 2>&1 \
            && printf '{"ok":true,"message":"Включён: %s"}\n' "$(json_esc "$PKG")" \
            || printf '{"ok":false,"message":"Не удалось включить (возможно, статический)"}\n'
    else
        cmd overlay disable --user 0 "$PKG" >/dev/null 2>&1 \
            && printf '{"ok":true,"message":"Выключен: %s"}\n' "$(json_esc "$PKG")" \
            || printf '{"ok":false,"message":"Статические RRO нельзя выключить на лету"}\n'
    fi
}

cmd_reboot() {
    svc power reboot 2>/dev/null || /system/bin/reboot
}

cmd_action() {
    echo "HyperOS CN to RU (Universal RRO)"
    cmd_enable_all >/dev/null
    local ACT TOT
    ACT=$(cmd overlay list 2>/dev/null | grep -c '\[x\].*ru\.hyperos\.cn2ru\.')
    TOT=$(cmd overlay list 2>/dev/null | grep -c 'ru\.hyperos\.cn2ru\.')
    echo "- Locale: $(settings get system system_locales 2>/dev/null)"
    echo "- Active overlays: ${ACT}/${TOT}"
}

case "${1:-status}" in
    status)          cmd_status ;;
    set-locale)      cmd_set_locale "$2" ;;
    enable-all)      cmd_enable_all ;;
    toggle-overlay)  cmd_toggle_overlay "$2" "$3" ;;
    reboot)          cmd_reboot ;;
    action)          cmd_action ;;
    *)               printf '{"ok":false,"message":"Unknown command"}\n'; exit 1 ;;
esac
