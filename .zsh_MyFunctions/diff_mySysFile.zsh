#Сравнивает различия. Без аргументов - только отчёт по всем файлам.
#diff_mySysFile                  # проверить всё, только отчёт
#diff_mySysFile zsh git          # проверить только zsh и git
#diff_mySysFile diff             # проверить всё + nvim -d для отличающихся
#diff_mySysFile diff zsh vim     # nvim -d только для zsh и vim (если они отличаются)
# nvim берётся из PATH; старый жёсткий путь /opt/homebrew/bin/nvim был macOS-спецификой.

diff_mySysFile() {
	if [[ "$1" == "-h" || "$1" == "--help" ]]; then
		command cat <<EOF
diff_mySysFile — сравнить текущие файлы с бэкапом. Все, по одному или попарно "nVim -d"

Доступные компоненты:
  diff          - модификатор открытия попарного сравнения в "nVim -d"
  bash          - .bash_profile
  zsh           - .zshrc
  zshf          - .zsh_MyFunctions/
  omz           - .oh-my-zsh/custom/
  ultisnips     - .vim/UltiSnips/
  vim           - .vimrc
  nvim          - .config/nvim/
  neovide       - .config/neovide/config.toml
  ideavim       - .ideavimrc
  git           - .gitconfig
  lazygit       - .config/lazygit/config.yml
  psql          - .config/psql/.psqlrc
  pgcli         - .config/pgcli/config
  mycli         - .config/mycli/.myclirc
  btop          - .config/btop/btop.conf
  kitty         - .config/kitty/
  alacritty     - .config/alacritty/
  yazi          - .config/yazi/
  tmux          - .config/tmux/tmux.conf
  treemd        - .config/treemd/config.toml
  mpv           - .config/mpv/ (mpv.conf + input.conf; vim-навигация)
  handy         - .local/share/com.pais.handy/settings_store.json (настройки Handy; могут быть API-ключи — не коммитить)
  niri          - .config/niri/ (в cfg/display.kdl — машинные output/mode/scale)
  noctalia      - .config/noctalia/config.toml (ручной переносимый слой; остальные *.toml в каталоге — активные слои)
  noctalia-state - .local/state/noctalia/settings.toml (настройки GUI; перекрывают config.toml; storage.key — секрет)
  mimeapps      - .config/mimeapps.list (ассоциации приложений)
  xdg           - .config/user-dirs.dirs
  xdg-locale    - .config/user-dirs.locale

Машинно-зависимое: niri (cfg/display.kdl: имя выхода, режим, scale) и
noctalia-state (бар, размещение панелей по мониторам). На другой машине эти
строки ожидаемо различаются — восстанавливать осознанно, а не заливать вслепую.

Noctalia, три файла:
  config.toml          - ~/.config/noctalia/ — ручной переносимый слой, грузится первым;
  settings.toml        - ~/.local/state/noctalia/ — настройки GUI, грузится последним и перекрывает config.toml;
  noctalia-config.toml - my_files/ — снимок обоих (GUI-экспорт), активным конфигом НЕ является.
В .config/noctalia/ держим только config.toml: любой другой *.toml там становится активным слоем.
storage.key, историю уведомлений и буфер не копируем: без ключа .enc не читаются.

Пример:
  diff_mySysFile zsh bash or diff_mySysFile diff (=all) or diff_mySysFile psql omz
EOF
		return 0
	fi

	local vimdiff_bin
	vimdiff_bin="$(command -v nvim 2>/dev/null)"
	local dest="~/Documents/ForSys/Backup"
	dest=${~dest}

	if [[ ! -d "$dest" ]]; then
		echo "Папка бэкапа не найдена: $dest"
		return 1
	fi

	local use_vimdiff_McV=false
	local components=()

	for arg in "$@"; do
		if [[ $arg = "diff" ]]; then
			use_vimdiff_McV=true
		else
			components+=$arg
		fi
	done

	# Маппинг: ключ => "текущий_файл:файл_в_бэкапе"
	typeset -A items
	items=(
		bash "~/.bash_profile:$dest/.bash_profile"
		zsh "~/.zshrc:$dest/.zshrc"
		zshf "~/.zsh_MyFunctions:$dest/.zsh_MyFunctions"
		vim "~/.vimrc:$dest/.vimrc"
		nvim "~/.config/nvim:$dest/.config/nvim"
		neovide "~/.config/neovide/config.toml:$dest/.config/neovide/config.toml"
		ideavim "~/.ideavimrc:$dest/.ideavimrc"
		git "~/.gitconfig:$dest/.gitconfig"
		lazygit "~/.config/lazygit/config.yml:$dest/.config/lazygit/config.yml"
		psql "~/.config/psql/.psqlrc:$dest/.config/psql/.psqlrc"
		pgcli "~/.config/pgcli/config:$dest/.config/pgcli/config"
		mycli "~/.config/mycli/.myclirc:$dest/.config/mycli/.myclirc"
		ultisnips "~/.vim/UltiSnips:$dest/.vim/UltiSnips"
		omz "~/.oh-my-zsh/custom:$dest/.oh-my-zsh/custom"
		btop "~/.config/btop/btop.conf:$dest/.config/btop/btop.conf"
		kitty "~/.config/kitty:$dest/.config/kitty"
		alacritty "~/.config/alacritty:$dest/.config/alacritty"
		yazi "~/.config/yazi:$dest/.config/yazi"
		tmux "~/.config/tmux/tmux.conf:$dest/.config/tmux/tmux.conf"
		treemd "~/.config/treemd/config.toml:$dest/.config/treemd/config.toml"
		mpv "~/.config/mpv:$dest/.config/mpv"
		handy "~/.local/share/com.pais.handy/settings_store.json:$dest/.local/share/com.pais.handy/settings_store.json"
		niri "~/.config/niri:$dest/.config/niri"
		noctalia "~/.config/noctalia:$dest/.config/noctalia"
		noctalia-state "~/.local/state/noctalia/settings.toml:$dest/.local/state/noctalia/settings.toml"
		mimeapps "~/.config/mimeapps.list:$dest/.config/mimeapps.list"
		xdg "~/.config/user-dirs.dirs:$dest/.config/user-dirs.dirs"
		xdg-locale "~/.config/user-dirs.locale:$dest/.config/user-dirs.locale"
	)
	typeset -A diff_details

	# Если компоненты не указаны — проверяем все
	if [[ ${#components} -eq 0 ]]; then
		components=("${(k)items[@]}")
	fi

	local found_diff=false
	local missing_home=()
	local missing_backup=()
	local different=()
	local identical=()
	local diff_output
	local missing_both=()

	for key in "${components[@]}"; do
		if [[ -z "${items[$key]+x}" ]]; then
			echo "Неизвестный компонент: $key"
			continue
		fi

		local spec="${items[$key]}"
		local current="${spec%:*}"
		local backup="${spec#*:}"
		current=${~current}
		backup=${~backup}

		local home_exists=true
		local backup_exists=true

		[[ ! -e "$current" && ! -L "$current" ]] && home_exists=false
		[[ ! -e "$backup" && ! -L "$backup" ]] && backup_exists=false

		if [[ $home_exists = false && $backup_exists = false ]]; then
			missing_both+=$key
			continue
		fi

		if [[ $home_exists = false ]]; then
			missing_home+=$key
			continue
		fi

		if [[ $backup_exists = false ]]; then
			missing_backup+=$key
			continue
		fi
		# Сравнение
		diff_output=$(LC_ALL=C command diff -rq "$current" "$backup" 2>/dev/null)
		if [[ $? -eq 0 ]]; then
			identical+=$key
		else
			different+=$key
			found_diff=true
			# Для директорий собираем детали
			if [[ -d "$current" && -d "$backup" ]]; then
				local details=()
				while IFS= read -r line; do
					[[ -z "$line" ]] && continue
					if [[ "$line" = *" differ" ]]; then
						local f="$line"
						f="${f#Files }"
						f="${f#Binary files }"
						f="${f% differ}"
						f="${f%% and *}"
						f="${f#"$current"/}"
						details+="    отличается: $f"
					elif [[ "$line" = "Only in "* ]]; then
						details+="    $line"
					fi
				done <<<"$diff_output"
				diff_details[$key]="${(F)details}"
			else
				diff_details[$key]="    $diff_output"
			fi
		fi

	done

	# Отчёт
	echo "=== Проверка конфигов ==="
	echo ""

	if [[ ${#identical} -gt 0 ]]; then
		echo "Без изменений:"
		for k in "${identical[@]}"; do
			echo "  $k"
		done
		echo ""
	fi

	if [[ ${#different} -gt 0 ]]; then
		echo "Отличаются:"
		for k in "${different[@]}"; do
			echo "  $k"
			[[ -n "${diff_details[$k]}" ]] && echo "${diff_details[$k]}"
		done
		echo ""
	fi

	if [[ ${#missing_home} -gt 0 ]]; then
		echo "Нет текущего файла (только в бэкапе):"
		for k in "${missing_home[@]}"; do
			echo "  $k"
		done
		echo ""
	fi

	if [[ ${#missing_backup} -gt 0 ]]; then
		echo "Нет в бэкапе (только текущий):"
		for k in "${missing_backup[@]}"; do
			echo "  $k"
		done
		echo ""
	fi

	if [[ ${#missing_both} -gt 0 ]]; then
		echo "Нет ни в системе, ни в бэкапе:"
		for k in "${missing_both[@]}"; do
			echo "  $k"
		done
		echo ""
	fi

	if [[ $found_diff = false ]]; then
		echo "Различий нет."
	fi

	# vimdiff_McV для отличающихся
	if [[ $use_vimdiff_McV = true && ${#different} -gt 0 && -z $vimdiff_bin ]]; then
		echo ""
		echo "nVim не найден в PATH — сравнение в редакторе пропущено."
	elif [[ $use_vimdiff_McV = true && ${#different} -gt 0 ]]; then
		echo ""
		echo "Открытие nVim -d для отличающихся файлов..."
		for key in "${different[@]}"; do
			local spec="${items[$key]}"
			local current="${spec%:*}"
			local backup="${spec#*:}"
			current=${~current}
			backup=${~backup}
			if [[ -d "$current" && -d "$backup" ]]; then
				# Для директорий — находим отличающиеся файлы
				local diff_files=()
				local only_in=()
				while IFS= read -r line; do
					[[ -z "$line" ]] && continue
					if [[ "$line" = *" differ" ]]; then
						# "Files A and B differ" или "Binary files A and B differ"
						local f="$line"
						f="${f#Files }"
						f="${f#Binary files }"
						f="${f% differ}"
						f="${f%% and *}"
						f="${f#"$current"/}"
						diff_files+="$f"
					elif [[ "$line" = "Only in "* ]]; then
						only_in+="$line"
					fi
				done < <(LC_ALL=C command diff -rq "$current" "$backup" 2>/dev/null)
				if [[ ${#diff_files} -eq 0 && ${#only_in} -eq 0 ]]; then
					echo ">>> $key: различий не найдено"
				else
					if [[ ${#only_in} -gt 0 ]]; then
						echo ">>> $key: файлы только с одной стороны:"
						for line in "${only_in[@]}"; do
							echo "    $line"
						done
					fi
					for f in "${diff_files[@]}"; do
						echo ""
						echo ">>> $key/$f"
						"$vimdiff_bin" -d "$current/$f" "$backup/$f"
					done
				fi
			else
				echo ""
				echo ">>> $key: $current <-> $backup"
				"$vimdiff_bin" -d "$current" "$backup"
			fi
		done
	elif [[ $use_vimdiff_McV = true && ${#different} -eq 0 ]]; then
		echo ""
		echo "Отличий нет — nVim -d не нужен."
	fi
}
