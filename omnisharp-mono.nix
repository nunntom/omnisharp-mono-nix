{ pkgs ? import <nixpkgs> { } }:

let
  inherit (pkgs)
    lib
    stdenv
    fetchurl
    autoPatchelfHook
    makeWrapper
    mono
    ;

  version = "1.39.14";

  # Platform-specific source selection
  sources = {
    x86_64-linux = {
      url = "https://github.com/OmniSharp/omnisharp-roslyn/releases/download/v${version}/omnisharp-linux-x64.tar.gz";
      sha256 = "sha256-S8aqaDnfDvdifiBmPy90iHf3qJmGK2CSOqKhAcmyqd0=";
    };
    i686-linux = {
      url = "https://github.com/OmniSharp/omnisharp-roslyn/releases/download/v${version}/omnisharp-linux-x86.tar.gz";
      sha256 = lib.fakeSha256; # TODO: Replace with actual hash after first build
    };
    x86_64-darwin = {
      url = "https://github.com/OmniSharp/omnisharp-roslyn/releases/download/v${version}/omnisharp-osx.tar.gz";
      sha256 = lib.fakeSha256; # TODO: Replace with actual hash after first build
    };
    aarch64-darwin = {
      url = "https://github.com/OmniSharp/omnisharp-roslyn/releases/download/v${version}/omnisharp-osx.tar.gz";
      sha256 = lib.fakeSha256; # TODO: Replace with actual hash after first build
    };
  };

  source = sources.${stdenv.hostPlatform.system} or (throw "Unsupported platform: ${stdenv.hostPlatform.system}");

in
stdenv.mkDerivation {
  pname = "omnisharp-mono";
  inherit version;

  src = fetchurl {
    inherit (source) url sha256;
  };

  nativeBuildInputs = [ makeWrapper ]
    ++ lib.optionals stdenv.isLinux [ autoPatchelfHook ];

  buildInputs = lib.optionals stdenv.isLinux [
    stdenv.cc.cc.lib
  ];

  # OmniSharp requires Mono on Linux and macOS
  # Note: mono here is just base mono, MSBuild path will be passed via environment
  propagatedBuildInputs = [ mono ];

  dontBuild = true;

  # The tarball extracts to a directory with ./run and ./omnisharp/
  # Nix sets sourceRoot to "omnisharp" by default, but we need the parent
  sourceRoot = ".";

  installPhase = ''
    runHook preInstall

    # Create installation directory
    mkdir -p $out/lib/omnisharp-mono

    # Copy omnisharp directory
    cp -r omnisharp $out/lib/omnisharp-mono/
    cp license.md $out/lib/omnisharp-mono/ 2>/dev/null || true

    # Create a simple wrapper script (Mason-style)
    # Use mono from PATH instead of hardcoding, so it picks up mono-complete in dev shell
    mkdir -p $out/bin
    cat > $out/bin/omnisharp-mono <<EOF
#!/usr/bin/env bash
base_dir="$out/lib/omnisharp-mono"
omnisharp_dir="\''${base_dir}/omnisharp"
omnisharp_exe="\''${omnisharp_dir}/OmniSharp.exe"

# Use mono from PATH (which should be mono-complete in the dev shell)
exec mono "\''${omnisharp_exe}" "\$@"
EOF

    chmod +x $out/bin/omnisharp-mono

    runHook postInstall
  '';

  meta = with lib; {
    description = "OmniSharp language server based on Roslyn workspaces (Mono version)";
    longDescription = ''
      OmniSharp language server based on Roslyn workspaces. This version of
      Omnisharp requires Mono to be installed on Linux & macOS.

      Provides C# language server protocol (LSP) support for editors like Neovim.
    '';
    homepage = "https://github.com/OmniSharp/omnisharp-roslyn";
    license = licenses.mit;
    platforms = [ "x86_64-linux" "i686-linux" "x86_64-darwin" "aarch64-darwin" ];
    maintainers = [ ];
  };
}
