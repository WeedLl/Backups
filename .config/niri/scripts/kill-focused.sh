#!/bin/sh
# kill-focused.sh — полностью закрыть приложение, которому принадлежит
# сфокусированное окно: убиваются ВСЕ окна этого приложения.
#
# Зачем: niri action close-window (Mod+W) только ПРОСИТ приложение закрыть
# текущее окно. Приложение может остаться в памяти: трей, другие окна, диалог
# сохранения. Этот скрипт завершает приложение целиком — все его окна.
#
# Как работает:
#   1. берёт app_id сфокусированного окна через IPC niri;
#   2. собирает PID всех окон с тем же app_id (уникальные);
#   3. шлёт всем SIGTERM — приложение может успеть сохранить состояние;
#   4. ждёт до 2 секунд (10 × 0.2 с), пока все процессы завершатся;
#   5. оставшиеся добивает SIGKILL.
#
# Примеры:
#   Telegram — один процесс на все окна, закроется целиком;
#   kitty — каждое окно отдельный процесс, поэтому закроются ВСЕ терминалы
#   (со своими шеллами и запущенными командами);
#   браузер — закроются все окна этого браузера.
#
# Ограничения:
#   - убивает всё приложение, а не только текущее окно (для окна — Mod+W);
#   - SIGKILL не даёт сохранить данные;
#   - если фокус на пустом рабочем столе, скрипт молча выходит;
#   - окна с другим app_id не трогаются.
#
# Зависимости: niri, jq, /bin/sh.
# Ставить в ~/.config/niri/scripts/ и вызывать из keybinds.kdl через spawn-sh.

set -u

focused=$(niri msg --json focused-window 2>/dev/null)
app_id=$(printf '%s' "$focused" | jq -r '.app_id // empty')
[ -n "$app_id" ] || exit 0

pids=$(niri msg --json windows 2>/dev/null \
    | jq -r --arg a "$app_id" '.[] | select(.app_id == $a) | .pid' \
    | sort -u)
[ -n "$pids" ] || exit 0

for pid in $pids; do
    kill -TERM "$pid" 2>/dev/null || true
done

n=0
while [ "$n" -lt 10 ]; do
    alive=0
    for pid in $pids; do
        if kill -0 "$pid" 2>/dev/null; then
            alive=1
        fi
    done
    [ "$alive" -eq 0 ] && break
    sleep 0.2
    n=$((n + 1))
done

for pid in $pids; do
    kill -KILL "$pid" 2>/dev/null || true
done
exit 0
