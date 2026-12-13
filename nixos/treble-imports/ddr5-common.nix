##
## HW NIXOS CONFIG PART
## MODULES FOR PROPER MEMORY INFO - DDR5
##
{
  config,
  lib,
  pkgs,
  ...
}:

{
  # do black magic
  boot.kernelModules = [ "spd5118" ];
}
