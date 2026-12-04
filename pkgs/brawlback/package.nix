# Brawlback client for NixOS.
#
# Only a small launcher goes in the Nix store. On first run it downloads the
# latest Linux release from GitHub (checking its SHA-256) into
# ~/.local/share/brawlback, because Brawlback is a portable app that needs a
# writable folder. `brawlback --update` updates it later, keeping your data.
{
  appimage-run,
  writeShellApplication,
  makeDesktopItem,
  symlinkJoin,
  fetchurl,
  coreutils,
  curl,
  jq,
  unzip,
  gawk,
  findutils,
  procps,
  libnotify,
}:

let
  launcher = writeShellApplication {
    name = "brawlback";
    runtimeInputs = [ appimage-run coreutils curl jq unzip gawk findutils procps libnotify ];
    text = builtins.readFile ./brawlback.sh;
  };

  icon = fetchurl {
    url = "https://raw.githubusercontent.com/Brawlback-Team/brawlback-client/d411e49b81dc302964a21e60f6fe53d4a4734414/app-icon.svg";
    hash = "sha256-xRaKdwgAk9DiMmLkfb1Acie8bsCDCylK5y02zeMyHmg=";
  };

  desktopItem = makeDesktopItem {
    name = "brawlback";
    desktopName = "Brawlback";
    comment = "Project+ netplay client";
    exec = "brawlback";
    icon = "brawlback";
    categories = [ "Game" ];
  };
in
symlinkJoin {
  name = "brawlback";
  paths = [ launcher desktopItem ];
  postBuild = ''
    install -Dm644 ${icon} $out/share/icons/hicolor/scalable/apps/brawlback.svg
  '';
  meta = {
    description = "Launcher that installs and runs the Brawlback client";
    homepage = "https://github.com/Brawlback-Team/brawlback-client";
    mainProgram = "brawlback";
    platforms = [ "x86_64-linux" ];
  };
}
