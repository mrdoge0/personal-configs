## 
## ZSH CONFIG
## 

# Set distro
if [ -f '/system/build.prop' ]; then
	# Android
	SHDISTRO='Android'
elif [ -d '/nix/store' ]; then
	# NixOS
	SHDISTRO='NixOS'
elif [ -d '/System/Library' ]; then
	# macOS
	SHDISTRO='macOS'
else
	# Linux distros
	case "$(grep '^ID=' /etc/os-release | tr -d "\"\'" | cut -d'=' -f2)" in
		debian)    SHDISTRO='Debian'  ;;
		arch)      SHDISTRO='Arch'    ;;
		fedora)    SHDISTRO='Fedora'  ;;
		ubuntu)    SHDISTRO='Ubuntu'  ;;
		alpine)    SHDISTRO='Alpine'  ;;
		void)      SHDISTRO='Void'    ;;
		linuxmint) SHDISTRO='Mint'    ;;
		cachyos)   SHDISTRO='CachyOS' ;;
		gentoo)    SHDISTRO='Gentoo'  ;;
		nobara)    SHDISTRO='Nobara'  ;;
		antix)     SHDISTRO='antiX'   ;;
		pardus)    SHDISTRO='Pardus'  ;;
		*)         SHDISTRO='Unknown' ;;
	esac
fi
export SHDISTRO

# Fixup: Kitty on NixOS does not automatically enable shell integration by itself for some reason, so let's fix it.
if [ "${SHDISTRO}" = 'NixOS' ] && [ ! -z "${KITTY_INSTALLATION_DIR}" ]; then
	autoload -Uz -- "${KITTY_INSTALLATION_DIR}/shell-integration/zsh/kitty-integration"
	kitty-integration
	unfunction kitty-integration
fi

# Set up Zsh Completions
autoload -U compinit
compinit

# Source Zsh Syntax Highlighting
for SC in '/usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh' '/usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh' '/usr/share/zsh/site-functions/zsh-syntax-highlighting.zsh'; do
	[ -f "${SC}" ] && source "${SC}"
done

# Source Zsh Auto Suggestions
for SC in '/usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh' '/usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh' '/usr/share/zsh/site-functions/zsh-autosuggestions.zsh'; do
	[ -f "${SC}" ] && source "${SC}"
done

# Source Zsh Autocomplete
for SC in '/usr/share/zsh/site-functions/zsh-autocomplete/zsh-autocomplete.plugin.zsh'; do
	[ -f "${SC}" ] && source "${SC}"
done

# Clean the junk ${SC} that has happened in the sourcing of Zsh plugins
unset SC

# Set accent color
case "${SHDISTRO}" in
	Android|Void|Mint|CachyOS|openSUSE) ACCENT='green'   ;;
	NixOS|Arch|Fedora|Alpine)           ACCENT='cyan'    ;;
	Debian|Ubuntu)                      ACCENT='red'     ;;
	Gentoo|Nobara)                      ACCENT='magenta' ;;
	antiX|Pardus)                       ACCENT='yellow'  ;;
	macOS|Unknown|*)                    ACCENT='white'   ;;
esac
export ACCENT

# Custom prompt
if [ -z "${PROMPT_ADD}" ]; then
	export PROMPT="%F{red}[%?]%f %F{$ACCENT}%n@%m%f %F{white}%~%f > "
else
	export PROMPT="%F{red}[%?]%f ${PROMPT_ADD} %F{$ACCENT}%n@%m%f %F{white}%~%f > "
	export PROMPT_ADD
fi

# Set Fastfetch command
case "${SHDISTRO}" in
	Android) FASTFETCH_COMMAND='clear && /data/data/com.termux/files/usr/bin/fastfetch -c /data/data/com.termux/files/home/.pc/fastfetch/android-termux/logo.jsonc && /data/data/com.termux/files/usr/bin/fastfetch -c /data/data/com.termux/files/home/.pc/fastfetch/android-termux/main.jsonc' ;;
	*)       FASTFETCH_COMMAND='clear && fastfetch' ;;
esac

