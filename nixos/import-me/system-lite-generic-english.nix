## 
## INHERIT ME
## LITE SYSTEM, GENERIC, ENGLISH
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

    # Internal: English locale
    ( toString ./. + "/../locale-english.nix" )
  ];
}
