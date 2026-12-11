## 
## INHERIT ME
## LITE SYSTEM, GENERIC, TURKISH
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
  ];
}
