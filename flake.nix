{
  description = "Home Desktop - Electron wrapper for homelab dashboard";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs =
    { self, nixpkgs, ... }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];

      forAllSystems = nixpkgs.lib.genAttrs systems;

    in
    {
      packages = forAllSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};

          home-desktop = pkgs.stdenvNoCC.mkDerivation {
            pname = "home-desktop";
            version = "1.0.0";

            src = self;

            nativeBuildInputs = [
              pkgs.esbuild
            ];

            buildPhase = ''
              runHook preBuild

              esbuild src/main.ts \
                --bundle \
                --platform=node \
                --external:electron \
                --format=cjs \
                --outfile=main.cjs

              runHook postBuild
            '';

            installPhase = ''
              mkdir -p $out/share/home-desktop/dist
              mkdir -p $out/bin

              cp main.cjs $out/share/home-desktop/dist/
              cp package.json $out/share/home-desktop/

              cat > $out/bin/home-desktop <<EOF
              #!${pkgs.runtimeShell}
              exec ${pkgs.electron}/bin/electron \
                $out/share/home-desktop "\$@"
              EOF

              chmod +x $out/bin/home-desktop
            '';
          };

          desktop-entry = pkgs.makeDesktopItem {
            name = "home-desktop";
            desktopName = "Home";
            comment = "Homelab dashboard";
            exec = "home-desktop";
            terminal = false;
            categories = [ "Network" ];
          };

        in
        {
          default = pkgs.symlinkJoin {
            name = "home-desktop";
            paths = [
              home-desktop
              desktop-entry
            ];
          };
        }
      );

      devShells = forAllSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in
        {
          default = pkgs.mkShell {
            packages = with pkgs; [
              nodejs
              pnpm
              typescript
              typescript-language-server
              electron
            ];
          };
        }
      );
    };
}
