{ lib, pkgs, ... }:
{
  nixpkgs.config.allowUnfreePredicate =
    pkg:
    lib.hasPrefix "cudatoolkit" (lib.getName pkg)
    || lib.hasPrefix "cuda-merged" (lib.getName pkg)
    || lib.hasPrefix "cuda_" (lib.getName pkg)
    || lib.hasPrefix "cuda" (lib.getName pkg)
    || lib.hasPrefix "cudnn" (lib.getName pkg)
    || lib.hasPrefix "libcublas" (lib.getName pkg)
    || lib.hasPrefix "libcufft" (lib.getName pkg)
    || lib.hasPrefix "libcurand" (lib.getName pkg)
    || lib.hasPrefix "libcusolver" (lib.getName pkg)
    || lib.hasPrefix "libcusparse" (lib.getName pkg)
    || lib.hasPrefix "libcudart" (lib.getName pkg)
    || lib.hasPrefix "libnvjitlink" (lib.getName pkg)
    || lib.hasPrefix "libnvrtc" (lib.getName pkg)
    || lib.hasPrefix "libnpp" (lib.getName pkg)
    || lib.hasPrefix "libcufile" (lib.getName pkg)
    || lib.hasPrefix "nvidia-x11" (lib.getName pkg)
    || lib.hasPrefix "nvidia" (lib.getName pkg);

  services.xserver.videoDrivers = [ "nvidia" ];
  hardware.nvidia.open = true;

  environment.sessionVariables = {
    CUDA_PATH = "${pkgs.cudatoolkit}";
    EXTRA_LDFLAGS = "-L/lib -L${pkgs.linuxPackages.nvidia_x11}/lib";
    EXTRA_CCFLAGS = "-I/usr/include";
    LD_LIBRARY_PATH = [
      "/usr/lib/wsl/lib"
      "${pkgs.linuxPackages.nvidia_x11}/lib"
      "${pkgs.ncurses5}/lib"
    ];
    MESA_D3D12_DEFAULT_ADAPTER_NAME = "Nvidia";
  };

  hardware.nvidia-container-toolkit = {
    enable = true;
    mount-nvidia-executables = false;
  };

  systemd.services = {
    nvidia-cdi-generator = {
      description = "Generate nvidia cdi";
      wantedBy = [ "multi-user.target" ];
      after = [ "nvidia-persistenced.service" ];
      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
        Environment = "LD_LIBRARY_PATH=/usr/lib/wsl/lib";
        ExecStart = "${pkgs.nvidia-docker}/bin/nvidia-ctk cdi generate --output=/etc/cdi/nvidia.yaml --library-search-path=/usr/lib/wsl/lib --nvidia-ctk-path=${pkgs.nvidia-docker}/bin/nvidia-ctk";
      };
    };
  };
}
