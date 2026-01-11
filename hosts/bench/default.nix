{ inputs, pkgs, ... }:
{
  imports = [
    inputs.nixos-wsl.nixosModules.default
    ./usual.nix
    ./docker.nix
    ./users.nix
    ./nvidia.nix
  ];

  networking.hostName = "bench";

  wsl.enable = true;
  wsl.defaultUser = "bear";
  # wsl.useWindowsDriver = true;

  environment.systemPackages = with pkgs; [
    # Search packages here: https://search.nixos.org/packages?channel=unstable
    # for example
    # bun
    # nodejs_24
  ];

  users.defaultUserShell = pkgs.zsh;

  programs.zsh.enable = true;

  nixpkgs.hostPlatform = "x86_64-linux";
  system.stateVersion = "25.05";
}
