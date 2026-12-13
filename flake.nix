{
  description = "Node: nodejs, pnpm, TypeScript + language server";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs =
    { nixpkgs, ... }:
    {
      devShells = nixpkgs.lib.genAttrs [ "x86_64-linux" "aarch64-linux" ] (system: {
        default = nixpkgs.legacyPackages.${system}.mkShell {
          packages = with nixpkgs.legacyPackages.${system}; [
            nodejs
            pnpm
            typescript
            typescript-language-server
          ];
          buildInputs = with pkgs; [
            nspr
            nss
            gtk3
            glib
            dbus
            atk
            at-spi2-atk
            cups
            libdrm
            mesa
            alsa-lib
            libxkbcommon
            xorg.libX11
            xorg.libXcomposite
            xorg.libXdamage
            xorg.libXext
            xorg.libXfixes
            xorg.libXrandr
            xorg.libxcb
          ];
        };
      });
    };
}
