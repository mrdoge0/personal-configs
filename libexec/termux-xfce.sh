# no shebang, meant to be sourced
# launcher script for termux:x11 xfce desktop
# in source in order to keep the (almost) exact same env as the parent terminal

# Check deps
for __TX11_LAUNCHER_DEP in 'which' 'am' 'dbus-launch' 'dpkg-query' 'getprop' 'pkg' 'termux-x11' 'xfce4-session'; do
  m_print_info "checking for ${__TX11_LAUNCHER_DEP}"
  which ${__TX11_LAUNCHER_DEP} > /dev/null 2> /dev/null || return 1
done
unset __TX11_LAUNCHER_DEP

# Start the Termux X11 app
am start com.termux.x11/.MainActivity || m_print_warn 'Failed to start the Termux X11 app. Please start manually.'

# This script assumes Adreno 642L (Snapdragon 778G+)
# So Immortalis/Mali/PowerVR is WIP for A LONG TIME (since I don't own any MTK/Unisoc/Tensor device :D)
case $(getprop ro.hardware.egl) in
  adreno) # Qualcomm (Adreno)
    # Report that acceleration is usable
    m_print_success 'GPU acceleration most likely is available because this is Snapdragon (w/ an Adreno :D)'

    # Double check that the required packages for GPU acceleration
    m_print_info 'checking if the required packages for adreno acceleration is installed'
    if ! dpkg-query -s mesa-zink vulkan-loader-generic mesa-vulkan-icd-freedreno > /dev/null 2> /dev/null; then
      m_print_warn 'some (or all) packages are missing. installing...'
      pkg install -y mesa-zink vulkan-loader-generic mesa-vulkan-icd-freedreno
    fi
    
    # Actually start
    m_print_info 'Starting...'
    MESA_LOADER_DRIVER_OVERRIDE='zink' GALLIUM_DRIVER='zink' TU_DEBUG='noconform' termux-x11 :0 -xstartup 'dbus-launch --exit-with-session xfce4-session'
    __TX11_LAUNCHER_EX=${?}
    ;;
  *) # Everything else (for now)
    # Report that acceleration is NOT usable
    m_print_warn 'GPU acceleration in ARM Immortalis / ARM Mali / PowerVR is not available with this launcher script. STARTING WITH NO ACCELERATION.'

    # Actually start
    m_print_info 'Starting...'
    termux-x11 :0 -xstartup 'dbus-launch --exit-with-session xfce4-session'
    __TX11_LAUNCHER_EX=${?}
    ;;
  esac

# Exit this way because this is sourced
return ${__TX11_LAUNCHER_EX}
