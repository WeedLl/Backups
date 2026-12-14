#!/bin/sh
# wireplumber-resume.sh — после выхода из сна перезапустить WirePlumber.
#
# Зачем: на этой машине (Intel AX211, USB 8087:0033) после S3 xhci сбрасывает
# Bluetooth-контроллер, hci0 заново грузит прошивку, а WirePlumber успевает
# опросить BlueZ раньше, чем тот поднялся. Получает GetManagedObjects -> NoReply
# и до конца сессии не регистрирует A2DP-эндпоинты. Наушники сопряжены, но
# подключиться не могут (a2dp-sink profile connect failed: Protocol not available).
#
# Что делает скрипт:
#   1. слушает системную шину D-Bus, сигнал logind PrepareForSleep;
#   2. PrepareForSleep(true)  — уход в сон, игнорирует;
#   3. PrepareForSleep(false) — пробуждение: ждёт 3 с, чтобы BlueZ поднялся,
#      и перезапускает WirePlumber в пользовательской сессии.
#
# Root не нужен: всё работает в user-сессии (systemctl --user).
# Логи: journalctl --user -u wireplumber-resume.service
#
# Установка: см. install.sh рядом или README (my_files/FIX/.../readme).

set -u

stdbuf -oL dbus-monitor --system \
    "type='signal',interface='org.freedesktop.login1.Manager',member='PrepareForSleep'" |
while IFS= read -r line; do
    case "$line" in
        *member=PrepareForSleep*)
            pending=1
            ;;
        *"boolean false"*)
            if [ "${pending:-0}" = 1 ]; then
                pending=0
                logger -t wireplumber-resume "resume detected; restarting wireplumber"
                sleep 3
                if systemctl --user restart wireplumber; then
                    logger -t wireplumber-resume "wireplumber restarted"
                else
                    logger -t wireplumber-resume "wireplumber restart failed"
                fi
            fi
            ;;
    esac
done
