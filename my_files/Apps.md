# Для работы

> [!note] CachyOS
> **предустановлено CachyOS/Arch** — было в базовой установке; для остальных указан первый доступный источник: **pacman → paru (AUR) → brew**. DSH — `npm`, `vim-plug` — `git`. **только macOS** — на Linux не переносится.
>
> **Формат строки:**
> ```text
> Имя - **источник** (`пакет`) - комментарий
> Имя - **источник** (`пакет`), **предустановлено CachyOS/Arch** - комментарий
> ```
> - **источник:** **pacman** — пакет есть и в CachyOS, и в Arch; **pacman (CachyOS, репозиторий cachyos)** — только в CachyOS-репозитории; **paru (AUR)**, **npm**, **brew**, **git**;
> - **пакет** — имя пакета в backticks в круглых скобках (несколько — через запятую);
> - **предустановлено CachyOS/Arch** — только у предустановленных пакетов; у остальных пометки нет;
> - комментарий — короткое описание.

1. HomeBrew - **brew** (`brew`) - только `python@3.15` и зависимости; основной менеджер — pacman
2. `git` - **pacman** (`git`), **предустановлено CachyOS/Arch** - система контроля версий
3. `lazygit` - **pacman** (`lazygit`) - TUI для git
4. `zsh` - **pacman** (`zsh`), **предустановлено CachyOS/Arch** - оболочка + Plug:
    - OhMyZsh - **pacman (CachyOS, репозиторий cachyos)** (`oh-my-zsh-git`), **предустановлено CachyOS/Arch** - фреймворк для zsh
    - `ttf-jetbrains-mono-nerd` - **pacman** (`ttf-jetbrains-mono-nerd`) - шрифт JetBrainsMono NFM **(regular 14)** — Alacritty
    - `ttf-jetbrains-mono` - **pacman** (`ttf-jetbrains-mono`) - шрифт JetBrainsMono **(regular 14)** — Kitty *(у него свои иконки)*
    - `fastfetch` - **pacman** (`fastfetch`), **предустановлено CachyOS/Arch** - красивое отображение информации по системе при открытии терминала
    - `lsd` - **pacman** (`lsd`) - *(LSDeluxe)*
    - `bat` - **pacman** (`bat`), **предустановлено CachyOS/Arch** - *cat с подсветкой*
    - `btop` - **pacman** (`btop`), **предустановлено CachyOS/Arch** - *крутой top*
    - `zoxide` - **pacman** (`zoxide`) - *(умный `cd` по последним папкам?)*
    - `fzf` - **pacman** (`fzf`), **предустановлено CachyOS/Arch** - *(поиск по файлам)*
    - `yazi` - **pacman** (`yazi`) - файловый менеджер для терминала
        - `ripgrep` - **pacman** (`ripgrep`), **предустановлено CachyOS/Arch** - замена grep, поставил чисто для `yazi`
        - `fd` - **pacman** (`fd`), **предустановлено CachyOS/Arch** - замена find, поставил чисто для `yazi`
        - `ffmpegthumbnailer` - **pacman** (`ffmpegthumbnailer`), **предустановлено CachyOS/Arch** - превью видео в `yazi`
        - `poppler-glib` - **pacman** (`poppler-glib`), **предустановлено CachyOS/Arch** - превью PDF в `yazi`
    - `fzf-tab` - **paru (AUR)** (`fzf-tab`) - плагин zsh
5. `nvim` - **pacman** (`neovim`):
    - `nodejs`, `npm` - **pacman** (`nodejs`, `npm`) - для работы некоторых плагинов
    - `tree-sitter`, `tree-sitter-cli` - **pacman** (`tree-sitter`, `tree-sitter-cli`) - команда одна — `tree-sitter`
    - `imagemagick` - **pacman** (`imagemagick`)
6. `vim` - **pacman** (`vim`), **предустановлено CachyOS/Arch**
    - vim-plug - **git** (`vim-plug`) - менеджер плагинов Vim (нет пакета)
    > [!note] Ну случай, если отвалится NeoVim
7. `treemd` - **pacman** (`treemd`) - просмотр md с кликабельными ссылками
8. Kitty - **pacman** (`kitty`) - терминал, нравится визуально. Оставлю только из-за этого
9. Alacritty - **pacman** (`alacritty`), **предустановлено CachyOS/Arch** - терминал, тоже не плох, нужен для tmux (kitty сложно подстроить для этого)
10. `tmux` - **pacman** (`tmux`) - терминальный мультиплексор
11. DSH *(web profile)* + `dsh-tui` - **npm** (`@deepseek-ai/dsh`, `@deepseek-harness-tui/dsh-tui`) - бинари в `~/.local/bin`
12. PostgreSQL - **pacman** (`postgresql`) - СУБД
13. PgAdmin 4 - **paru (AUR)** (`pgadmin4`) - GUI для PostgreSQL
14. `pgcli` - **pacman** (`pgcli`) - как `psql`, только с автокомплитом и подсветкой синтаксиса
15. ADB (android debug bridge) - **pacman** (`android-tools`) - отладка Android
16. Handy - **paru (AUR)** (`handy`) - транскрипция и перевод голоса в текст
    - `wtype` - **pacman** (`wtype`) - вставка текста в Wayland (альтернатива `ydotool`)
    - модели: Parakeet Ultra, Canary 1B v2
17. `paru` - **pacman (CachyOS, репозиторий cachyos)** (`paru`) - AUR-помощник
18. `croc` - **pacman** (`croc`) - быстрая передача файлов между компьютерами
19. `rsync` - **pacman** (`rsync`), **предустановлено CachyOS/Arch** - синхронизация и резервное копирование файлов
20. `scanimage` - **pacman** (`sane`) - сканирование из терминала (`scanimage`, `sane-find-scanner`)
21. `airscan-discover` - **pacman** (`sane-airscan`) - поиск сетевых сканеров по AirScan/eSCL
22. `cups` - **pacman** (`cups`) - печать из терминала (`lp`, `lpr`, `lpstat`, `lpinfo`, `cancel`), драйверless IPP/AirPrint

# Программы
1. Obsidian - **pacman** (`obsidian`) - заметки (Markdown)
2. Zen - **pacman (CachyOS, репозиторий cachyos)** (`zen-browser-bin`) - команда `zen-browser`
3. Telegram - **pacman** (`telegram-desktop`) - команда `Telegram`
4. Discord - **pacman** (`discord`) - мессенджер
5. PyCharm - **pacman** (`pycharm-community-edition`) - IDE для Python
6. Happ - **paru (AUR)** (`happ-desktop-bin`) - GUI-клиент xray
7. mpv - **pacman** (`mpv`) - видео и музыка, vim-навигация (`input.conf`)
    - `mpv-mpris` - **pacman** (`mpv-mpris`) - MPRIS для виджета «Медиа» в Noctalia
8. LocalSend - **pacman (CachyOS, репозиторий cachyos)** (`localsend`) - передача файлов между устройствами в локальной сети (аналог AirDrop)
9. Steam - **pacman** (`steam`) - игровая платформа Valve
    - ProtonUp-Qt - **pacman (CachyOS, репозиторий cachyos)** (`protonup-qt`) - установка и управление версиями Proton для Steam
10. Simple Scan - **pacman** (`simple-scan`) - сканирование документов (GUI; eSCL/AirScan)
11. system-config-printer - **pacman** (`system-config-printer`) - настройка принтеров CUPS (GUI)
- Остальные по желанию
