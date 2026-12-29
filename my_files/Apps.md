# Для работы

> [!warning] macOS
> У меня стоит тулкит разработки от Apple
> Некоторые зависимости могли браться оттуда.
>
> Это mac-ветка репозитория (`linux` — Linux-версия, `min` — минимальная mac-версия).
>
> **Формат строки:**
> ```text
> Имя - **источник** (`пакет`) - комментарий
> ```
> - **источник:** **brew** — Homebrew (формулы и каски); **brew?** — в исходном списке стоял под вопросом; **git** — ставится из git; **—** — источник в исходном списке не указан (не brew);
> - **пакет** — имя формулы/каска или пакета в backticks в круглых скобках (несколько — через запятую); `—` — пакет не указан;
> - комментарий — короткое описание.
>
> **Печать и сканирование:** на macOS CUPS встроен (`lp`, `lpstat`, `lpadmin`; принтер добавляется в «Системные настройки → Принтеры и сканеры»), сканирование — встроенные Image Capture/AirScan; отдельные brew-пакеты не нужны. Для `g p` в Yazi принтер должен быть настроен по умолчанию.

1. HomeBrew - **brew** (`brew`) - менеджер пакетов
2. `git` - **brew** (`git`)
3. `lazygit` - **brew** (`lazygit`)
4. `zsh` - **brew?** (`zsh`) - оболочка + Plug:
    - OhMyZsh - **brew** (`oh-my-zsh`) - фреймворк
    - JetBrainsMono NFM - **brew** (`font-jetbrains-mono-nerd-font`) - **(regular 14)** — Alacritty
    - JetBrainsMono - **brew** (`font-jetbrains-mono`) - **(regular 14)** — Kitty *(у него свои иконки)*
    - `fastfetch` - **brew** (`fastfetch`) - красивое отображение информации по системе при открытии терминала
    - `lsd` - **brew** (`lsd`) - *(LSDeluxe)*
    - `bat` - **brew** (`bat`) - *(cat с подсветкой)*
    - `btop` - **brew** (`btop`) - *(крутой top)*
    - `zoxide` - **brew** (`zoxide`) - *(умный `cd` по последним папкам?)*
    - `fzf` - **brew** (`fzf`) - *(поиск по файлам)*
    - `yazi` - **brew** (`yazi`) - файловый менеджер для терминала
        - `ripgrep` - **brew** (`ripgrep`) - замена grep, поставил чисто для `yazi`
        - `fd` - **brew** (`fd`) - замена find, поставил чисто для `yazi`
5. `nvim` - **brew** (`neovim`):
    - Node - **brew** (`node`) - для работы некоторых плагинов в нем
    - Tree-sitter, tree-sitter-cli - **brew** (`tree-sitter`, `tree-sitter-cli`)
    - imagemagick - **brew** (`imagemagick`)
6. MacVim и Neovide - **brew** (`macvim`, `neovide`) - для `vim` и `nvim` соответственно
7. `vim` - **brew** (`macvim`) - из brew macvim
    - vim-plug - **git** (`vim-plug`) - менеджер плагинов
    > [!note] Ну случай, если отвалится NeoVim
8. `treemd` - **brew** (`treemd`) - просмотр md с кликабельными ссылками
9. Kitty - **brew** (`kitty`) - терминал, нравится визуально. Оставлю только из-за этого
10. Alacritty - **brew** (`alacritty`) - терминал, тоже не плох, нужен для tmux (kitty сложно подстроить для этого)
11. `tmux` - **brew** (`tmux`)
12. AeroSpace - **brew** (`aerospace`) - WM для macOS
13. Raycast - **—** (`—`) - нормальная замена spotlight!
14. DSH *(web profile)* + [`dsh-tui`](https://github.com/ccch1mneyyy/dsh-TUI/tree/main) - **—** (`—`)
15. PostgreSQL - **brew** (`postgresql`)
16. PgAdmin 4 - **brew** (`pgadmin4`)
17. `pgcli` - **brew** (`pgcli`) - Как `psql` только с автокомплитом и подсветкой синтаксиса
18. MacTex - **brew** (`mactex`)
19. ADB (android debug bridge) - **brew** (`android-platform-tools`) - для передачи файлов с андроид.
20. Handy - **—** (`—`) - отличная транскрипция, а также перевод голоса в текст на другой язык.
    - модели: Parakeet Ultra, Canary 1B v2

# Программы
1. Obsidian - **brew** (`obsidian`)
2. Zen - **brew** (`zen`) - Zen browser
3. Telegram - **—** (`—`)
4. Discord - **—** (`—`)
5. PyCharm - **—** (`—`)
6. LocalSend - **brew** (`localsend`) - передача файлов между устройствами в локальной сети (аналог AirDrop)
    - localsend-cli - **brew** (`localsend-cli`) - CLI для отправки из Yazi (`g s`) и терминала
- Остальные по желанию

# Полезные утилиты
1. CheatSheet - **—** (`—`)
2. Downie 4 - **—** (`—`)
3. iStat menus - **—** (`—`)
4. Gemini 2 - **—** (`—`) - Сканер дубликатов файлов
5. iMazing - **—** (`—`)
