# Receive sphaira's USB exports from a Switch
# > sphaira-usb-export ~/switch-dumps
{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  makeWrapper,
  python3,
}:
let
  python = python3.withPackages (ps: [
    ps.pyusb
    ps.crc32c
  ]);
in
stdenvNoCC.mkDerivation {
  pname = "sphaira-usb-export";
  version = "0-unstable-2026-12-11";

  src = fetchFromGitHub {
    owner = "ITotalJustice";
    repo = "sphaira";
    rev = "5ac98f9a7b9c371281a52c7c25f2b8e39bb47557";
    hash = "sha256-rTma8IB+BafiBI+P6CxhlCuXHjKbIY5zBchkQKJFSFk=";
  };

  nativeBuildInputs = [ makeWrapper ];

  dontBuild = true;

  installPhase = ''
    runHook preInstall
    install -Dm644 -t $out/share/sphaira tools/usb_export.py tools/usb_common.py
    makeWrapper ${lib.getExe python} $out/bin/sphaira-usb-export \
      --add-flags $out/share/sphaira/usb_export.py
    runHook postInstall
  '';

  meta = {
    description = "Receive files exported over USB from the sphaira homebrew menu";
    homepage = "https://github.com/ITotalJustice/sphaira";
    license = lib.licenses.gpl3Only;
    platforms = lib.platforms.linux;
    mainProgram = "sphaira-usb-export";
  };
}
