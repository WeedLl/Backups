#!/bin/sh
# kill-focused.sh — закрыть приложение целиком, которому принадлежит окно в фокусе.
#
# Поддерживаются оба типа окон:
#
#   Wayland-окно — niri отдаёт настоящий PID. Убиваются все окна с тем же
#   app_id (kitty, Telegram, Obsidian и т.п.).
#
#   X11-окно (Xwayland) — niri отдаёт НЕ PID приложения, а PID прослойки
#   xwayland-satellite. Если убить его, закроются ВСЕ X11-приложения сразу
#   (Steam, Happ, игры) — именно так и случилось однажды. Поэтому PID прослойки
#   защищён, а настоящий процесс ищется через X11:
#       xprop -root _NET_ACTIVE_WINDOW   -> id окна
#       xprop -id <id> _NET_WM_PID      -> реальный PID
#   Затем скрипт поднимается по родителям к корню приложения (например,
#   steamwebhelper -> steam) и убивает всё дерево процессов.
#
# Безопасность и подсказки:
#   - Xwayland, niri, systemd и PID 1 не убиваются никогда;
#   - если процесс определить нельзя или корень не совпал с WM_CLASS —
#     выполняется close-window и уведомление «Mod+Q: закрыто только окно (Mod+W)»;
#   - если фокус сменился во время разбора — ничего не закрывается, только
#     уведомление;
#   - перед kill сверяется время старта процесса (/proc/<pid>/stat), чтобы не
#     убить чужой процесс при переиспользовании PID;
#   - общие Wayland app_id (electron, java, wine) не группируются: убивается
#     только дерево текущего окна, остальные окна не трогаются — с уведомлением;
#   - для Steam есть alias-таблица имён процессов (steam, steamwebhelper) и
#     стоп-лист обёрток runtime (pv-adverb, srt-bwrap, ...), чтобы подъём к корню
#     не зависел от WM_CLASS и заголовка;
#   - generic-классы Wine/Proton (wine, wine64, steam_app_*) не требуют
#     совпадения comm с классом: корнем считается процесс окна, но только если
#     есть признаки proton/wine/steamapps и это не процесс Steam;
#   - остальные X11-окна того же WM_CLASS ищутся через scripts/x11-ids.py
#     (python3 + libX11, без xdotool) и их деревья тоже убиваются;
#     если под тем же классом нашлись отдельные процессы — приходит
#     уведомление, что будут закрыты все окна этого класса;
#   - после kill проверяется, не остались ли живые процессы или окна: если да,
#     приходит «закрыто не всё» с подсказкой проверить вручную.
#
# Лог: ~/.cache/niri/kill-focused.log (отключить: KILL_NO_LOG=1).
# Отладка: KILL_DRY_RUN=1 — печатает, что и кого убил бы, и выходит.
#
# Зависимости: niri, jq, xprop (x11-utils), notify-send (libnotify),
# pgrep/pkill (procps), /bin/sh.

set -u

DRY=${KILL_DRY_RUN:-0}
SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" 2>/dev/null && pwd)
LOG=${KILL_LOG:-$HOME/.cache/niri/kill-focused.log}
GENERIC_APP_IDS="electron java wine wine64 wine-preloader unknown"

mkdir -p "$(dirname "$LOG")" 2>/dev/null || true

log() {
    [ "${KILL_NO_LOG:-0}" = 1 ] && return 0
    printf '%s %s\n' "$(date '+%F %T')" "$*" >> "$LOG" 2>/dev/null || true
}

exe()  { readlink -f "/proc/$1/exe" 2>/dev/null; }
comm() { cat "/proc/$1/comm" 2>/dev/null; }
ppid() { awk '/^PPid:/{print $2; exit}' "/proc/$1/status" 2>/dev/null; }
lower(){ printf '%s' "$1" | tr 'A-Z' 'a-z'; }

# Время старта процесса — защита от переиспользования PID.
starttime() {
    sed 's/^.*) //' "/proc/$1/stat" 2>/dev/null | awk '{print $20}'
}

is_generic_app() {
    for g in $GENERIC_APP_IDS; do
        [ "$(lower "$1")" = "$g" ] && return 0
    done
    return 1
}

protected() {
    p=$1
    [ "$p" -le 1 ] && return 0
    case "$(exe "$p")" in
        */xwayland-satellite|*/Xwayland|*/niri|*/systemd) return 0 ;;
    esac
    return 1
}

