{pkgs, ...}: {
  hm.home.packages = with pkgs; [
    gimp
    obs-studio
    kdePackages.kdenlive
  ];
}
