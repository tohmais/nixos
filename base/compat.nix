{
  pkgs,
  config,
  ...
}: let
  steam-run =
    if config.programs.steam.enable
    then config.programs.steam.package.run
    else pkgs.steam-run;
in {
  environment.systemPackages = with pkgs; [
    distrobox

    uv
    cargo-binstall
  ];

  virtualisation.podman = {
    enable = true;
    dockerCompat = true;
  };

  environment.localBinInPath = true;
  # I want to get shit done
  # (shoutout to this goated reddit comment https://www.reddit.com/r/NixOS/comments/1g4g1mp/comment/ls3kmzj)
  services.envfs.enable = true;

  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [
      icu
      (pkgs.runCommand "steamrun-lib" {} "mkdir $out; ln -s ${steam-run.fhsenv}/usr/lib64 $out/lib")
      e2fsprogs
      krb5
      libGL
      vulkan-loader
      libxkbcommon
      wayland
      xorg.libX11
      xorg.libxcb
      fontconfig
      freetype
      dbus
    ];
  };
}
