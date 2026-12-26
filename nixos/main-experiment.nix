## 
## EXPERIMENTS SNIPPET TO THE NIXOS CONFIG
## 
{
  config,
  lib,
  pkgs,
  ...
}:

# Fetch stuff
let
  # Fetch Chaotic
  chaotic = builtins.getFlake "github:chaotic-cx/nyx/nyxpkgs-unstable";
in

{
  # Imports
  imports = [
    # Flake: Chaotic
    chaotic.nixosModules.default
  ];

  
  # Chaotic options
  chaotic = {
    # Enable mesa-git
    mesa-git.enable = true;
  };
}
