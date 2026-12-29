backup_mySysFile() {
	if [[ "$1" == "-h" || "$1" == "--help" ]]; then
		command cat <<EOF
backup_mySysFile — обновить бэкапа

Доступные компоненты:
  all           - все компоненты
  bash          - .bash_profile
  zsh           - .zshrc
  zshf          - .zsh_MyFunctions/
  omz           - .oh-my-zsh/custom/
  ultisnips     - .vim/UltiSnips/
  vim           - .vimrc
  nvim          - .config/nvim/
  ideavim       - .ideavimrc
  git           - .gitconfig
  mycli         - .config/mycli/.myclirc
  btop          - .config/btop/btop.conf
  kitty         - .config/kitty/
  yazi          - .config/yazi/
  treemd        - .config/treemd/config.toml

Пример:
  backup_mySysFile zsh bash or backup_mySysFile all
EOF
		return 0
	fi

	local dest="~/Documents/ForSys/Backup"
	dest=${~dest}
	mkdir -p "$dest"

	typeset -A items
	items=(
		bash "~/.bash_profile:$dest/.bash_profile"
		zsh "~/.zshrc:$dest/.zshrc"
		zshf "~/.zsh_MyFunctions/:$dest/.zsh_MyFunctions"
		vim "~/.vimrc:$dest/.vimrc"
		nvim "~/.config/nvim/:$dest/.config/nvim"
		ideavim "~/.ideavimrc:$dest/.ideavimrc"
		git "~/.gitconfig:$dest/.gitconfig"
		mycli "~/.config/mycli/.myclirc:$dest/.config/mycli/.myclirc"
		ultisnips "~/.vim/UltiSnips/:$dest/.vim/UltiSnips"
		omz "~/.oh-my-zsh/custom/:$dest/.oh-my-zsh/custom"
		btop "~/.config/btop/btop.conf:$dest/.config/btop/btop.conf"
		kitty "~/.config/kitty/:$dest/.config/kitty"
		yazi "~/.config/yazi/:$dest/.config/yazi"
		treemd "~/.config/treemd/config.toml:$dest/.config/treemd/config.toml"
	)

	if [[ $# -eq 0 ]]; then
		echo "Использование: backup_mySysFile [bash|zsh|vim|nvim|ideavim|git|ultisnips|omz|btop|kitty|yazi|treemd|all]"
		return 1
	fi

	for arg in "$@"; do
		if [[ $arg = "all" ]]; then
			for key in "${(k)items[@]}"; do
				_backup_item "$key" "$dest" "$items[$key]"
			done
			return
		fi

		if [[ -z "${items[$arg]+x}" ]]; then
			echo "Неизвестный компонент: $arg"
			continue
		fi
		_backup_item "$arg" "$dest" "${items[$arg]}"
	done
}

function _backup_item() {
	local key=$1 dest=$2 spec=$3
	local src dst

	if [[ "$spec" = *":"* ]]; then
		src=${spec%:*}
		dst=${spec#*:}
	else
		src=$spec
		dst=$dest
	fi

	src=${~src}
	dst=${~dst}

	if [[ ! -e "$src" && ! -L "$src" ]]; then
		echo "Пропущено (не найдено): $src"
		return
	fi

	local src_display="$src"

	if [[ -d "$src_display" ]]; then
		mkdir -p "$dst" 2>/dev/null || {
			echo "Не удалось создать каталог: $dst"
			return 1
		}
		if ! cp -Rf "$src_display/." "$dst/" 2>/dev/null; then
			echo "Ошибка копирования: $src_display -> $dst"
			return 1
		fi
		echo "Скопировано: $src_display -> $dst"
	else
		mkdir -p "${dst%/*}" 2>/dev/null
		if ! cp -f "$src_display" "$dst" 2>/dev/null; then
			echo "Ошибка копирования: $src_display -> $dst"
			return 1
		fi
		echo "Скопировано: $src_display -> $dst"
	fi
}