is_x11_pid() {
    case "$(exe "$1")" in
        */xwayland-satellite|*/Xwayland) return 0 ;;
    esac
    return 1
}

# Обёртки Steam runtime: на них подъём к корню останавливается.
stop_comm() {
    case "$(lower "$1")" in
        pv-adverb|srt-bwrap|srt-client-container|x86_64-linux-gn|pressure-vessel) return 0 ;;
    esac
    return 1
}

# Известные имена процессов приложения (alias-таблица).
alias_comm() {
    app=$(lower "$1")
    c=$(lower "$2")
    case "$app" in
        steam)
            case "$c" in
                steam|steamwebhelper|steamerrorreporter) return 0 ;;
            esac
            ;;
    esac
    return 1
}

# Классы, которые не несут информации о приложении (Wine/Proton).
generic_x11_class() {
    case "$(lower "$1")" in
        wine|wine64|wine-preloader|wine-preloader64|wine64-preloader) return 0 ;;
        steam_app_*) return 0 ;;
    esac
    return 1
}

# Признаки игры Proton/Wine: путь exe или cmdline.
game_evidence() {
    p=$1
    e=$(exe "$p")
    c=$(tr '\0' ' ' < "/proc/$p/cmdline" 2>/dev/null)
    case "$(lower "$e $c")" in
        *proton*|*wine*|*/steamapps/*) return 0 ;;
    esac
    return 1
}

# PID всех X11-окон с указанным WM_CLASS (без xdotool/xwininfo).
x11_pids_by_class() {
    cls=$1
    [ -n "$cls" ] || return 0
    [ -r "$SCRIPT_DIR/x11-ids.py" ] || return 0
    command -v python3 >/dev/null 2>&1 || return 0
    python3 "$SCRIPT_DIR/x11-ids.py" 2>/dev/null | while read -r id; do
        c=$(xprop -id "$id" WM_CLASS 2>/dev/null | sed -n 's/.*= [^,]*, "\([^"]*\)"/\1/p')
        [ -n "$c" ] || continue
        [ "$(lower "$c")" = "$(lower "$cls")" ] || continue
        p=$(xprop -id "$id" _NET_WM_PID 2>/dev/null | grep -o '[0-9]\+' | head -1)
        [ -n "$p" ] && echo "$p"
    done | sort -u
}

notify_warn() {
    log "notify: $1 — $2"
    [ "$DRY" = 1 ] && { echo "warn: $1 — $2"; return 0; }
    notify-send -a niri -i dialog-warning "$1" "$2" 2>/dev/null || true
}

# Безопасный откат: вежливо закрыть текущее окно и сказать об этом.
fallback_close() {
    reason=$1
    log "fallback close-window: $reason"
    if [ "$DRY" = 1 ]; then
        echo "fallback: close-window ($reason)"
        return 0
    fi
    niri msg action close-window >/dev/null 2>&1
    notify-send -a niri -i dialog-warning \
        "Mod+Q: закрыто только окно (Mod+W)" \
        "$reason. Штатное закрытие окна — Mod+W." 2>/dev/null || true
}

# PID и все его потомки.
tree() {
    echo "$1"
    for c in $(pgrep -P "$1" 2>/dev/null); do
        tree "$c"
    done
}

# Пересобрать дерево: добавить в $tmp детей, появившихся после первого снимка.
rescan() {
    for r in $roots; do
        [ -d "/proc/$r" ] || continue
        for p in $(tree "$r"); do
            [ -d "/proc/$p" ] || continue
            grep -q "^$p " "$tmp" && continue
            [ "$(wc -l < "$tmp")" -ge 200 ] && return 0
            st=$(starttime "$p")
            [ -n "$st" ] && printf '%s %s\n' "$p" "$st" >> "$tmp"
        done
    done
}

# Реальный корень X11-приложения. Результат — в ROOT, подробности — в
# X11_RPID/X11_CLASS (функция работает в текущем shell, не в подстановке).
x11_resolve() {
    ROOT=""
    X11_RPID=""
    X11_CLASS=""

    wid=$(xprop -root _NET_ACTIVE_WINDOW 2>/dev/null | grep -o '0x[0-9a-fA-F]\+' | head -1)
    [ -n "$wid" ] || return 1

    rpid=$(xprop -id "$wid" _NET_WM_PID 2>/dev/null | grep -o '[0-9]\+' | head -1)
    [ -n "$rpid" ] || return 1

    class=$(xprop -id "$wid" WM_CLASS 2>/dev/null | sed -n 's/.*= [^,]*, "\([^"]*\)"/\1/p')
    title=$(xprop -id "$wid" _NET_WM_NAME 2>/dev/null | sed 's/^.*= "//; s/"$//')
    cl=$(lower "$class")
    tl=$(lower "$title")

    root=$rpid
    depth=0
    while [ "$depth" -lt 10 ]; do
        pp=$(ppid "$root")
        [ -n "$pp" ] && [ "$pp" -gt 1 ] || break
        protected "$pp" && break
        pc=$(lower "$(comm "$pp")")
        stop_comm "$pc" && break
        if alias_comm "$app_id" "$pc"; then
            root=$pp
            depth=$((depth + 1))
            continue
        fi
        if [ -n "$cl" ] && [ "$pc" = "$cl" ]; then
            case "$tl" in
                *"$pc"*) root=$pp; depth=$((depth + 1)); continue ;;
            esac
        fi
        break
    done

    ROOT=$root
    X11_RPID=$rpid
    X11_CLASS=$class
    return 0
}

focused=$(niri msg --json focused-window 2>/dev/null) || exit 0
pid=$(printf '%s' "$focused" | jq -r '.pid // empty')
app_id=$(printf '%s' "$focused" | jq -r '.app_id // empty')
[ -n "$pid" ] || exit 0

kind="wayland"
generic=0

if is_x11_pid "$pid"; then
    kind="x11"
    if ! x11_resolve || [ -z "$ROOT" ] || protected "$ROOT"; then
        fallback_close "X11 ($app_id): не удалось определить процесс приложения"
        exit 0
    fi
    root=$ROOT
    if generic_x11_class "$X11_CLASS"; then
        # Wine/Proton: класс бесполезен, корень — процесс окна.
        root=$X11_RPID
        case "$(lower "$(comm "$root")")" in
            steam|steamwebhelper)
                fallback_close "X11 ($app_id): generic WM_CLASS $X11_CLASS, но процесс похож на Steam"
                exit 0
                ;;
        esac
        if ! game_evidence "$root"; then
            fallback_close "X11 ($app_id): generic WM_CLASS $X11_CLASS, не удалось подтвердить игру"
            exit 0
        fi
    elif [ -n "$X11_CLASS" ] && [ "$(lower "$(comm "$root")")" != "$(lower "$X11_CLASS")" ]; then
        fallback_close "X11 ($app_id): корень не совпал с WM_CLASS $X11_CLASS"
        exit 0
    fi
    # Пока разбирались с X11, фокус мог уехать.
    focused2=$(niri msg --json focused-window 2>/dev/null) || focused2=""
    pid2=$(printf '%s' "$focused2" | jq -r '.pid // empty' 2>/dev/null)
    app2=$(printf '%s' "$focused2" | jq -r '.app_id // empty' 2>/dev/null)
    if [ -n "$focused2" ] && { [ "$pid2" != "$pid" ] || [ "$app2" != "$app_id" ]; }; then
        notify_warn "Mod+Q: фокус сменился" "Ничего не закрыто: окно в фокусе уже другое."
        exit 0
    fi
    targets=$(tree "$root")
    # Другие окна того же класса могли принадлежать отдельным процессам.
    extra=$(x11_pids_by_class "$X11_CLASS")
    extra_new=""
    for p in $extra; do
        protected "$p" && continue
        printf '%s\n' $targets | grep -qx "$p" && continue
        extra_new="$extra_new $p"
        targets="$targets $(tree "$p")"
    done
    extra_n=$(printf '%s\n' $extra_new | sed '/^$/d' | sort -u | wc -l)
    if [ "${extra_n:-0}" -gt 0 ]; then
        notify_warn "Mod+Q: другие окна класса $X11_CLASS" "Найдено отдельных процессов: $extra_n. Они тоже будут закрыты — проверь, что это одно приложение."
    fi
    targets=$(printf '%s\n' $targets | sort -nu | tr '\n' ' ')
else
    if is_generic_app "$app_id"; then
        generic=1
        targets=$(tree "$pid")
    else
        targets=$(niri msg --json windows 2>/dev/null \
            | jq -r --arg a "$app_id" '.[] | select(.app_id == $a) | .pid' \
            | sort -u)
        [ -n "$targets" ] || targets=$pid
    fi
fi

clean=""
for p in $targets; do
    protected "$p" || clean="${clean:+$clean }$p"
done
targets=$clean

if [ -z "$targets" ]; then
    fallback_close "не осталось процессов для завершения"
    exit 0
fi

roots=$targets
log "run kind=$kind generic=$generic app_id=$app_id focused_pid=$pid targets=$(printf '%s' "$targets" | tr ' ' ',')"

tmp=$(mktemp 2>/dev/null) || tmp="/tmp/kill-focused.$$"
trap 'rm -f "$tmp"' EXIT
: > "$tmp"
for p in $targets; do
    st=$(starttime "$p")
    [ -n "$st" ] && printf '%s %s\n' "$p" "$st" >> "$tmp"
done

if [ ! -s "$tmp" ]; then
    notify_warn "Mod+Q: процессы уже завершились" "Закрывать нечего — окно, вероятно, уже было закрыто."
    exit 0
fi

if [ "$DRY" = 1 ]; then
    echo "app_id=$app_id  focused_pid=$pid  kind=$kind  generic=$generic"
    while read -r p st; do
        echo "  $p $(comm "$p")"
    done < "$tmp"
    exit 0
fi

reused=""
while read -r p st; do
    if [ "$(starttime "$p")" != "$st" ]; then
        reused="$reused $p"
        continue
    fi
    kill -TERM "$p" 2>/dev/null || true
done < "$tmp"

if [ -n "$reused" ]; then
    notify_warn "Mod+Q: PID уже переиспользован" "Пропущены:$reused — процесс успел завершиться, PID занят другим."
fi

n=0
while [ "$n" -lt 10 ]; do
    # Новые дети могли появиться, пока старые умирали: пересобираем дерево.
    rescan
    while read -r p st; do
        [ "$(starttime "$p")" = "$st" ] || continue
        kill -TERM "$p" 2>/dev/null || true
    done < "$tmp"
    sleep 0.2
    alive=0
    while read -r p st; do
        [ "$(starttime "$p")" = "$st" ] || continue
        if kill -0 "$p" 2>/dev/null; then
            alive=1
        fi
    done < "$tmp"
    [ "$alive" -eq 0 ] && break
    n=$((n + 1))
done

while read -r p st; do
    [ "$(starttime "$p")" = "$st" ] || continue
    kill -KILL "$p" 2>/dev/null || true
done < "$tmp"

remaining=""
while read -r p st; do
    [ "$(starttime "$p")" = "$st" ] || continue
    [ -d "/proc/$p" ] || continue
    state=$(awk '/^State:/{print $2; exit}' "/proc/$p/status" 2>/dev/null)
    [ "$state" = "Z" ] && continue
    remaining="$remaining $p"
done < "$tmp"

if [ -n "$remaining" ]; then
    notify_warn "Mod+Q: закрыто не всё" "Процессы:$remaining ещё живы (нет прав или игнорируют SIGTERM). Проверь вручную: $app_id."
fi

if [ "$kind" = "wayland" ]; then
    left=$(niri msg --json windows 2>/dev/null | jq -r --arg a "$app_id" '[.[] | select(.app_id == $a)] | length')
    if [ "${left:-0}" -gt 0 ]; then
        notify_warn "Mod+Q: возможно, закрыто не всё" "Осталось окон с app_id=$app_id: $left. Проверь вручную."
    fi
elif [ "$kind" = "x11" ]; then
    wid2=$(xprop -root _NET_ACTIVE_WINDOW 2>/dev/null | grep -o '0x[0-9a-fA-F]\+' | head -1)
    if [ -n "$wid2" ] && [ "$wid2" != "0x0" ]; then
        cls2=$(xprop -id "$wid2" WM_CLASS 2>/dev/null | sed -n 's/.*= [^,]*, "\([^"]*\)"/\1/p')
        if [ -n "$X11_CLASS" ] && [ "$(lower "$cls2")" = "$(lower "$X11_CLASS")" ]; then
            notify_warn "Mod+Q: возможно, закрыто не всё" "X11-окно с классом $X11_CLASS ещё существует. Проверь вручную."
        fi
    fi
fi

if [ "$generic" = 1 ]; then
    notify_warn "Mod+Q: общий app_id ($app_id)" "Закрыт только процесс текущего окна; другие окна с этим app_id не тронуты — проверь вручную."
fi

log "done remaining=${remaining:-none}"
exit 0
