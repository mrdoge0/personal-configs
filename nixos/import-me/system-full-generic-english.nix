## 
## INHERIT ME
## FULL SYSTEM, GENERIC, ENGLISH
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

    # Internal: English locale
    ( toString ./. + "/../locale-english.nix" )
  ];
}
