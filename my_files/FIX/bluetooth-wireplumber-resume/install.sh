#!/bin/sh
# install.sh — установка/проверка/удаление пользовательского сервиса,
# который перезапускает WirePlumber после выхода из сна.
#
# Root не нужен. Скрипт сначала проверяет окружение и пути; если что-то не так —
# печатает список проблем и завершается с кодом 1, ничего не меняя.
#
# Использование:
#   ./install.sh              установить и включить
#   ./install.sh --check      только проверить окружение и состояние
#   ./install.sh --dry-run    показать, что будет сделано
#   ./install.sh --force      перезаписать существующие файлы (с бэкапом)
#   ./install.sh --uninstall  выключить и удалить сервис
#   ./install.sh -h|--help    эта справка

set -u

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" 2>/dev/null && pwd)
BIN="$HOME/.local/bin/wireplumber-resume.sh"
UNIT="$HOME/.config/systemd/user/wireplumber-resume.service"
UNIT_NAME="wireplumber-resume.service"

MODE="install"
FORCE=0
errors=""
warnings=""

add_err()  { errors="${errors}${errors:+
}- $1"; }
add_warn() { warnings="${warnings}${warnings:+
}- $1"; }
die()      { printf 'ОШИБКА: %s\n' "$*" >&2; exit 1; }

usage() {
    sed -n '2,18p' "$0" | sed 's/^# \{0,1\}//'
    exit 0
}

while [ $# -gt 0 ]; do
    case "$1" in
        --check)     MODE="check" ;;
        --dry-run)   MODE="dry-run" ;;
        --force)     FORCE=1 ;;
        --uninstall) MODE="uninstall" ;;
        -h|--help)   usage ;;
        *)           die "неизвестный аргумент: $1 (см. --help)" ;;
    esac
    shift
done

# ─── Проверки ───────────────────────────────────────────────────────────────

[ -n "${HOME:-}" ] || die "HOME не задан"

if command -v id >/dev/null 2>&1 && [ "$(id -u)" -eq 0 ]; then
    add_err "запускать от обычного пользователя, не от root (иначе сервис уйдёт в root-сессию)"
fi

check_cmd() {
    command -v "$1" >/dev/null 2>&1 || add_err "не найдена команда: $1"
}

check_target_dir() {
    dir=$1
    if [ -d "$dir" ]; then
        [ -w "$dir" ] || add_err "нет прав на запись: $dir"
        return
    fi
    parent=$dir
    while [ ! -d "$parent" ]; do
        parent=$(dirname "$parent")
    done
    [ -w "$parent" ] || add_err "нет прав создать $dir (родитель $parent недоступен для записи)"
}

check_common() {
    check_cmd systemctl
    check_cmd id
    check_cmd dirname
}

check_source() {
    [ -f "$SCRIPT_DIR/wireplumber-resume.sh" ] || add_err "нет файла: $SCRIPT_DIR/wireplumber-resume.sh"
    [ -f "$SCRIPT_DIR/wireplumber-resume.service" ] || add_err "нет файла: $SCRIPT_DIR/wireplumber-resume.service"
}

check_install_env() {
    check_common
    check_source
    check_cmd dbus-monitor
    check_cmd stdbuf
    check_cmd logger
    check_cmd busctl
    check_cmd wireplumber

    if command -v systemctl >/dev/null 2>&1; then
        systemctl --user show-environment >/dev/null 2>&1 \
            || add_err "systemctl --user недоступен: нет пользовательского systemd-менеджера или D-Bus сессии"
        systemctl --user cat wireplumber.service >/dev/null 2>&1 \
            || add_err "не найден пользовательский юнит wireplumber.service (WirePlumber не установлен?)"
    fi

    if command -v busctl >/dev/null 2>&1; then
        busctl --system status org.freedesktop.login1 >/dev/null 2>&1 \
            || add_err "logind недоступен на системной шине D-Bus (сигнала PrepareForSleep не будет)"
    fi

    check_target_dir "$HOME/.local/bin"
    check_target_dir "$HOME/.config/systemd/user"

    # Перезапись — только с --force.
    if [ "$MODE" = "install" ] || [ "$MODE" = "dry-run" ]; then
        if [ "$FORCE" -eq 0 ]; then
            [ -e "$BIN" ]  && add_err "уже существует: $BIN (используй --force для перезаписи)"
            [ -e "$UNIT" ] && add_err "уже существует: $UNIT (используй --force для перезаписи)"
        fi
    fi

    # Необязательные предупреждения.
    if command -v pactl >/dev/null 2>&1; then
        if ! pactl info 2>/dev/null | grep -qi 'PipeWire'; then
            add_warn "pactl не видит PipeWire — возможно, это PulseAudio; команда restart wireplumber может быть неверной"
        fi
    fi
}

