# Для работы

> [!warning] macOS (min)
> У меня стоит тулкит разработки от Apple
> Некоторые зависимости могли браться оттуда.
>
> Это минимальная mac-ветка репозитория (урезанная версия `macos`; полная — в ветке `macos`, Linux — в ветке `linux`).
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
3. `zsh` - **brew?** (`zsh`) - оболочка + Plug:
    - OhMyZsh - **brew** (`oh-my-zsh`) - фреймворк
    - JetBrainsMono - **brew** (`font-jetbrains-mono`) - **(regular 14)** — Kitty *(у него свои иконки)*
    - `lsd` - **brew** (`lsd`) - *(LSDeluxe)*
    - `bat` - **brew** (`bat`) - *(cat с подсветкой)*
    - `btop` - **brew** (`btop`) - *(крутой top)*
    - `zoxide` - **brew** (`zoxide`) - *(умный `cd` по последним папкам?)*
    - `fzf` - **brew** (`fzf`) - *(поиск по файлам)*
    - `yazi` - **brew** (`yazi`) - файловый менеджер для терминала
        - `ripgrep` - **brew** (`ripgrep`) - замена grep, поставил чисто для `yazi`
        - `fd` - **brew** (`fd`) - замена find, поставил чисто для `yazi`
    - `fzf-tab` - **brew** (`fzf-tab`) - плагин zsh (`.zshrc`)
    - `zsh-autosuggestions` - **brew** (`zsh-autosuggestions`) - плагин zsh (`.zshrc`)
    - `zsh-syntax-highlighting` - **brew** (`zsh-syntax-highlighting`) - плагин zsh (`.zshrc`)
4. `nvim` - **brew** (`neovim`):
    - Node - **brew** (`node`) - для работы некоторых плагинов в нем
    - Tree-sitter, tree-sitter-cli - **brew** (`tree-sitter`, `tree-sitter-cli`)
    - imagemagick - **brew** (`imagemagick`)
5. `treemd` - **brew** (`treemd`) - просмотр md с кликабельными ссылками
6. Kitty - **brew** (`kitty`) - терминал, нравится визуально. Оставлю только из-за этого
7. MacTex - **brew** (`mactex`) - LaTeX для `vimtex` в `nvim` (`.config/nvim`)

# Программы
1. LocalSend - **brew** (`localsend`) - передача файлов между устройствами в локальной сети (аналог AirDrop)
    - localsend-cli - **brew** (`localsend-cli`) - CLI для отправки из Yazi (`g s`) и терминала
