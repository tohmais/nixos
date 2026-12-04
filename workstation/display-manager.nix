{
  userPkgs,
  config,
  pkgs,
  lib,
  ...
}: {
  # services.displayManager.sddm = {
  #   enable = true;
  #   wayland.enable = true;
  #   theme = "tokyo-night";
  #   settings = {
  #     Theme = {
  #       CursorTheme = config.hm.stylix.cursor.name;
  #       CursorSize = config.hm.stylix.cursor.size;
  #     };
  #   };
  # };

  # environment.systemPackages = [(pkgs.callPackage userPkgs.sddm-tokyo-night {})];

  /*
  services.greetd = {
    enable = true;
    settings = {
      default_session = {
        command = "${lib.getExe pkgs.tuigreet} --time --asterisks --remember --remember-session --user-menu --greeting \"Welcome to NixOS! Please authenticate below.\" --theme border=magenta;button=blue;prompt=blue";
        user = "greeter";
      };
      vt = 1;
    };
  };
  */

  services.displayManager.noctalia-greeter = {
    enable = true;
    settings = {
      cursor.size = config.hm.stylix.cursor.size;
    };
    cursorTheme = {
      package = config.hm.stylix.cursor.package;
      name = config.hm.stylix.cursor.name;
    };
  };

  security.pam.services.greetd.startSession = true;
}
