{
  pkgs,
  config,
  inputs,
  system,
  userPkgs,
  ...
}: {
  imports = [
    inputs.nix-gaming.nixosModules.platformOptimizations
  ];

  programs = {
    steam = {
      enable = true;
      package = pkgs.steam.override {
        extraPkgs = pkgs':
          with pkgs'; [
            libXcursor
            libXi
            libXinerama
            libXScrnSaver
            libpng
            libpulseaudio
            libvorbis
            stdenv.cc.cc.lib # Provides libstdc++.so.6
            libkrb5
            keyutils
            # Add other libraries as needed
          ];
      };
      gamescopeSession.enable = true;
      localNetworkGameTransfers.openFirewall = true;
      remotePlay.openFirewall = true;
      platformOptimizations.enable = true;
      extraCompatPackages = with pkgs; [
        proton-ge-bin
        steamtinkerlaunch
      ];
      extraPackages = with pkgs; [
        SDL2
        gamescope
      ];
      protontricks.enable = true;
      # extest.enable = true;
    };
    gamescope = {
      enable = true;

      # this breaks running gamescope in steam, for some reason.
      # set to false to make it work. https://github.com/NixOS/nixpkgs/issues/351516
      capSysNice = false;
    };
    gamemode.enable = true;
  };

  services.ananicy = {
    enable = true;
    # do the capsysnice thing for gamescope
    package = pkgs.ananicy-cpp;
    rulesProvider = pkgs.ananicy-rules-cachyos;
  };

  hm = {
    home.packages = with pkgs; [
      gamescope-wsi

      mangohud
      sgdboop

      protonplus

      winetricks
      # lutris TODO: uncomment when the gtk2 thing is fixed
      userPkgs.brawlback
      userPkgs.opengoal-launcher

      heroic
      prismlauncher
      xivlauncher
      faugus-launcher
      inputs.bedrock-on-linux.packages.${system}.default
    ];
  };
}
