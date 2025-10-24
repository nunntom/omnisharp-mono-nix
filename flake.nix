{
  description = "Mono with MSBuild from mono-project for OmniSharp compatibility";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
        mono-complete = import ./default.nix { inherit pkgs; };
        omnisharp-mono = import ./omnisharp-mono.nix { inherit pkgs; };
      in
      {
        packages.default = mono-complete;
        packages.mono-complete = mono-complete;
        packages.omnisharp-mono = omnisharp-mono;

        devShells.default = pkgs.mkShell {
          buildInputs = [
            mono-complete
            omnisharp-mono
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
