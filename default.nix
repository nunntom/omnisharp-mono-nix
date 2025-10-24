# Non-flake compatibility layer
# This allows the repository to be used with traditional nix-build and in non-flake configurations
{
  pkgs ? import <nixpkgs> { },
  system ? builtins.currentSystem,
}:

let
  # Import the overlay
  overlay = import ./flake.nix;

  # Apply overlay to pkgs
  pkgsWithOverlay = pkgs.extend (overlay.overlays.default or (final: prev: {
    mono-complete = final.callPackage ./mono-complete.nix { };
    omnisharp-mono = final.callPackage ./omnisharp-mono.nix { };
  }));

in
{
  # Export both packages
  mono-complete = pkgsWithOverlay.mono-complete;
  omnisharp-mono = pkgsWithOverlay.omnisharp-mono;

  # Also export the overlay for those who want to use it
  overlay = overlay.overlays.default or (final: prev: {
    mono-complete = final.callPackage ./mono-complete.nix { };
    omnisharp-mono = final.callPackage ./omnisharp-mono.nix { };
  });
}