# Do Fastfetch command override if set in environment
[ ! -z "${FASTFETCH_COMMAND_OVERRIDE}" ] && FASTFETCH_COMMAND="${FASTFETCH_COMMAND_OVERRIDE}"

# Export FASTFETCH_COMMAND
export FASTFETCH_COMMAND
unset FASTFETCH_COMMAND_OVERRIDE

# Add (personal configs dir)/bin to PATH
export PATH="${PATH}:$(dirname ${0}:A)/bin"

# Replace ls with lsd if possible
if which 'lsd' > /dev/null; then
	LS_COMMAND='lsd -lha --color=auto'
else
	LS_COMMAND='ls -lha --color=auto'
fi
export LS_COMMAND

# LS aliases
alias ls="${LS_COMMAND}"
alias ll="${LS_COMMAND}"
alias dir="${LS_COMMAND}"
alias lsd="${LS_COMMAND}"
alias l="${LS_COMMAND}"

# Fastfetch and nerdfetch aliases
alias fastfetch="${FASTFETCH_COMMAND}"
alias neofetch="${FASTFETCH_COMMAND}"
alias nerdfetch='clear;nerdfetch'
alias ff="${FASTFETCH_COMMAND}"
alias f="${FASTFETCH_COMMAND}"
alias nf='clear;nerdfetch'

# Clear and exit aliases
alias cls='clear'
alias c='clear;'
alias ex='exit 0'
alias x='exit 0'
alias q='exit 0'
alias wq='exit'

# Sudo and SU aliases
alias s='sudo'
alias ss='sudo su'

# Neovim aliases
alias n='nvim'
alias sn='sudo nvim'
alias vim='nvim'
alias vi='nvim'

# Git aliases
alias g='git'
alias sg='sudo git'
alias gc='git clone --depth=1'
alias sgc='sudo git clone --depth=1'
alias gp='git pull'
alias sgp='sudo git pull'
alias gr='repo'
alias gri='repo init --depth=1'
alias grs="repo sync -j$(nproc --all)"

# update-all and checkupdates-all aliases
alias u='update-all'
alias cu='checkupdates-all'

# Zsh quality of life improvement aliases
alias refresh='cd ~/.pc && git pull && cd ~ && source ~/.zshrc'
alias vizsh='echo "use github you dumbass" && false'

# Distro-specific aliases
case ${SHDISTRO} in
	Debian|Ubuntu|Mint|antiX|Pardus)	# Debian and Debian-based
										alias aptup='sudo apt update && sudo apt upgrade && sudo apt autoremove'
										alias aptin='sudo apt install'
										;;
	Arch|CachyOS)						# Arch and Arch-based
										alias vipm='sudo nvim /etc/pacman.conf'
										if which yay > /dev/null 2> /dev/null; then
											alias pmup='yay -Syu'
											alias pmin='yay -S'
										else
											alias pmup='sudo pacman -Syu'
											alias pmin='sudo pacman -S'
										fi
										;;
	Gentoo)								# Gentoo
										alias etaildl='sudo tail -f /var/log/emerge-fetch.log'
										alias eworldupd='sudo emerge -avuDN --with-bdeps=y @world'
										alias eworldupdp='emerge -pavuDN --with-bdeps=y @world'
										alias viportage='sudo nvim /etc/portage/make.conf'
										;;
	NixOS)								# NixOS
										alias nixrf='sudo nixos-rebuild switch'
										alias nixup='sudo nixos-rebuild --upgrade switch'
										alias nixcl='sudo nix-collect-garbage -d'
										alias vinix='sudo nvim /etc/nixos/configuration.nix'
										alias vinixhw='sudo nvim /etc/nixos/hardware-configuration.nix'
										;;
	Android)							# Termux
										export TX11_LAUNCHER_COMMAND="source $(dirname ${0}:A)/libexec/termux-xfce.sh"
										alias aptup='pkg upgrade && apt autoremove'
										alias aptin='pkg install'
										alias termux-xfce="${TX11_LAUNCHER_COMMAND}"
										alias xfce="${TX11_LAUNCHER_COMMAND}"
										;;
esac
