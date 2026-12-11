##
## MORE NIXOS CONFIG FOR HIGHER-END SYSTEMS
##
{
  config,
  lib,
  pkgs,
  ...
}:

# Fetch more external stuff
let
  # Hyper Simple Flakes Collection
  hypersimple-flakes-collection = builtins.getFlake "path:${toString ./.}/..";
in

{
  # Imports
  imports = [
    # Flake: Hyper Simple Flakes Collection
    #   (a collection of vibecoded flakes)
    hypersimple-flakes-collection.nixosModules.default
  ];

  # Services
  services = {
    # Guest rule for SSH
    openssh.settings.DenyUsers = [ "Guest" ];

    # LACT
    lact.enable = true;

    # Ollama
    ollama = {
      # Main config
      # services.ollama.package is expected from the dGPU Treble snippets
      enable = true;
      syncModels = true;
      user = "ollama";
      group = "ollama";

      # Models to use
      loadModels = [
        # GPT-OSS (20B since I can't afford WS GPUs :D)
        "gpt-oss:20b"
      ];
    };
  };

  # Programs
  programs = {
    # Steam
    steam = {
      enable = true;
      extest.enable = true;
      extraCompatPackages = [ pkgs.proton-ge-bin ];
      protontricks.enable = true;
    };

    # virt-manager
    virt-manager.enable = true;

    # OBS Studio
    obs-studio = {
      enable = true;
      plugins = with pkgs.obs-studio-plugins; [
        wlrobs
        obs-vaapi
      ];
    };

    # Legacy Launcher (my favorite pirated Minecraft launcher)
    legacy-launcher = {
      enable = true;
      javaPackage = pkgs.temurin-jre-bin-25;
    };
  };

  # Virtualization and containerization
  virtualisation = {
    # Libvirt
    libvirtd = {
      enable = true;
      dbus.enable = true;
      qemu = {
        swtpm.enable = true;
        vhostUserPackages = [ pkgs.virtiofsd ];
      };
    };

    # Spice USB Redirection
    spiceUSBRedirection.enable = true;

    # Docker
    docker.enable = true;
  };

  # Users
  users.users = {
    # Kasane Teto
    Teto = {
      # Add to the Docker and QEMU related groups
      extraGroups = [ "docker" "kvm" "libvirtd" "ollama" ];

      # A few more packages for Teto
      packages = with pkgs; [
        # Epic Games (both popular launchers)
        epic-games-launcher
        heroic

        # Distrobox
        boxbuddy
        distrobox

        # AI Slop
        alpaca
        upscayl

        # Kdenlive
        kdePackages.kdenlive
      ];
    };

    # Guest (the arbitrary user account w/ the minimum privileges)
    Guest = {
      # Main config
      isNormalUser = true;
      uid = 1001;
      extraGroups = [ "AllRealUsers" "video" "render" ];
      home = "/home/Guest";

      # OPSEC level: non-existent (/s)
      password = "1234";
    };
  };

  # More packages for everybody
  environment.systemPackages = with pkgs; [
    # MangoHud
    ( mangohud.overrideAttrs ( old: { patches = (old.patches or [ ]) ++ [ ( pkgs.fetchpatch {
      url = "https://raw.githubusercontent.com/mrdoge0/personal-configs/refs/heads/main/gentoo/patches/games-util/mangohud/mangohud-0.8.4-ram_text-vram_text.patch";
      hash = "sha256-4fVzyc+VaWH3NvistZPP5UsetSth2RbIn2pkr25QuA0=";
    } ) ]; } ) )

    # UMU Launcher (it's a depepndency of LarpCity)
    umu-launcher
  ];
}
