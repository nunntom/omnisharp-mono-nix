# mono-complete-nix

A Nix flake providing a complete Mono environment with MSBuild and OmniSharp for C# development.

## What's included

- **mono-complete**: Nixpkgs mono combined with MSBuild 16.10.1 from mono-project
- **omnisharp-mono**: OmniSharp Roslyn language server (requires Mono)

## Usage

### Non-flake usage (traditional Nix)

For users not using flakes, you can use this repository with traditional Nix commands:

#### Using nix-build

```bash
# Build mono-complete
nix-build https://github.com/nunntom/omnisharp-mono-nix/archive/master.tar.gz -A mono-complete

# Build omnisharp-mono
nix-build https://github.com/nunntom/omnisharp-mono-nix/archive/master.tar.gz -A omnisharp-mono

# Or clone and build locally
git clone https://github.com/nunntom/omnisharp-mono-nix
cd omnisharp-mono-nix
nix-build -A mono-complete
```

#### In configuration.nix (non-flake NixOS)

```nix
{ config, pkgs, ... }:

let
  mono-complete-src = builtins.fetchTarball {
    url = "https://github.com/nunntom/omnisharp-mono-nix/archive/master.tar.gz";
    # Optional: add sha256 for reproducibility
    # sha256 = "...";
  };
  mono-complete-pkgs = import mono-complete-src { inherit pkgs; };
in
{
  environment.systemPackages = [
    mono-complete-pkgs.mono-complete
    mono-complete-pkgs.omnisharp-mono
  ];
}
```

#### Using the overlay in configuration.nix

```nix
{ config, pkgs, ... }:

let
  mono-complete-src = builtins.fetchTarball {
    url = "https://github.com/nunntom/omnisharp-mono-nix/archive/master.tar.gz";
  };
  mono-complete-overlay = (import mono-complete-src { inherit pkgs; }).overlay;
in
{
  nixpkgs.overlays = [ mono-complete-overlay ];

  environment.systemPackages = with pkgs; [
    mono-complete
    omnisharp-mono
  ];
}
```

#### In shell.nix

```nix
{ pkgs ? import <nixpkgs> { } }:

let
  mono-complete-src = builtins.fetchTarball {
    url = "https://github.com/nunntom/omnisharp-mono-nix/archive/master.tar.gz";
  };
  mono-complete-pkgs = import mono-complete-src { inherit pkgs; };
in
pkgs.mkShell {
  buildInputs = [
    mono-complete-pkgs.mono-complete
    mono-complete-pkgs.omnisharp-mono
  ];

  shellHook = ''
    echo "Mono with MSBuild environment loaded!"
    mono --version
    msbuild /version
  '';
}
```

**Note:** This repository includes an example `shell.nix` that you can use directly if you clone the repo:
```bash
git clone https://github.com/nunntom/omnisharp-mono-nix
cd omnisharp-mono-nix
nix-shell
```

### As a flake input

Add this flake as an input to your `flake.nix`:

```nix
{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    mono-complete.url = "github:nunntom/omnisharp-mono-nix";
  };

  outputs = { self, nixpkgs, mono-complete }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
    in
    {
      devShells.${system}.default = pkgs.mkShell {
        buildInputs = [
          mono-complete.packages.${system}.mono-complete
          mono-complete.packages.${system}.omnisharp-mono
        ];
      };
    };
}
```

### Using the overlay

The flake provides an overlay to extend your pkgs:

```nix
{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    mono-complete.url = "github:nunntom/omnisharp-mono-nix";
  };

  outputs = { self, nixpkgs, mono-complete }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system;
        overlays = [ mono-complete.overlays.default ];
      };
    in
    {
      devShells.${system}.default = pkgs.mkShell {
        buildInputs = [
          pkgs.mono-complete
          pkgs.omnisharp-mono
        ];
      };
    };
}
```

### In NixOS configuration

Using the overlay in `configuration.nix`:

```nix
{ config, pkgs, ... }:
{
  nixpkgs.overlays = [
    (import (builtins.fetchTarball {
      url = "https://github.com/nunntom/omnisharp-mono-nix/archive/master.tar.gz";
    })).overlays.default
  ];

  environment.systemPackages = with pkgs; [
    mono-complete
    omnisharp-mono
  ];
}
```

Or in a flake-based NixOS configuration:

```nix
{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    mono-complete.url = "github:nunntom/omnisharp-mono-nix";
  };

  outputs = { self, nixpkgs, mono-complete }: {
    nixosConfigurations.your-hostname = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      modules = [
        {
          nixpkgs.overlays = [ mono-complete.overlays.default ];
          environment.systemPackages = with pkgs; [
            mono-complete
            omnisharp-mono
          ];
        }
        ./configuration.nix
      ];
    };
  };
}
```

### Development shell

Enter the development shell to test:

```bash
nix develop
# or
nix develop github:nunntom/omnisharp-mono-nix
```

This will provide:
- `mono` - Mono runtime
- `msbuild` - MSBuild build system
- `mcs`, `csc` - C# compilers
- `omnisharp-mono` - OmniSharp language server

### Building packages directly

```bash
# Build mono-complete
nix build

# Build omnisharp-mono
nix build .#omnisharp-mono
# or remotely:
nix build github:nunntom/omnisharp-mono-nix#omnisharp-mono

# Run omnisharp directly
nix run .#omnisharp-mono -- --help
# or remotely:
nix run github:nunntom/omnisharp-mono-nix#omnisharp-mono -- --help
```

## Why this package?

The standard nixpkgs mono package lacks MSBuild, which is required for OmniSharp to function properly with C# projects. This flake combines nixpkgs mono (which works correctly on NixOS) with MSBuild from mono-project, providing a complete development environment.

## License

MIT
