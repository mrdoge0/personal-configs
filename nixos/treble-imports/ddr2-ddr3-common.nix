##
## HW NIXOS CONFIG PART
## MODULES FOR PROPER MEMORY INFO - DDR2/DDR3
##
{
  config,
  lib,
  pkgs,
  ...
}:

{
  # do black magic
  boot.kernelModules = [ "at24" ];
}
