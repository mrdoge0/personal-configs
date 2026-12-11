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
    # Internal: main
    ( toString ./. + "/../main.nix" )

    # Internal: main plus
    ( toString ./. + "/../main-plus.nix" )

    # Internal: Turkish locale
    ( toString ./. + "/../locale-turkish.nix" )

    # Internal: Treble for Shitbox
    ( toString ./. + "/../treble-shitbox.nix" )
  ];
}
