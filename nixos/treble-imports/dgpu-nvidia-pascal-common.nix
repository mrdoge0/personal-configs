##
## HW-SPECIFIC NIXOS CONFIG PART:
## NVIDIA MAXWELL (GTX 900) / PASCAL (GTX 1000) dGPUS
##
{
  config,
  lib,
  pkgs,
  ...
}:

{
  # Import common
  imports = [ ( toString ./. + "/dgpu-nvidia-common.nix" ) ];

  # Black magic
  hardware.nvidia = {
    package = config.boot.kernelPackages.nvidiaPackages.legacy_580;
    open = lib.mkForce false;
  };
}
