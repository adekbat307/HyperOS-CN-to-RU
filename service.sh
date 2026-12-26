#!/system/bin/sh
# Post-boot stage: enable RRO overlays and reconcile ru-RU locale.
MODDIR="${0%/*}"
DATA_DIR="/data/adb/hyperos_cn_to_ru"
LOG_FILE="${DATA_DIR}/module.log"

log() {
    mkdir -p "$DATA_DIR" 2>/dev/null
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" >> "$LOG_FILE" 2>/dev/null
}

[ -f "${MODDIR}/disable" ] && exit 0

(
    exec </dev/null >/dev/null 2>&1
    WAITED=0
    until [ "$(getprop sys.boot_completed 2>/dev/null)" = "1" ]; do
        sleep 3
        WAITED=$((WAITED + 3))
        [ "$WAITED" -lt 120 ] || exit 0
    done
    sleep 2

    mkdir -p "$DATA_DIR" 2>/dev/null
    : > "$LOG_FILE" 2>/dev/null
    log "HyperOS CN to RU service started (SDK $(getprop ro.build.version.sdk 2>/dev/null))"

    # Apply Russian system locale unless user explicitly chose another language in WebUI
    if [ ! -f "${DATA_DIR}/manual_locale" ]; then
        CUR_SYS=$(settings get system system_locales 2>/dev/null | tr -d '\r')
        case "$CUR_SYS" in
            ru-RU*|ru_RU*|ru,*) ;;
            *)
                if [ ! -f "${DATA_DIR}/orig_locale" ] && [ -n "$CUR_SYS" ] && [ "$CUR_SYS" != "null" ]; then
                    printf '%s\n' "$CUR_SYS" > "${DATA_DIR}/orig_locale" 2>/dev/null
                fi
                settings put system system_locales "ru-RU,en-US" 2>/dev/null
                log "Set system_locales=ru-RU,en-US (was: ${CUR_SYS:-empty})"
                ;;
        esac
    fi

    # Ensure any non-auto-enabled ru.hyperos.cn2ru.* overlays are enabled
    cmd overlay list 2>/dev/null | grep 'ru\.hyperos\.cn2ru\.' | while IFS= read -r LINE; do
        PKG=$(printf '%s\n' "$LINE" | awk '{print $NF}')
        [ -n "$PKG" ] || continue
        case "$LINE" in
            *'[ ]'*)
                cmd overlay enable --user 0 "$PKG" >/dev/null 2>&1
                ;;
        esac
    done

    ACTIVE_CNT=$(cmd overlay list 2>/dev/null | grep -c '\[x\].*ru\.hyperos\.cn2ru\.')
    TOTAL_CNT=$(cmd overlay list 2>/dev/null | grep -c 'ru\.hyperos\.cn2ru\.')
    log "Overlays active: ${ACTIVE_CNT}/${TOTAL_CNT}"
) &

exit 0
