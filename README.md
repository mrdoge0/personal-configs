# My Personal Configs
These are my personal and really heavily opinionated configuration and dotfile collection for my Linux/Android/FreeBSD environments. You can use them however you want.

## What does it contain?
* Common `/etc/profile.d` environment drop-in
* **Zsh** configuration
* **Fastfetch** configuration with various variants for distro - DE/WM combos
* **MangoHud** configuration w/ source patch to show custom text in RAM and VRAM entries
* **Kitty** configuration
* **Termux:X11 Xfce launcher** centered around Qualcomm devices
* **MangoWM** and **MangoBar** configurations
* (Semi-)modular and machine-agnostic **NixOS** configuration
* **Rofi** configuration
* **SwayNC** configuration

## Dependencies
* Note that my NixOS config installs all the deps, automatically pulls the repo and does the needed symlinks.

| Package | Is Optional | Dependency of config | Extra notes 
| - | - | - | -
| Zsh | | Zsh
| Fastfetch | | Fastfetch | Any other Nerd Font can do the job for Fastfetch as well
| MangoHud | | MangoHud
| Kitty | | Kitty, MangoWM | Preferred terminal app
| MangoWM | | MangoWM
| `psmisc` | | MangoWM
| `xdg-user-dirs` | ☑️ | MangoWM
| MangoBar | | MangoWM, MangoBar
| Rofi | | MangoWM, Rofi, `bin/rofi-shutdown`
| SwayNC | | MangoWM, SwayNC
| SwayBG | | MangoWM
| `swaylock-plugin` | | MangoWM, `bin/swaylock-custom` | Through `bin/swaylock-custom`
| Blueman | ☑️ | MangoWM | Tries to start it up
| `grim` | | MangoWM | Screenshot functionality
| Nautilus | ☑️ | MangoWM | Preferred file manager app
| Oh My Zsh | ☑️ | Zsh
| Geist Fonts | | MangoWM, MangoBar, Rofi, SwayNC
| GeistMono Nerd Font | | Kitty, Rofi | Any other Nerd Font can do the job for Fastfetch as well
| KDE Connect | ☑️ | MangoWM | Tries to start it up
| LibreWolf | ☑️ | MangoWM | Preferred browser
| GNOME Characters | ☑️ | MangoWM | `SUPER+.` function
| Bibata Cursors | | MangoWM | Preferred cursor

* Recommended theming options alongside this dotfile pack:
  * GTK3/4 theme: **adw-gtk3-dark**
  * Qt5/6 theme (through Kvantum): **KvLibadwaitaDark**
  * Icons: **MoreWaita**
  * Cursor: **Bibata-Modern-Classic**
  * DM: **SDDM**
  * SDDM theme: **Catppuccin-Mocha-Mauve**

## How to install?
#### On non-NixOS distributions
The repo is designed to be cloned to `~/.pc` and reaching the appropriate config directories by mostly symlinking and sometimes dumb terminals that import the actual configs.

So after installing the dependencies, you can use this command to install my dotfiles to your system:

(Notice to replace `(distro)-(desktop)` with whatever Fastfetch variant suits your system best; you can also always request a combo from me. Also you may not want to install my MangoHud config since it's tailored for my PC)

```
# Clone the repo
git clone --depth=1 https://github.com/mrdoge0/personal-configs -b main ${HOME}/.pc
chmod +x ${HOME}/.pc/bin/*

# Install profile.d
sudo tee /etc/profile.d/zz-doge-personal-configs.sh <<EOF
source \${HOME}/.pc/profile.d/personal-configs-profile.sh
EOF

# Back up old configs
for A in '.zshrc' '.config/fastfetch' '.config/kitty' '.config/mango' '.config/mangobar' '.config/rofi' '.config/swaync'; do
  mv ${HOME}/${A} ${HOME}/${A}.backup || true
done

# Install zshrc
tee ${HOME}/.zshrc <<EOF
source ${HOME}/.pc/zshrc.sh
clear
fastfetch
EOF

# Install Fastfetch
ln -sf ${HOME}/.pc/fastfetch/(distro)-(desktop) ${HOME}/.config/fastfetch

# Install most other configs
for A in 'kitty' 'mango' 'mangobar' 'rofi' 'swaync'; do
  ln -sf ../.pc/${A} ${HOME}/.config/${A}
done
```

#### On NixOS
* A) Using my NixOS config

  My NixOS config already has these dotfiles fully set up, the repo declaratively cloned, symlinks declaratively made and dumb terminals declaratively generated.

  If you want that way, then **refer to: *Installing the NixOS config***

* B) To another config

  You can make your own config adopt my dotfiles.

  For example, in my own config, I did it by

  * Declaratively cloning the repo via the `home-git-clone` HM flake.
  * Declaratively setting up symlinks and dumb terminals via Home Manager's `home.file."(path)"` entries.

## Installing the NixOS config
* Format your boot drive with the partitioning that you want. Just notice that the UEFI import assumes that you have a merged `/boot` that has both the kernel and EFI in it.
* Mount the boot drive partitions to the live system's `/mnt`.
* Generate your `hardware-configuration.nix` and download the template dumb terminal:
```
sudo nixos-generate-config --root /mnt
sudo rm -f /mnt/etc/nixos/configuration.nix
sudo wget https://raw.githubusercontent.com/mrdoge0/personal-configs/refs/heads/main/nixos/configuration.template.nix -O /mnt/etc/nixos/configuration.nix
```
* Edit your dumb terminal using your favorite editor. You'll want to edit out:
  * (Optional) **System preset**. *Full* presets are self explanatorily the full packages while the *Lite* presets do not have any gaming or local AI stuff enabled and are more suited to lower-end machines. There are four generic presets that you can use:
    * `system-full-generic-english.nix`
    * `system-full-generic-turkish.nix`
    * `system-lite-generic-english.nix`
    * `system-lite-genetic-turkish.nix`
  * **Hostname**. The generic presets DO NOT set them for you, and you should set it yourself if you don't want your hostname to be `nixos`.
  * **Timezone and keymap**. In English presets, they are NOT set up for you. In Turkish presets, they are defaulted to `tr` and `Europe/Istanbul`, and you can change them using `lib.mkForce`.
  * **Password**. Mainly for my own privacy, I leave the main user's password to the dumb terminal.
  * **Hardware-related configurations**. These configs are stripped out of anything hardware (except ultra generic stuff like `hardware.graphics.enable`), so you have to set up your HW's config in your own dumb terminal. The NixOS Wiki is your friend here. Also, you can use my hardware snippets over at `treble-imports`.
* Ready, set, go! Assure that you have a stable internet connection, and install NixOS using:
```
cd /mnt
sudo nixos-install --option 'extra-substituters' 'https://nyx-cache.chaotic.cx/' --option extra-trusted-public-keys "nyx-cache.chaotic.cx:dJxTrgMC3V3cFfyIiBQDQorG6k1LsqurH/srpMSq7qk="
```
 (The Chaotic stuff is important since the config uses some Chaotic packages)
* Reboot
* Upon the first boot, don't be surprised if some stuff are borked. First reboot in, Home Manager will set up the rest of the dotfiles and nix-flatpak will start installing the Flatpak packages. Take your time with the first boot.
* Enjoy.

## Special thanks:
* **All the authors, maintainers and funders of all these open source projects**.
* **All the project wikis and config templates**; mainly the NixOS Wiki.
* **ErikReider** for his SwayNC dotfile.
