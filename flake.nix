{
  description = "Hyper Simple Flakes Collection";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};

      mkLegacyLauncher = javaPackage: pkgs.stdenv.mkDerivation rec {
        pname = "legacy-launcher";
        version = "1.1";

        src = pkgs.fetchurl {
          url = "https://dl.llaun.ch/legacy/bootstrap";
          sha256 = "sha256-0eVbRzHqW02TnBTRZbIOA6tqMIzZhekyibj5V6RP6TI=";
        };

        nativeBuildInputs = [ pkgs.makeWrapper ];

        phases = [ "installPhase" ];

        installPhase = ''
          mkdir -p $out/share/applications $out/share/legacylauncher-bootstrap

          cp ${src} $out/share/legacylauncher-bootstrap/bootstrap.jar

          cat > $out/share/applications/legacy-launcher.desktop <<EOF
          [Desktop Entry]
          Type=Application
          Name=Legacy Launcher
          Exec=${javaPackage}/bin/java -jar $out/share/legacylauncher-bootstrap/bootstrap.jar
          Icon=minecraft
          Terminal=false
          Categories=Game;
          EOF
        '';
      };
    in {
      packages.${system}.legacy-launcher = mkLegacyLauncher pkgs.temurin-jre-bin-21;

      nixosModules.default = { config, lib, pkgs, ... }:
        let
          cfg = config.programs.legacy-launcher;
        in {
          options.programs.legacy-launcher = {
            enable = lib.mkEnableOption "Legacy Launcher";

            javaPackage = lib.mkOption {
              type = lib.types.package;
              default = config.programs.java.package;
              defaultText = lib.literalExpression "config.programs.java.package";
              description = "Java package to be used to run Legacy Launcher and Minecraft with";
            };
          };

          config = lib.mkIf cfg.enable {
            environment.systemPackages = [
              (mkLegacyLauncher cfg.javaPackage)
            ];
          };
        };
    };
}
