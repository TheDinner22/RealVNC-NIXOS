# https://github.com/HanStolpo/nixos-config-public/blob/0bdbd9b37dc800d4f6ac50556437b34f122e4bc9/overlays/realvnc-viewer/realvnc-viewer.nix
# that exact code doesn't rly work tho so I consulted chatty-g and got this to work :)

# usage: `nix-build stolen_but_local_from_chat.nix`
# the binary will be in ./result/bin/

let
  pkgs = import <nixpkgs> {};
in
pkgs.stdenv.mkDerivation {
  pname = "realvnc-viewer";
  version = "7.15.1";

  buildInputs = [
    pkgs.xorg.libX11
    pkgs.xorg.libXext
    pkgs.patchelf
    pkgs.makeWrapper
    pkgs.dpkg
  ];

  src = ./VNC-Viewer-7.15.1-Linux-x64.deb;

  dontUnpack = true;

  buildPhase = ''
    echo "Extracting .deb"
    dpkg -x $src realvnc-extracted
    cp realvnc-extracted/usr/bin/vncviewer ./vncviewer
    chmod +x vncviewer

    export INTERPRETER=$(cat $NIX_CC/nix-support/dynamic-linker)
    patchelf --set-interpreter "$INTERPRETER" vncviewer
  '';

  installPhase = ''
    mkdir -p $out/bin
    cp vncviewer $out/bin/
    wrapProgram $out/bin/vncviewer \
      --set LD_LIBRARY_PATH "${pkgs.xorg.libX11}/lib:${pkgs.xorg.libXext}/lib"
  '';
}
