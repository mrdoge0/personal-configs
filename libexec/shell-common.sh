# no shebang, meant to be sourced
## 
## COMMON STUFF FOR SHELL-BASED STUFF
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

# Function: print info
m_print_info() {
  echo " - ${1}"
}

# Function: print success
m_print_success() {
  echo " + ${1}"
}

# Function: print warning
m_print_warn() {
  echo " ! ${1}"
}

# Function: print a header
m_print_header() {
	VBORDER="$(printf '%*s' "$(( ${#1} + 4 ))" | tr ' ' '#')"
	echo "${VBORDER}"
	echo "# ${1} #"
	echo "${VBORDER}"
	return 0
}

# Function: execute cmd
m_exec_cmd() {
	echo " > ${1}"
	eval ${1}
	EX=${?}
	case ${EX} in
		0)
      echo ' + Success!'
		  echo ''
		  return 0
      ;;
	  *)
	  if [ "${2}" != '--no-notice-if-fail' ] && [ "${2}" != '-N' ]; then
      	m_print_warn "Command '${1}': FAILED (Exit code ${EX})"
	  fi
      if [ "${2}" = '--exit-if-fail' ] || [ "${2}" = '-E' ]; then
		   	exit ${EX}
		  else
			  return ${EX}
		  fi
      ;;
  esac
}
