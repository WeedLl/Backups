---
tags:
  - sys
  - sys/app
type: guide
source: by_ai
created: 2026-12-14
---
# Bluetooth-наушники не подключаются после сна: гонка WirePlumber и BlueZ

> [!abstract] TL;DR
> После выхода из сна Intel AX211 сбрасывается по USB, `hci0` заново грузит прошивку, а WirePlumber опрашивает BlueZ слишком рано и получает `GetManagedObjects: NoReply`. После этого A2DP-эндпоинты не регистрируются до конца сессии, и наушники не подключаются, хотя сопряжение целое.
> Быстрое лечение — `systemctl --user restart wireplumber`.
> Постоянное — пользовательский сервис, который слушает logind `PrepareForSleep(false)` и перезапускает WirePlumber после пробуждения. Root не нужен, питание не трогается.

## Симптомы

- Наушники (в данном случае `deespi-D35`, а также Galaxy Buds) сопряжены, но подключение падает.
- В журнале BlueZ: `a2dp-sink profile connect failed: Protocol not available`.
- `bluetoothctl show` до рестарта WirePlumber не содержит `Audio Sink` / `Audio Source` / `Handsfree`.
- «Забыть устройство» и переспаривание не помогают: ломается не спаривание, а аудиопрофиль на стороне хоста.

## Что происходит (по журналу 14.12.2026)

| Время | Событие |
|---|---|
| 12:39:56 | выход из S3: `xhci_hcd: xHC error in resume, USBSTS 0x411, Reinit`; сброс `usb 1-14` (AX211); `hci0: Found device firmware: intel/ibt-1040-0041.sfi` |
| 12:39:58 | `PM: suspend exit`, `System returned from sleep operation 'suspend'` |
| 12:40:23 | `wireplumber: spa.bluez5: GetManagedObjects() failed: org.freedesktop.DBus.Error.NoReply` |
| 12:52:31 | ручной `systemctl --user restart wireplumber`; BlueZ зарегистрировал 21 `Endpoint registered` (SBC, AAC, aptX, LDAC и т.д.) |

Цепочка: сброс USB → перезагрузка прошивки BT → BlueZ ещё не готов → WirePlumber получает таймаут и больше не переспрашивает → медиаэндпоинтов нет.

## Это проблема железа или связки?

Это **связка**, а не «сломанный наушник»:

- **Железо**: Intel AX211 — комбо Wi-Fi + Bluetooth на USB (`8087:0033`); на этой плате при resume xhci сбрасывает USB-устройство, и прошивка BT грузится заново. Это создаёт окно, в котором BlueZ недоступен.
- **ПО**: WirePlumber при старте/пробуждении опрашивает BlueZ один раз; при `NoReply` не повторяет попытку. BlueZ поднимается позже — эндпоинты не регистрируются.

Похожие гонки встречаются и на других USB-BT-адаптерах, особенно комбо-чипах и при агрессивном USB-автосусленде. AX211 — не уникальный, но удобный триггер: сброс происходит стабильно после каждого S3.

## Десктоп или ноутбук

- **Десктоп** (эта машина): батареи нет, `/sys/class/power_supply/` пуст, CPU/платформенные профили энергосбережения не имеют смысла. Но S3 используется, поэтому проблема воспроизводится. Если ПК никогда не уходит в сон, симптома не будет.
- **Ноутбук**: сон/пробуждение часты, та же гонка вероятна; сервис подходит без изменений. Дополнительно там осмысленно отключать USB-автосусленд (`btusb enable_autosuspend=0`), потому что он экономит энергию и провоцирует сбросы; на десктопе это уже вопрос стабильности, а не экономии.

`btusb enable_autosuspend` — это **USB runtime PM**, а не профиль энергосбережения CPU; не путать с `power-profiles-daemon`/TLP.

## Когда повторится

- после suspend/resume, если адаптер сбрасывается и прошивка грузится заново;
- на комбо-чипах Wi-Fi+BT на USB;
- если WirePlumber стартует раньше, чем BlueZ зарегистрировал медиаэндпоинты;
- после hibernate — аналогично, но тайминги другие;
- при холодной загрузке обычно не проявляется: systemd упорядочивает запуск, и гонки нет.

