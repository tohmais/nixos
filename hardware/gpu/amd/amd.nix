{
  pkgs,
  lib,
  ...
}: {
  hardware = {
    graphics = {
      enable = true;
      enable32Bit = true;
    };
    amdgpu = {
      initrd.enable = true;
      opencl.enable = lib.mkDefault false;
    };
  };

  # systemd.tmpfiles.rules = let
  #   rocmEnv = pkgs.symlinkJoin {
  #     name = "rocm-combined";
  #     paths = with pkgs.rocmPackages; [
  #       rocblas
  #       hipblas
  #       clr
  #     ];
  #   };
  # in [
  #   "L+    /opt/rocm   -    -    -     -    ${rocmEnv}"
  # ];

  environment.systemPackages = with pkgs; [rocmPackages.rocm-smi];
  nixpkgs.config.rocmSupport = lib.mkDefault false;
  services.lact.enable = true;
}
