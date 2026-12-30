## 
## SYSTEM PROFILE DROP-IN
## 

# Insert "~/.local/bin" to PATH
export PATH="${PATH}:${HOME}/.local/bin"

# If there is a bulk HDD, then insert the shortcuts of apps and pirated games installed there
[ -d '/HDD/Shortcuts' ] && export XDG_DATA_DIRS="${XDG_DATA_DIRS}:/HDD/Shortcuts"

# The no-NixOS corner
# These variables are either;
#   A) already set up declaratively in my NixOS config
#   B) breaks down with a NixOS environment
if [ ! -f '/etc/NIXOS' ]; then
  # Use Qt6ct (already declaratively set up in NixOS)
  export QT_QPA_PLATFORMTHEME='qt6ct'
  
  # Auto-daemonize the CPU-X (already declaratively set up in NixOS)
  export CPUX_ARGS='-d'
fi
