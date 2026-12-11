##
## NIXOS CONFIG FOR LOCALIZATION AND TIMEZONES (ENGLISH VERSION)
##
{
  config,
  lib,
  pkgs,
  ...
}:

{
  # Language time
  i18n = {
    # yes you want english
    defaultLocale = "en_US.UTF-8";

    # just in case for any potential locale bug on an app
    extraLocaleSettings = {
      LC_ADDRESS        = "en_TR.UTF-8";
      LC_IDENTIFICATION = "en_TR.UTF-8";
      LC_MEASUREMENT    = "en_TR.UTF-8";
      LC_MONETARY       = "en_TR.UTF-8";
      LC_NAME           = "en_TR.UTF-8";
      LC_NUMERIC        = "en_TR.UTF-8";
      LC_PAPER          = "en_TR.UTF-8";
      LC_TELEPHONE      = "en_TR.UTF-8";
      LC_TIME           = "en_TR.UTF-8";
    };
  };

  # Please set keymap and timezones from your own dumb terminal, I can't add every single combination of them.

  # English as an extra locale, and config to use XKB keymap in TTY is expected from main.nix
}
