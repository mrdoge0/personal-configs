##
## HW-SPECIFIC NIXOS CONFIG PART:
## NVIDIA TURING (GTX 1600 / RTX 2000) AND NEWER dGPUS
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
    branch = "latest";
    open = true;
  };
}
