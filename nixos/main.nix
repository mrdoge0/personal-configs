##
## MAIN NIXOS CONFIG
##
{
  config,
  lib,
  pkgs,
  ...
}:

# Fetch external stuff
let

  ## NixOS config extensions

  # Fetch nix-flatpak
  nix-flatpak = builtins.fetchGit {
    url = "https://github.com/gmodena/nix-flatpak";
    ref = "main";
  };

  # Fetch Home Manager
  home-manager = builtins.fetchGit {
    url = "https://github.com/nix-community/home-manager";
    ref = "master";
  };


  ## Packages of older NixOS versions

  # Fetch NixOS 23.05
  pkgs2305 = import (
    builtins.fetchTarball "https://github.com/NixOS/nixpkgs/archive/nixos-23.05.tar.gz"
  ) { };

  # Fetch NixOS 26.05
  pkgs2605 = import (
    builtins.fetchTarball "https://github.com/NixOS/nixpkgs/archive/nixos-26.05.tar.gz"
  ) { };


  ## Raw Git repositories

  # Fetch KvLibadwaita
  kvlibadwaita = builtins.fetchGit {
    url = "https://github.com/GabePoel/KvLibadwaita";
    ref = "main";
  };


  ## Flakes

  # Fetch the MangoBar HM Flake
  mangobar = builtins.getFlake "github:mangowm/mangobar/main";

  # Fetch the home-git-clone HM Flake
  home-git-clone = builtins.getFlake "github:rytswd/home-git-clone/main";
in

