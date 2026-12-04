{ pkgs, ... }:

{
  imports = [
    ../../profiles/dev.nix
  ];

  nixpkgs.config.allowUnfree = true;

  home = {
    packages = with pkgs; [
      uv
      ddrescue
      ncdu
      iotop
      progress
      ffmpeg
    ];

    sessionVariables = {
      EDITOR = "vim";
    };

    sessionPath = [
      "$HOME/.nix-profile/bin"
    ];
  };
}
