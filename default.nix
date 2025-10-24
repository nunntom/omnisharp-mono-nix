{
  pkgs ? import <nixpkgs> { },
}:

let
  inherit (pkgs)
    lib
    stdenv
    fetchurl
    dpkg
    ;

  msbuildVersion = "16.10.1+xamarinxplat.2021.05.26.14.00";
  msbuildUbuntuVersion = "0xamarin2+ubuntu2004b1";

  # Fetch just the MSBuild package from mono-project
  msbuildDeb = fetchurl {
    url = "https://download.mono-project.com/repo/ubuntu/pool/main/m/msbuild/msbuild_${msbuildVersion}-${msbuildUbuntuVersion}_all.deb";
    sha256 = "0sdl4411ijjjmmzgs0df0p3saclwd3imrm0cj9avqryzqahypw9j";
  };

  # Fetch referenceassemblies-pcl which is also needed
  referenceassembliesDeb = fetchurl {
    url = "https://download.mono-project.com/repo/ubuntu/pool/main/r/referenceassemblies-pcl/referenceassemblies-pcl_2014.04.14-1xamarin7+ubuntu2004b1_all.deb";
    sha256 = "01xig04kp1j7x6zdz3cfsisc2cnzx9gi6jg4g4gahcxax3a5181l";
  };

in
stdenv.mkDerivation {
  pname = "mono-complete";
  version = pkgs.mono.version;

  dontUnpack = true;

  nativeBuildInputs = [ dpkg ];

  buildPhase = ''
    # Start with nixpkgs mono
    cp -r ${pkgs.mono} $out
    chmod -R +w $out

    # Extract MSBuild and referenceassemblies on top
    mkdir -p temp
    dpkg-deb -x ${msbuildDeb} temp
    dpkg-deb -x ${referenceassembliesDeb} temp

    # Copy the MSBuild files over nixpkgs mono
    if [ -d temp/usr ]; then
      cp -rT temp/usr $out
    fi

    # Fix the msbuild script to use our mono
    if [ -f $out/bin/msbuild ]; then
      sed -i "s|/usr/bin/mono|$out/bin/mono|g" $out/bin/msbuild
      sed -i "s|/usr/lib/mono|$out/lib/mono|g" $out/bin/msbuild
    fi
  '';

  installPhase = ''
    # Cleanup
    rm -rf temp
  '';

  meta = with lib; {
    description = "Mono with MSBuild from mono-project (for OmniSharp compatibility)";
    longDescription = ''
      This package combines nixpkgs mono (which works correctly on NixOS) with
      MSBuild 16.10.1 from mono-project, providing the complete environment
      needed for OmniSharp to function properly.
    '';
    homepage = "https://www.mono-project.com/";
    license = licenses.mit;
    platforms = platforms.linux;
  };
}
