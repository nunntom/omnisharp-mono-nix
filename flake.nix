{
  description = "Mono with MSBuild from mono-project for OmniSharp compatibility";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    let
      # Overlay that adds mono-complete and omnisharp-mono to pkgs
      overlay = final: prev: {
        mono-complete = final.callPackage ./mono-complete.nix { };
        omnisharp-mono = final.callPackage ./omnisharp-mono.nix { };
      };
    in
    {
      # Export the overlay for use in other flakes
      overlays.default = overlay;

      # Per-system outputs
    } // flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = import nixpkgs {
          inherit system;
          overlays = [ overlay ];
        };
      in
      {
        packages = {
          default = pkgs.mono-complete;
          mono-complete = pkgs.mono-complete;
          omnisharp-mono = pkgs.omnisharp-mono;
        };

        # Apps for easy running
        apps = {
          omnisharp-mono = {
            type = "app";
            program = "${pkgs.writeShellScript "omnisharp-mono-wrapper" ''
              export PATH="${pkgs.mono-complete}/bin:$PATH"
              exec "${pkgs.omnisharp-mono}/bin/omnisharp-mono" "$@"
            ''}";
          };
        };

        devShells.default = pkgs.mkShell {
          buildInputs = [
            pkgs.mono-complete
            pkgs.omnisharp-mono
          ];

          shellHook = ''
            echo "Mono with MSBuild environment loaded!"
            echo "Available commands: mono, msbuild, mcs, csc, omnisharp-mono"
            echo ""
            mono --version
            echo ""
            msbuild /version
          '';
        };
      }
    );
}
