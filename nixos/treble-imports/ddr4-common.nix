##
## HW NIXOS CONFIG PART
## MODULES FOR PROPER MEMORY INFO - DDR4
##
{
  config,
  lib,
  pkgs,
  ...
}:

{
  # do black magic
  boot.kernelModules = [ "ee1004" ];
}