{
  # Imports
  imports = [
    # External: nix-flatpak
    "${nix-flatpak}/modules/nixos.nix"

    # External: Home Manager
    (import "${home-manager}/nixos")
  ];

  # Core Nix PM config
  system = {
    # Declaratively set the channel to NixOS Unstable
    autoUpgrade.channel = "https://channels.nixos.org/nixos-unstable";

    # It's okay to have the stateVersion as the latest stable (26.11) rather than the version that unstable is currently the beta of (27.05)
    # Although I will set stateVersion to 27.05
    stateVersion = "27.05";
  };
  nixpkgs = {
    config = {
      # Proprietary packages are a good idea because I'm not a femboy yet (though I'm on the path :D)
      allowUnfree = true;

      # For some reason unstable won't build anymore w/o this
      problems.handlers."gtk+".broken = "warn";
    };

    overlays = [
      (final: prev: {
        proton-vpn = prev.proton-vpn.overrideAttrs (old: {
          nativeBuildInputs = builtins.filter (n: n.name != "python-metadata-check-hook")
            old.nativeBuildInputs;
        });
      })
      (final: prev: {
        edl = prev.edl.overrideAttrs (old: {
          nativeBuildInputs = builtins.filter (n: n.name != "python-metadata-check-hook")
            old.nativeBuildInputs;
        });
      })
];
  };
  nix = {
    # Auto grabage collect is a good idea when your system drive is only 256GB
    gc.automatic = true;

    settings = {
      # Again, auto garbage collection is a good idea
      # (my updater script will garbage collect before a rebuild, so there always will be only the last two generations installed anyways)
      auto-optimise-store = true;

      # Enable flakes (no I do not use the "nix" command)
      experimental-features = [ "flakes" ];
    };
  };

  # Kernel and boot
  boot = {
    # Use the latest RC kernel
    kernelPackages = pkgs.linuxPackages_testing;

    # Kernel parameters (common)
    kernelParams = [
      "ignore_loglevel"
      "earlyprintk"
      "threadirqs"
    ];
  };

  # Networking
  networking = {
    # NetworkManager
    networkmanager = {
      enable = true;
      dns = "none";
    };

    # Override the DNS (since i want privacy in my dns, plus internet freedom sucks here in turkey)
    nameservers = [
      "9.9.9.9"          # Quad9 (IPv4 Primary)
      "2620:fe::fe"      # Quad9 (IPv6 Primary)
      "149.112.112.112"  # Quad9 (IPv4 Secondary)
      "2620:fe::9"       # Quad9 (IPv6 Secondary)
    ];
  };

  # HW
  hardware = {
    # Enable redist FW
    enableRedistributableFirmware = true;

    # Common Mesa snippet
    graphics = { enable = true; enable32Bit = true; };
  };

  # Enable ZRAM
  zramSwap.enable = true;

  # Language time (common)
  console.useXkbConfig = true;
  i18n.extraLocales = [ "en_US.UTF-8/UTF-8" ];

  # Go full nuclear about documentation
  # (excl. man pages; they can stay)
  documentation = {
    enable = false;
    doc.enable = false;
    dev.enable = false;
    man = {
      enable = true;
      cache.enable = false;
      mandoc.enable = false;
      man-db.enable = false;
    };
    info.enable = false;
    nixos.enable = false;
  };

  # Services
  services = {
    # X11/Wayland
    xserver = {
      # obvious
      enable = true;

      # do not install xterm, nobody likes xterm
      excludePackages = [ pkgs.xterm ];

      # RetroArch (weirdly, this is how you declare RetroArch in NixOS)
      desktopManager.retroarch = {
        enable = true;
        package = (pkgs.retroarch.withCores (cores: with cores; [
          # Nintendo DS (melonDS)
          melonds

          # Nintendo GameCube / Wii (Dolphin)
          dolphin

          # SEGA Genesis (Genesis Plus GX)
          genesis-plus-gx

          # Nintendo Entertainment System / Famicom (Nestopia)
          nestopia

          # SONY PS (PCSX Rearmed)
          pcsx_rearmed

          # SONY PS 2 (PCSX2)
          pcsx2

          # SONY PSP (PPSSPP)
          ppsspp

          # Nintendo Game Boy (Sameboy)
          sameboy

          # Nintendo SNES (SNES9x)
          snes9x

          # Nintendo Game Boy Advance (mGBA)
          mgba
        ]));
      };
    };

    # GVFS and udisks2
    gvfs.enable = true;
    udisks2.enable = true;

    # CUPS
    printing.enable = true;

    # OpenSSH
    openssh = {
      enable = true;
      settings = {
        PermitRootLogin = "no";
        AllowUsers = [ "Teto" ];
      };
    };

    # SDDM
    displayManager.sddm = {
      enable = true;
      wayland = {
        enable = true;
        compositor = "kwin";
      };
      extraPackages = with pkgs; [
        catppuccin-sddm
        bibata-cursors
      ];
      theme = "catppuccin-mocha-mauve";
      settings.Theme = {
        CursorTheme = "Bibata-Modern-Classic";
        CursorSize = 36;
      };
    };

    # Pipewire
    pipewire = {
      enable = true;
      wireplumber.enable = true;
      audio.enable = true;
      pulse.enable = true;
      alsa = {
        enable = true;
        support32Bit = true;
      };
    };

    # F(l)atpak
    flatpak = {
      # Enable it
      enable = true;

      # Overrides
      overrides.settings = {
        # Global
        global = {
          # Environment in order to fix theming
          Environment = {
            GTK_APPLICATION_PREFER_DARK_THEME = "1";
          };
        };
      };

      # Remotes (nix-flatpak)
      remotes = lib.mkOptionDefault [
        # Flathub Beta
        {
          name = "flathub-beta";
          location = "https://flathub.org/beta-repo/flathub-beta.flatpakrepo";
        }

        # Flatpark
        {
          name = "flatpark";
          location = "https://dl.flatpark.org/flatpark.flatpakrepo";
        }
      ];

      # Explicitly installed packages (nix-flatpak)
      packages = [
        # Flatseal (permission manager)
        {
          appId = "com.github.tchx84.Flatseal";
          origin = "flathub";
        }

        # Metrolist (YTM client)
        {
          appId = "com.metrolist.desktop";
          origin = "flatpark";
        }

        # FDM (torrent client and IDM alternative)
        {
          appId = "org.freedownloadmanager.Manager";
          origin = "flathub";
        }

        # Gauge (unit converter)
        {
          appId = "io.github.josephmawa.Gauge";
          origin = "flathub";
        }

        # Pardus Pen (on-screen pen)
        {
          appId = "tr.org.pardus.pen";
          origin = "flathub";
        }

        # Nucleus (periodic table app)
        {
          appId = "page.codeberg.lo_vely.Nucleus";
          origin = "flathub";
        }
      ];
    };

    # GNOME stuff
    gnome = {
      # GNOME Keyring
      gnome-keyring.enable = true;

      # Sushi image viewer library
      sushi.enable = true;
    };

    # Ananicy-CPP
    ananicy = {
      enable = true;
      package = pkgs.ananicy-cpp;
      rulesProvider = pkgs.ananicy-rules-cachyos;
    };

    # Syncthing
    syncthing = {
      enable = true;
      user = "Teto";
      dataDir = "/home/Teto/Syncthing";
    };
  };

  # Programs
  programs = {
    # SUID wrappers
    mtr.enable = true;
    gnupg.agent = {
      enable = true;
      enableSSHSupport = true;
    };

    # ZSH
    zsh = {
      enable = true;
      ohMyZsh.enable = true;
      enableCompletion = true;
      syntaxHighlighting.enable = true;
      autosuggestions.enable = true;
    };

    # Java
    java = {
      enable = true;
      package = pkgs.temurin-bin-27;
    };

    # Neovim
    neovim = {
      enable = true;
      defaultEditor = true;
      viAlias = true;
      vimAlias = true;
      withPython3 = true;
    };

    # MangoWM
    mango.enable = true;

    # Nautilus open any terminal
    nautilus-open-any-terminal = {
      enable = true;
      terminal = "kitty";
    };

    # Config for Chromium-based browsers
    chromium = {
      # Main config
      enable = true;

      # Let's declare the essential settings
      extraOpts = {
        # Thanks, I use a dedicated password manager
        "PasswordManagerEnabled" = false;

        # Spell check
        "SpellcheckEnabled" = true;
        "SpellcheckLanguage" = [
          "tr"
          "en-US"
        ];

        # PWAs
        "WebAppInstallForceList" = [
          # YouTube
          {
            "custom_name" = "YouTube";
            "create_desktop_shortcut" = true;
            "default_launch_container" = "window";
            "url" = "https://www.youtube.com";
          }
        ];
      };

      # Sure, let's declare my essential extensions
      extensions = [
        "ddkjiahejlhfcafbddmgiahcphecmpfh" # uBO Lite (can't live at all w/o normal uBO on Firefox-based and uBO Lite on Chromium-based :D)
        "gebbhagfogifgggkldgodflihgfeippi" # Return YT Dislike
        "mnjggcdmjocbbbhaepdhchncahnbgone" # SponsorBlock for YT
        "iplffkdpngmdjhlpjmppncnlhomiipha" # Unpaywall
        "ghmbeldphafepmbegfdlkpapadhbakde" # Proton Pass
        "eimadpbcbfnmbkopoojfekhnkhdbieeh" # Dark Reader
        "cpbiigflocpkmbclhjndgfalelmegokd" # Random YT no dubbing extension
        "fgmjlmbojbkmdpofahffgcpkhkngfpef" # Startpage
        "cofdbpoegempjloogbagkncekinflcnj" # DeepL
        "idebbjnfdpekgfagdggfangcgpeadllj" # SlopMute
      ];
    };

    # Git
    git = {
      enable = true;
      lfs.enable = true;
    };

    # VS Code
    vscode = {
      enable = true;

      # it's a nice idea to declare all your essential vscode extensions beforehand
      extensions = with pkgs.vscode-extensions; [
        ms-python.python           # Python
        zainchen.json              # JSON
        ms-pyright.pyright         # Pyright (Python Linter)
        redhat.java                # Java
        redhat.vscode-xml          # XML
        redhat.vscode-yaml         # YAML
        ms-dotnettools.csharp      # C#
        github.github-vscode-theme # GitHub Color Theme
        ms-vscode.cpptools         # C/C++
      ];
    };

    # Wireshark
    wireshark = {
      enable = true;
      usbmon.enable = true;
      package = pkgs.wireshark;
    };

    # KDE Connect
    kdeconnect.enable = true;

    # GNOME Disks
    gnome-disks.enable = true;

    # LocalSend
    localsend.enable = true;

    # ONLYOFFICE Desktop Editors
    onlyoffice.enable = true;

    # Nix LD
    nix-ld = {
      enable = true;
      libraries = with pkgs; [
        # Standards
        stdenv.cc.cc.lib
        gtk3
        pango
        atk
        cairo
        gdk-pixbuf
        glib
        gobject-introspection
        mpv
        libepoxy
        fontconfig
        gnutls
        libxcb
        libxcb-util
        libxcb-wm
        libxcb-image
        libxcb-render-util
        libxcb-errors
        libxcb-cursor
        icu

        # Codecs are fun
        sndio
        libcdio-paranoia
        libvdpau
        libcaca
        lame
        twolame
        libopus
        speex
        pkgs2305.libtheora
        libvorbis
        wavpack
        xvidcore
        snappy
        openjpeg
        openjph
        zvbi
        libuchardet
        game-music-emu
        libopenmpt
        chromaprint
        libbs2b
        lilv
        soxr
        pkgs2605.libdvdnav_4_2_1
        libraw1394
        libavc1394
        libiec61883
        openal
        libass
        zeromq
        vid-stab
        libssh
        vulkan-loader
        vulkan-headers
        vulkan-validation-layers
        libjpeg_turbo
        gsm
        libpulseaudio

        # In order to make Fernus ZKitapX run
        libarchive
        alsa-lib
        libglvnd
        egl-wayland
        egl-gbm
        egl-x11
        eglexternalplatform
        libgbm
        libva
        libxscrnsaver
        pkgs2305.rubberband
        pkgs2305.libbluray
        libdrm
        libxv
        samba
        lua5_2
        lcms2
        libxxf86vm
        libxxf86dga
        libxxf86misc
        libwebp
        librsvg
        shine
        libgcrypt
        flite
        numactl
        libjack2
        libusb1
      ];
    };
  };

  # Fonts
  fonts.packages = with pkgs; [
    # Microslop Core Fonts (for office prorams)
    corefonts

    # Nerd fonts (NF variants of Fire Code and Geist Mono)
    nerd-fonts.fira-code
    nerd-fonts.geist-mono

    # Adwaita Sans and Geist
    adwaita-fonts
    geist-font
  ];

  # Secret Services
  security = {
    # Polkit
    polkit = {
      enable = true;
      enablePkexecWrapper = true;
      extraConfig = ''
        polkit.addRule(function (action, subject) {
          if (subject.isInGroup("users") && [
            "org.freedesktop.login1.reboot",
            "org.freedesktop.login1.reboot-multiple-sessions",
            "org.freedesktop.login1.power-off",
            "org.freedesktop.login1.power-off-multiple-sessions",
          ].indexOf(action.id) !== -1) {
            return polkit.Result.YES;
          }
          if (action.id == "io.github.thetumultuousunicornofdarkness.cpu-x-daemon" && subject.isInGroup("wheel")) {
            return polkit.Result.YES;
          }
        });
      '';
    };

    # RTKit (useful for PipeWire)
    rtkit.enable = true;

    # PAM (custom rules)
    pam.services = {
      # Fix swaylock-plugin's password mechanism being borked
      swaylock-plugin.text = ''
        auth include login
      '';
    };
  };

  # Qt5/6 stuff
  qt = {
    enable = true;
    platformTheme = "qt5ct";
  };

  # XDG Portal
  xdg.portal = {
    # Obvious
    enable = true;

    # I mean, Mango IS wlroots-based
    wlr = {
      # Obvious again
      enable = true;

      # Fix screencast on OBS and Discord
      settings.screencast = {
        chooser_type = "simple";
        chooser_cmd = "${pkgs.slurp}/bin/slurp -f %o -or";
      };
    };

    # Other supported portals (useful AF for flatpak)
    extraPortals = with pkgs; [
      xdg-desktop-portal-gtk
      xdg-desktop-portal-generic
    ];
  };

  # Systemd extra config
  systemd = {
    # Actually use the Polkit agent
    user.services.polkit-gnome-authentication-agent-1 = {
      description = "polkit-gnome-authentication-agent-1";
      wantedBy = [ "graphical-session.target" ];
      wants = [ "graphical-session.target" ];
      after = [ "graphical-session.target" ];
      serviceConfig = {
        Type = "simple";
        ExecStart = "${pkgs.polkit_gnome}/libexec/polkit-gnome-authentication-agent-1";
        Restart = "on-failure";
        RestartSec = 1;
        TimeoutStopSec = 10;
      };
    };
  };

  # Virtualization and containerization
  virtualisation = {
    # Waydroid
    waydroid = {
      enable = true;
      package = pkgs.waydroid-nftables;
    };
  };
  

  # Home Manager configuration
  home-manager = {
    # Config for my user
    users.Teto = { config, ... }: {
      # HM Imports
      imports = [
        # Flake: MangoBar
        mangobar.homeManagerModules.default

        # Flake: home-git-clone
        home-git-clone.homeManagerModules.default
      ];

      # Core HM config
      home = {
        # Actually core HM config
        stateVersion = "27.05";
        homeDirectory = "/home/Teto";
        username = "Teto";

        # Set up home-git-clone to declaratively set up my dotfile repo to "~/.pc"
        gitClone.".pc".url = "https://github.com/mrdoge0/personal-configs";

        # Required dotfile symlinks from the repo and dumb terminals
        file = {
          # Symlink time
          ".config/fastfetch".source                 = config.lib.file.mkOutOfStoreSymlink "/home/Teto/.pc/fastfetch/nixos-mangowm";
          ".config/kitty".source                     = config.lib.file.mkOutOfStoreSymlink "/home/Teto/.pc/kitty";
          ".config/mango".source                     = config.lib.file.mkOutOfStoreSymlink "/home/Teto/.pc/mango";
          ".config/mangobar".source                  = config.lib.file.mkOutOfStoreSymlink "/home/Teto/.pc/mangobar";
          ".config/MangoHud/MangoHud.conf".source    = config.lib.file.mkOutOfStoreSymlink "/home/Teto/.pc/MangoHud.conf";
          ".config/rofi".source                      = config.lib.file.mkOutOfStoreSymlink "/home/Teto/.pc/rofi";
          ".config/swaync".source                    = config.lib.file.mkOutOfStoreSymlink "/home/Teto/.pc/swaync";
          ".config/Kvantum/Colors".source            = "${kvlibadwaita}/src/Colors";
          ".config/Kvantum/KvLibadwaita".source      = "${kvlibadwaita}/src/KvLibadwaita";

          # Dumb terminal time
          ".zshrc".text = ''
            source /home/Teto/.pc/zshrc.sh
            clear
            fastfetch
          '';
          ".profile".text = ''
            source /home/Teto/.nix-profile/etc/profile.d/hm-session-vars.sh
            source /home/Teto/.pc/profile.d/personal-configs-profile.sh
          '';
          ".zprofile".text = ''
            source /home/Teto/.profile
          '';
          ".config/gtk-3.0/settings.ini".text = ''
            [Settings]
            gtk-theme-name=adw-gtk3-dark
            gtk-icon-theme-name=MoreWaita
            gtk-application-prefer-dark-theme=true
            gtk-font-name=Geist 11
            gtk-cursor-theme-name=Bibata-Modern-Classic
            gtk-cursor-theme-size=36
          '';
          ".config/gtk-4.0/settings.ini".text = ''
            [Settings]
            gtk-theme-name=adw-gtk3-dark
            gtk-icon-theme-name=MoreWaita
            gtk-application-prefer-dark-theme=true
            gtk-font-name=Geist 11
            gtk-cursor-theme-name=Bibata-Modern-Classic
            gtk-cursor-theme-size=36
          '';
          ".config/Kvantum/kvantum.kvconfig".text = ''
            [General]
            theme=KvLibadwaitaDark
          '';
          ".config/qt6ct/qt6ct.conf".text = ''
            [Appearance]
            color_scheme_path=/home/Teto/.config/qt6ct/style-colors.conf
            custom_palette=true
            icon_theme=MoreWaita
            standard_dialogs=default
            style=kvantum-dark
            
            [Fonts]
            fixed="GeistMono Nerd Font,11,-1,5,400,0,0,0,0,0,0,0,0,0,0,1,Regular,0,0"
            general="Geist,11,-1,5,400,0,0,0,0,0,0,0,0,0,0,1,Regular,0,0"
            
            [Interface]
            activate_item_on_single_click=1
            buttonbox_layout=0
            cursor_flash_time=1000
            dialog_buttons_have_icons=1
            double_click_interval=400
            gui_effects=@Invalid()
            keyboard_scheme=2
            menus_have_icons=true
            show_shortcuts_in_context_menus=true
            stylesheets=@Invalid()
            toolbutton_style=4
            underline_shortcut=1
            wheel_scroll_lines=3
            
            [SettingsWindow]
            geometry=@ByteArray(\x1\xd9\xd0\xcb\0\x3\0\0\0\0\0\0\0\0\0\0\0\0\x4\x14\0\0\x3\xf8\0\0\0\0\0\0\0\0\0\0\x4\x14\0\0\x3\xf8\0\0\0\0\0\0\0\0\a\x80\0\0\0\0\0\0\0\0\0\0\x4\x14\0\0\x3\xf8)
            
            [Troubleshooting]
            force_raster_widgets=1
            ignored_applications=@Invalid()
          '';
          ".config/qt6ct/style-colors.conf".text = ''
            [ColorScheme]
            active_colors=#ffdfdfdf, #ff4d4d4d, #ff535353, #ff474747, #ff282828, #ff323232, #ffdfdfdf, #ffffffff, #ffdfdfdf, #ff2c2c2c, #ff2c2c2c, #ff000000, #ff3584e4, #ffffffff, #ff0057ae, #ffe040fb, #ff2e2e2e, #ff000000, #ff000000, #ffefefef, #80dfdfdf, #ff308cc6
            disabled_colors=#ff696969, #ff4d4d4d, #ff535353, #ff474747, #ff282828, #ff323232, #ff696969, #ffffffff, #ff696969, #ff2c2c2c, #ff2c2c2c, #ff000000, #ff3584e4, #66ffffff, #ff0057ae, #ffe040fb, #ff2e2e2e, #ff000000, #ff000000, #ffefefef, #80dfdfdf, #ff919191
            inactive_colors=#ffdfdfdf, #ff4d4d4d, #ff535353, #ff474747, #ff282828, #ff323232, #ffdfdfdf, #ffffffff, #ffdfdfdf, #ff2c2c2c, #ff2c2c2c, #ff000000, #ff3584e4, #ffffffff, #ff0057ae, #ffe040fb, #ff2e2e2e, #ff000000, #ff000000, #ffefefef, #80dfdfdf, #ff308cc6
          '';
          ".config/qt5ct/qt5ct.conf".text = ''
            [Appearance]
            color_scheme_path=/home/Teto/.config/qt5ct/style-colors.conf
            custom_palette=true
            icon_theme=MoreWaita
            standard_dialogs=default
            style=kvantum-dark
            
            [Fonts]
            fixed="GeistMono Nerd Font,11,-1,5,50,0,0,0,0,0,Regular"
            general="Geist,11,-1,5,50,0,0,0,0,0,Regular"
            
            [Interface]
            activate_item_on_single_click=1
            buttonbox_layout=0
            cursor_flash_time=1000
            dialog_buttons_have_icons=1
            double_click_interval=400
            gui_effects=@Invalid()
            keyboard_scheme=2
            menus_have_icons=true
            show_shortcuts_in_context_menus=true
            stylesheets=@Invalid()
            toolbutton_style=4
            underline_shortcut=1
            wheel_scroll_lines=3
            
            [SettingsWindow]
            geometry=@ByteArray(\x1\xd9\xd0\xcb\0\x3\0\0\0\0\0\0\0\0\0\0\0\0\x4\x14\0\0\x3\xf8\0\0\0\0\0\0\0\0\0\0\x4\x14\0\0\x3\xf8\0\0\0\0\0\0\0\0\a\x80\0\0\0\0\0\0\0\0\0\0\x4\x14\0\0\x3\xf8)
            
            [Troubleshooting]
            force_raster_widgets=1
            ignored_applications=@Invalid()
          '';
          ".config/qt5ct/style-colors.conf".text = ''
            [ColorScheme]
            active_colors=#ffdfdfdf, #ff4d4d4d, #ff535353, #ff474747, #ff282828, #ff323232, #ffdfdfdf, #ffffffff, #ffdfdfdf, #ff2c2c2c, #ff2c2c2c, #ff000000, #ff3584e4, #ffffffff, #ff0057ae, #ffe040fb, #ff2e2e2e, #ffffffff, #ff000000, #ffefefef, #80dfdfdf
            disabled_colors=#ff696969, #ff4d4d4d, #ff535353, #ff474747, #ff282828, #ff323232, #ff696969, #ffffffff, #ff696969, #ff2c2c2c, #ff2c2c2c, #ff000000, #ff3584e4, #66ffffff, #ff0057ae, #ffe040fb, #ff2e2e2e, #ffffffff, #ff000000, #ffefefef, #80dfdfdf
            inactive_colors=#ffdfdfdf, #ff4d4d4d, #ff535353, #ff474747, #ff282828, #ff323232, #ffdfdfdf, #ffffffff, #ffdfdfdf, #ff2c2c2c, #ff2c2c2c, #ff000000, #ff3584e4, #ffffffff, #ff0057ae, #ffe040fb, #ff2e2e2e, #ffffffff, #ff000000, #ffefefef, #80dfdfdf
          '';
        };
      };

      # Explicitly set-up dconf options
      dconf.settings = {
        # Declaratively set up the theming-related dconf vars
        "org/gnome/desktop/interface" = {
          color-scheme        = "prefer-dark";
          gtk-theme           = "adw-gtk3-dark";
          icon-theme          = "MoreWaita";
          font-name           = "Geist 11";
          monospace-font-name = "GeistMono Nerd Font 11";
          cursor-theme        = "Bibata-Modern-Classic";
          cursor-size         = "36";
        };
      };

      # Services
      services = {
        # MangoBar
        mangobar.enable = true;
      };

      # Programs
      programs = {
        # LibreWolf
        librewolf = {
          # Use LibreWolf config from HM
          enable = true;

          # Languages
          languagePacks = [ "tr" "en-US" ];

          # Main settings
          settings = {
            "webgl.disabled" = false;
            "privacy.resistFingerprinting" = false;
            "privacy.clearOnShutdown.history" = false;
            "privacy.clearOnShutdown.cookies" = false;
            "network.cookie.lifetimePolicy" = 0;
          };

          # Policies
          policies = {
            # Extensions to install
            ExtensionSettings = {
              # uBlock Origin
              "uBlock0@raymondhill.net" = {
                install_url = "https://addons.mozilla.org/firefox/downloads/latest/ublock-origin/latest.xpi";
                installation_mode = "force_installed";
                private_browsing = true;
              };

              # Return YT Dislike
              "{762f9885-5a13-4abd-9c77-433dcd38b8fd}" = {
                install_url = "https://addons.mozilla.org/firefox/downloads/latest/return-youtube-dislikes/latest.xpi";
                installation_mode = "force_installed";
                private_browsing = true;
              };

              # SponsorBlock for YT
              "sponsorBlocker@ajay.app" = {
                install_url = "https://addons.mozilla.org/firefox/downloads/latest/sponsorblock/latest.xpi";
                installation_mode = "force_installed";
                private_browsing = true;
              };

              # Unpaywall
              "{f209234a-76f0-4735-9920-eb62507a54cd}" = {
                install_url = "https://addons.mozilla.org/firefox/downloads/latest/unpaywall/latest.xpi";
                installation_mode = "force_installed";
                private_browsing = true;
              };

              # Dark Reader
              "addon@darkreader.org" = {
                install_url = "https://addons.mozilla.org/firefox/downloads/latest/darkreader/latest.xpi";
                installation_mode = "force_installed";
                private_browsing = true;
              };

              # YT Auto Dub Disabler
              "yt-autodub-disabler@public-release" = {
                install_url = "https://addons.mozilla.org/firefox/downloads/latest/youtube-auto-dub-disabler/latest.xpi";
                installation_mode = "force_installed";
                private_browsing = true;
              };

              # Startpage
              "{20fc2e06-e3e4-4b2b-812b-ab431220cada}" = {
                install_url = "https://addons.mozilla.org/firefox/downloads/latest/startpage-private-search/latest.xpi";
                installation_mode = "force_installed";
              };

              # SlopMute for YT
              "slopmute@slopmute.com" = {
                install_url = "https://addons.mozilla.org/firefox/downloads/latest/slopmute-ai-slop-blocker/latest.xpi";
                installation_mode = "force_installed";
              };

              # Proton Pass
              "78272b6fa58f4a1abaac99321d503a20@proton.me" = {
                install_url = "https://addons.mozilla.org/firefox/downloads/latest/proton-pass/latest.xpi";
                installation_mode = "force_installed";
              };

              # Firefox Color
              "FirefoxColor@mozilla.com" = {
                install_url = "https://addons.mozilla.org/firefox/downloads/latest/firefox-color/latest.xpi";
                installation_mode = "force_installed";
              };
            };
          };
        };
      };
    };
  };

  # Users and groups
  users = {
    # Teto (my main user)
    users.Teto = {
      # Main user config
      isNormalUser = true;
      isSystemUser = lib.mkForce false;
      uid = 1000;
      description = "Kasane Teto SV1";
      home = "/home/Teto";
      shell = pkgs.zsh;

      # Groups
      extraGroups = [
        "Teto"
        "AllRealUsers"
        "wheel"
        "video"
        "render"
        "networkmanager"
        "wireshark"
        "input"
        "adbusers"
      ];

      # Packages that I don't want Guest to have
      packages = with pkgs; [
        # Terminal programs
        binutils
        dmidecode
        mesa-demos
        nerdfetch
        nixfmt
        iotop
        pciutils
        psmisc
        usbutils
        vulkan-tools
        xwininfo
        yt-dlp

        # FS progs
        btrfs-progs
        dosfstools
        e2fsprogs
        erofs-utils

        # Browsers
        librewolf
        tor-browser

        # Obsidian
        obsidian

        # Gaming time (but not that intensive)
        supertuxkart

        # Telegram and WhatsCrapp clients
        karere
        materialgram

        # GeoGebra
        geogebra6

        # VPN
        proton-vpn

        # Development
        android-studio
        android-tools
        edl
        github-cli
        heimdall
        scrcpy

        # System info tools
        cpu-x
        furmark
        hardinfo2
        kdiskmark
        waycheck

        # Productive programs
        gimp-with-plugins
        krita

        # Discord
        discord

        # scrcpy
        scrcpy
      ];
    };

    # Groups
    groups = {
      # All real users
      AllRealUsers.gid = 9000;

      # Teto (for compatibility of the HDD's permissions between conventional distros and NixOS)
      Teto.gid = 1000;
    };
  };

  # Environment
  environment = {
    # Extra session vars
    sessionVariables = rec {
      CPUX_ARGS = "-d";
    };

    # Misc system packages
    systemPackages = with pkgs; [
      # Core GUI/XDG plugins
      glib
      polkit_gnome
      xdg-user-dirs

      # Terminal programs
      curl
      fastfetch
      lsd
      openssl
      python3
      rar
      unrar
      unzip
      wget
      zip

      # Tiling WM Plugins and Kitty terminal
      grim
      kitty
      matugen
      pavucontrol
      rofi
      slurp
      swaybg
      swaylock-plugin
      swaynotificationcenter
      wl-clipboard

      # GNOME stuff
      baobab
      gnome-calculator
      gnome-characters
      gnome-font-viewer
      lorem
      loupe
      nautilus
      zenity

      # Qt customization
      kdePackages.qt6ct
      kdePackages.qtstyleplugin-kvantum
      libsForQt5.qt5ct
      libsForQt5.qtstyleplugin-kvantum

      # Wine
      winetricks
      wineWow64Packages.stagingFull

      # Themes
      adw-gtk3
      bibata-cursors
      catppuccin-sddm
      morewaita-icon-theme

      # Media player
      vlc

      # Mission Center
      mission-center

      # Switcheroo
      switcheroo

      # Minesweeper
      kdePackages.kmines
    ];
  };
}
