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
  * Icons: **Bibata-Modern-Classic**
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

## Installing the NixOS config.
(will finish)