## Решение

### Быстро, когда уже не подключается

```bash
systemctl --user restart wireplumber
```

Проверка: `bluetoothctl show | grep -E 'Audio Sink|Audio Source|Handsfree'` — профили вернулись.

### Постоянно: пользовательский сервис (реализовано)

Компоненты лежат в `my_files/FIX/bluetooth-wireplumber-resume/`:

- `wireplumber-resume.sh` — слушает `PrepareForSleep` через `dbus-monitor` и после `false` (пробуждение) ждёт 3 с и делает `systemctl --user restart wireplumber`;
- `wireplumber-resume.service` — user-юнит с `Restart=always`;
- `install.sh` — копирует в `~/.local/bin` и `~/.config/systemd/user`, включает сервис;
- `readme` — симлинк на этот файл.

Установка:

```bash
./install.sh              # проверки + установка + включение
./install.sh --check      # только проверки и состояние
./install.sh --dry-run    # показать план, ничего не менять
./install.sh --force      # перезаписать с бэкапом существующих файлов
./install.sh --uninstall  # выключить и удалить
```

`install.sh` сначала проверяет окружение и пути; если что-то не так, печатает список проблем и **завершается с кодом 1, ничего не меняя**. Проверяются:

- запуск не от root;
- `systemctl --user` (пользовательский systemd-менеджер);
- наличие user-юнита `wireplumber.service`;
- `logind` на системной шине (`PrepareForSleep`);
- команды `dbus-monitor`, `stdbuf`, `logger`, `busctl`, `wireplumber`;
- права на `~/.local/bin` и `~/.config/systemd/user`;
- отсутствие уже существующих файлов (перезапись — только с `--force`, старые файлы сохраняются как `.bak.<дата>`);
- предупреждение, если `pactl` не видит PipeWire (похоже на чистый PulseAudio).

После `enable` сервис запускается автоматически при каждом входе; suspend/resume он переживает без ручного вмешательства. Если ПК грузится в greeter без автологина и сервис нужен до входа — дополнительно `loginctl enable-linger weed`.

### Альтернативы (не выбраны)

- **Системный хук** `/usr/lib/systemd/system-sleep/50-wp-restart` + `runuser` — тот же рестарт, но нужен root и затрагивает все сессии.
- **`btusb enable_autosuspend=0` + udev `power/control=on`** — уменьшает USB-сбросы, но само по себе не гарантирует устранение гонки; на десктопе не про экономию энергии.

## Проверка

```bash
systemctl --user status wireplumber-resume.service
journalctl --user -u wireplumber-resume -f     # запуск сервиса
journalctl -t wireplumber-resume                # сообщения скрипта
systemctl --user show -p ActiveEnterTimestamp wireplumber --value
bluetoothctl show | grep -E 'Audio Sink|Audio Source'
```

Тест без реального сна: послать сигнал logind (если политика D-Bus разрешает) —

```bash
dbus-send --system --type=signal /org/freedesktop/login1 \
  org.freedesktop.login1.Manager.PrepareForSleep boolean:false
```

На этой машине сработало: в журнале `resume detected; restarting wireplumber`, `wireplumber restarted`, `ActiveEnterTimestamp` обновился, профили остались.

## Перенос на новую машину

Переносится:

- скрипт и юнит — без изменений, если там **systemd + WirePlumber + PipeWire** и используется logind;
- `install.sh` — копирует и включает.

Может отличаться:

- **PulseAudio** вместо PipeWire/WirePlumber → команда другая (`systemctl --user restart pulseaudio` или `pulseaudio -k`), юнит нужно адаптировать;
- **нет suspend/resume** (сервер/десктоп без сна) → сервис не нужен;
- **другой адаптер** → `btusb`/udev-твики (если понадобятся) с другими `idVendor:idProduct`;
- **BlueZ/WirePlumber новее** — возможно, гонка уже исправлена; проверить, воспроизводится ли;
- **нет logind** (не systemd) → слушать другой источник события сна.

## Откат

```bash
systemctl --user disable --now wireplumber-resume.service
rm -f ~/.config/systemd/user/wireplumber-resume.service ~/.local/bin/wireplumber-resume.sh
systemctl --user daemon-reload
```
