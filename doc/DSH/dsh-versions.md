---
tags:
  - sys
type: backup
source: by_ai
created: 2026-12-18
time: 2026-12-18T14:36:05+03:00
---
# DSH: версии и журнал обновлений

> [!abstract] TL;DR
> Сейчас: ядро **0.3.0-rc.2** (npm-global), TUI **0.21.3** (профиль `tui`), 15 плагинов в 3 профилях.
> Последнее обновление 18.12.2026: ядро 0.2.2-rc.5 → 0.3.0-rc.2, TUI 0.20.2 → 0.21.3, изменено 5 плагинов.
> Проверка: 0 ошибок, 3 предупреждения. Снимок: `20261218-143054-pre-apply-143054`.
> Предыдущее обновление 18.12.2026: ядро 0.2.2-rc.5 → 0.3.0-rc.2, TUI 0.20.2 → 0.21.3.

## Содержание
- [[#Сейчас]]
- [[#Последнее обновление]]
- [[#Предыдущее обновление]]
- [[#История]]
- [[#Снимки и откат]]

## Сейчас

| Компонент | Версия | Тип | Где |
|---|---|---|---|
| Ядро DSH | 0.3.0-rc.2 | npm-global | `~/.local/lib/node_modules/@deepseek-ai/dsh` |
| TUI | 0.21.3 | registry | профиль `tui` |

### Плагины

| Профиль | Плагин | Версия | Тип |
|---|---|---|---|
| headless | dsh-session-alerts | 1.0.0 | file: |
| tui | dsh-fact-check | 2.0.2 | registry |
| tui | dsh-session-alerts | 1.0.0 | file: |
| tui | dsh-session-delete | 0.2.0 | file: |
| tui | dsh-tui-workspace-sidebar | 0.1.5 | registry |
| web | @geecraft23/dsh-token-usage | 0.3.0 | registry |
| web | dsh-at-file | 0.7.0 | url |
| web | dsh-composer-markdown | 0.1.4 | registry |
| web | dsh-context | 0.96.0 | registry |
| web | dsh-cost-meter | 1.9.119 | registry |
| web | dsh-ctl | 0.1.1 | registry |
| web | dsh-fact-check | 1.5.1 | github |
| web | dsh-session-alerts | 1.0.0 | file: |
| web | dsh-session-recycle-bin | 0.5.0 | registry |
| web | dshmarket | 1.88.4 | registry |

**Среда:** Linux x86_64 · node v26.14.0 · npm 12.2.3 · pnpm 12.28.0.

## Последнее обновление

**Когда:** 18.12.2026 14:36 · **Тип:** обновление · **Снимок:** `~/.dsh/updates/snapshots/20261218-143054-pre-apply-143054` · **Проверка:** 0 ошибок, 3 предупреждения

| Компонент | Профиль | До | После | Δ | Примечание |
|---|---|---|---|---|---|
| Ядро DSH | — | 0.2.2-rc.5 | 0.3.0-rc.2 | minor | npm-global |
| TUI | tui | 0.20.2 | 0.21.3 | minor | peer ok |
| dsh-session-alerts | headless | 1.0.0 | 1.0.0 | — | `file:`-форк |
| dsh-fact-check | tui | 1.5.2 | 2.0.2 | major | registry |
| dsh-session-alerts | tui | 1.0.0 | 1.0.0 | — | `file:`-форк |
| dsh-session-delete | tui | 0.2.0 | 0.2.0 | — | `file:`-форк |
| dsh-tui-workspace-sidebar | tui | 0.1.5 | 0.1.5 | — | registry |
| @geecraft23/dsh-token-usage | web | 0.3.0 | 0.3.0 | — | registry |
| dsh-at-file | web | 0.6.3 | 0.7.0 | minor | URL/архив |
| dsh-composer-markdown | web | 0.1.4 | 0.1.4 | — | registry |
| dsh-context | web | 0.78.2 | 0.96.0 | minor | registry |
| dsh-cost-meter | web | 1.9.46 | 1.9.119 | patch | registry |
| dsh-ctl | web | 0.1.1 | 0.1.1 | — | registry |
| dsh-fact-check | web | 1.5.1 | 1.5.1 | — | github |
| dsh-session-alerts | web | 1.0.0 | 1.0.0 | — | `file:`-форк |
| dsh-session-recycle-bin | web | 0.5.0 | 0.5.0 | — | registry |
| dshmarket | web | 1.73.6 | 1.88.4 | minor | registry |

**Не обновилось:** —

**Предупреждения:** global: dsh_backup не покрывает файлы TUI: agent-view-sessions.json, last-run.json, last-used.json, session-index.json, session-mounts.json, workspace-sidebar.json; global: вне dsh_backup: /home/weed/.dsh/storages; global: вне dsh_backup: /home/weed/.dsh/.credentials.yaml (только с -s)

> [!warning] Нужен ручной перезапуск
> Текущая TUI/web-сессия работает на старом коде. Перезапусти TUI вручную — скилл этого не делает.

> [!tip] Откат
> `~/.dsh/skills/dsh-update/scripts/rollback.sh --snapshot "~/.dsh/updates/snapshots/20261218-143054-pre-apply-143054" --yes`

## Предыдущее обновление

**Когда:** 18.12.2026 14:35 · **Тип:** обновление · **Снимок:** `~/.dsh/updates/snapshots/20261218-143054-pre-apply-143054` · **Проверка:** 0 ошибок, 4 предупреждения

| Компонент | Профиль | До | После | Δ | Примечание |
|---|---|---|---|---|---|
| Ядро DSH | — | 0.2.2-rc.5 | 0.3.0-rc.2 | minor | npm-global |
| TUI | tui | 0.20.2 | 0.21.3 | minor | peer ok |
| dsh-fact-check | tui | 1.5.2 | 2.0.2 | major | registry |
| dsh-context | web | 0.78.2 | 0.96.0 | minor | registry |
| dsh-cost-meter | web | 1.9.46 | 1.9.119 | patch | registry |
| dshmarket | web | 1.73.6 | 1.88.4 | minor | registry |

**Итог:** 6 компонентов, 0 ошибок, 4 предупреждения.

## История

| Дата | Тип | Ядро | TUI | Плагины | Проверка | Снимок |
|---|---|---|---|---|---|---|
| 18.12.2026 14:36 | обновление | 0.2.2-rc.5 → 0.3.0-rc.2 | 0.20.2 → 0.21.3 | 5 | 0 / 3 | `20261218-143054-pre-apply-143054` |
| 18.12.2026 14:35 | обновление | 0.2.2-rc.5 → 0.3.0-rc.2 | 0.20.2 → 0.21.3 | 4 | 0 / 4 | `20261218-143054-pre-apply-143054` |

## Снимки и откат

- Последний снимок: `~/.dsh/updates/snapshots/20261218-143054-pre-apply-143054`
- Предыдущий: `~/.dsh/updates/snapshots/20261218-143054-pre-apply-143054`
- Хранится: 5 снимков, 20 отчётов.
- Откат: `~/.dsh/skills/dsh-update/scripts/rollback.sh --snapshot "<путь>" --yes`
- Последний отчёт: `~/.dsh/updates/reports/verify-20261218-143600`