check_uninstall_env() {
    check_common
}

case "$MODE" in
    install|dry-run|check) check_install_env ;;
    uninstall)             check_uninstall_env ;;
esac

if [ -n "$errors" ]; then
    printf 'Проверка не пройдена:\n%b\n' "$errors" >&2
    if [ -n "$warnings" ]; then
        printf '\nПредупреждения:\n%b\n' "$warnings" >&2
    fi
    printf '\nНичего не изменено.\n' >&2
    exit 1
fi

if [ -n "$warnings" ]; then
    printf 'Предупреждения:\n%b\n\n' "$warnings"
fi

# ─── Действия ───────────────────────────────────────────────────────────────

show_state() {
    printf 'Файлы:\n'
    [ -e "$BIN" ]  && printf '  есть: %s\n' "$BIN"  || printf '  нет:  %s\n' "$BIN"
    [ -e "$UNIT" ] && printf '  есть: %s\n' "$UNIT" || printf '  нет:  %s\n' "$UNIT"
    printf 'Сервис:\n'
    enabled=$(systemctl --user is-enabled "$UNIT_NAME" 2>/dev/null) || enabled="нет"
    active=$(systemctl --user is-active  "$UNIT_NAME" 2>/dev/null) || active="нет"
    printf '  enabled: %s\n' "${enabled:-нет}"
    printf '  active:  %s\n' "${active:-нет}"
}

if [ "$MODE" = "check" ]; then
    printf 'Окружение в порядке.\n\n'
    show_state
    exit 0
fi

if [ "$MODE" = "dry-run" ]; then
    printf 'План (ничего не изменяется):\n'
    printf '  mkdir -p %s %s\n' "$(dirname "$BIN")" "$(dirname "$UNIT")"
    [ "$FORCE" -eq 1 ] && printf '  бэкап существующих файлов (если есть)\n'
    printf '  cp %s -> %s\n' "$SCRIPT_DIR/wireplumber-resume.sh" "$BIN"
    printf '  cp %s -> %s\n' "$SCRIPT_DIR/wireplumber-resume.service" "$UNIT"
    printf '  systemctl --user daemon-reload\n'
    printf '  systemctl --user enable --now %s\n' "$UNIT_NAME"
    printf '  systemctl --user restart %s\n' "$UNIT_NAME"
    exit 0
fi

if [ "$MODE" = "uninstall" ]; then
    systemctl --user disable --now "$UNIT_NAME" >/dev/null 2>&1 || true
    rm -f "$BIN" "$UNIT"
    systemctl --user daemon-reload >/dev/null 2>&1 || true
    printf 'Сервис выключен и удалён.\n'
    exit 0
fi

# install
mkdir -p "$(dirname "$BIN")" "$(dirname "$UNIT")" || die "не удалось создать каталоги"

if [ "$FORCE" -eq 1 ]; then
    ts=$(date +%Y%m%d-%H%M%S)
    if [ -e "$BIN" ]; then
        cp -a "$BIN" "$BIN.bak.$ts" || die "не удалось сделать бэкап $BIN"
        printf 'Бэкап: %s.bak.%s\n' "$BIN" "$ts"
    fi
    if [ -e "$UNIT" ]; then
        cp -a "$UNIT" "$UNIT.bak.$ts" || die "не удалось сделать бэкап $UNIT"
        printf 'Бэкап: %s.bak.%s\n' "$UNIT" "$ts"
    fi
fi

cp "$SCRIPT_DIR/wireplumber-resume.sh" "$BIN" || die "не удалось скопировать скрипт"
cp "$SCRIPT_DIR/wireplumber-resume.service" "$UNIT" || die "не удалось скопировать юнит"
chmod 755 "$BIN" || die "не удалось выставить права на скрипт"

systemctl --user daemon-reload || die "systemctl --user daemon-reload завершился с ошибкой"
systemctl --user enable "$UNIT_NAME" >/dev/null || die "не удалось включить сервис"
if ! systemctl --user restart "$UNIT_NAME"; then
    printf 'Не удалось запустить сервис. Статус и журнал:\n' >&2
    systemctl --user --no-pager status "$UNIT_NAME" >&2 || true
    journalctl --user -u "$UNIT_NAME" -n 20 --no-pager >&2 || true
    exit 1
fi

sleep 1
if ! systemctl --user is-active --quiet "$UNIT_NAME"; then
    printf 'Сервис не запустился. Статус и журнал:\n' >&2
    systemctl --user --no-pager status "$UNIT_NAME" >&2 || true
    journalctl --user -u "$UNIT_NAME" -n 20 --no-pager >&2 || true
    exit 1
fi

printf 'Установлено и запущено: %s\n' "$UNIT_NAME"
printf 'Проверка: systemctl --user status %s\n' "$UNIT_NAME"
