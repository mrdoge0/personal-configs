## 
## INHERIT ME
## FULL SYSTEM, FOR MY MAIN DESKTOP, TURKISH
## (the one I'll actually use :D)
## 
{
  config,
  lib,
  pkgs,
  ...
}:

{
  # IMPORTS
  imports = [
    # Internal: generic turkish target
    ( toString ./. + "/system-full-generic-turkish.nix" )

    # Internal: Treble for Shitbox
    ( toString ./. + "/../treble-shitbox.nix" )
  ];
}
