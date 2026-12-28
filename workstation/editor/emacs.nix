{
  pkgs,
  config,
  ...
}: let
  f = config.hm.stylix.fonts;
in {
  hm = {
    programs.emacs = {
      enable = true;
      package = pkgs.emacs-pgtk;
      extraPackages = epkgs:
        with epkgs; [
          vterm
        ];
    };

    xdg.configFile = {
      "doom/+stylix.el".text = ''
        ;;; +stylix.el -*- lexical-binding: t; -*-

        ; Setup Fonts from Stylix
        (after! doom-themes
          (setq doom-font (font-spec :family "${f.monospace.name}" :size ${toString (f.sizes.terminal)})
                doom-variable-pitch-font (font-spec :family "${f.monospace.name}" :size ${toString (f.sizes.terminal)})
                doom-big-font (font-spec :family "${f.monospace.name}" :size ${toString (f.sizes.terminal + 2)})
                doom-symbol-font (font-spec :family "${f.emoji.name}")))

      '';

      "doom/themes/doom-stylix-theme.el" = {
        source = config.hm.lib.stylix.colors {
          template = builtins.readFile ./doom-stylix-theme.el.mustache;
          extension = ".el";
        };
      };
    };
    home = {
      sessionPath = [
        "$HOME/.config/emacs/bin"
      ];
      sessionVariables = {
        DOOMDIR = "~/.config/doom";
        EMACSDIR = "~/.config/emacs";
      };

      packages = with pkgs; [
        ripgrep
        fd
        # ranger - TODO: track merge of https://github.com/NixOS/nixpkgs/pull/608207
        nodejs
        nixfmt
      ];
    };
  };

  fonts.packages = with pkgs; [
    nerd-fonts.symbols-only
    symbola
  ];
}
