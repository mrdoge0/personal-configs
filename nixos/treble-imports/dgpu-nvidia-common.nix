##
## HW-SPECIFIC NIXOS CONFIG PART:
## COMMON FOR NOVIDEO dGPUS
##
{
  config,
  lib,
  pkgs,
  ...
}:

{
  # NVIDIA drivers don't quite act well with RC kernels
  boot.kernelPackages = lib.mkForce pkgs.linuxPackages_latest;
  
  # X11/Wayland video driver setting
  services.xserver.videoDrivers = [ "nvidia" ];

  # HW part
  hardware = {
    # NVIDIA common snippet
    nvidia = {
      modesetting.enable = true;
      nvidiaPersistenced = true;
    };

    # NVIDIA Container Toolkit
    nvidia-container-toolkit.enable = true;
  };
}
