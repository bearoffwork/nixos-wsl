{ pkgs, ... }:
{
  home.packages = with pkgs; [
    sops
    age
  ];

  home.shellAliases = {
    # TODO you can set your sops related alias here.
    # sopsenv = "sops edit --input-type dotenv --output-type dotenv";
  };
}
