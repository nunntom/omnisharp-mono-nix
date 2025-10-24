# Example shell.nix for non-flake users
# Usage: nix-shell
{ pkgs ? import <nixpkgs> { } }:

let
  mono-complete-pkgs = import ./default.nix { inherit pkgs; };
in
pkgs.mkShell {
  buildInputs = [
    mono-complete-pkgs.mono-complete
    mono-complete-pkgs.omnisharp-mono
  ];

  shellHook = ''
    echo "Mono with MSBuild environment loaded!"
    echo "Available commands: mono, msbuild, mcs, csc, omnisharp-mono"
    echo ""
    mono --version
    echo ""
    msbuild /version
  '';
}
