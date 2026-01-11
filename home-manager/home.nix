# This is your home-manager configuration file
# Use this to configure your home environment
{
  config,
  pkgs,
  ...
}:
{
  imports = [
    # ./cli/aws.nix
    ./cli/direnv.nix
    ./cli/git.nix
    ./cli/sops.nix
    ./cli/zsh
    # ./darwin
    ./neovim
    # ./wezterm
  ];

  systemd.user.sockets.podman = {
    Unit = {
      Description = "Podman API Socket";
    };
    Socket = {
      ListenStream = "%t/podman/podman.sock";
      SocketMode = "0660";
    };
    Install = {
      WantedBy = [ "sockets.target" ];
    };
  };

  home = {
    username = "bear";
    homeDirectory =
      if pkgs.stdenv.isDarwin then "/Users/${config.home.username}" else "/home/${config.home.username}";
  };

  # Creates a symlink at ~/.config/home-manager pointing to this repo
  # This allows you to run `home-manager switch` without specifying the flake path
  # IMPORTANT: Don't change this path unless you cloned to a different location
  # See "Custom Clone Location" section in README if you need to change this
  xdg.configFile."home-manager" = {
    source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/src/p/nix-config";
  };

  home.packages = with pkgs; [
    coreutils
    gnused
    # gnumake
    git
    ripgrep
    fd
    bat
    curl
    wget
    rsync

    # docker-client
    # amazon-ecr-credential-helper
    # dive

    # wireguard-tools
    # nixos-rebuild

    # xmlstarlet
    just
    htop
    # nvtopPackages.apple
    # llama-cpp
    dust
    dig
    viddy
    claude-code
  ];

  home.sessionPath = [
    "$HOME/.local/bin"
  ];

  home.shellAliases = {
    j = "just";
    hm = "home-manager";
  };

  programs.home-manager.enable = true;
  programs.git.enable = true;
  programs.bash.enable = true;
  programs.zsh.enable = true;

  # programs.google-chrome = {
  #   enable = true;
  #   package = pkgs.google-chrome;
  # };

  systemd.user.startServices = "sd-switch";
  home.stateVersion = "25.05";
}
