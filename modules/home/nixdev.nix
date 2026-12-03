{ pkgs, ... }:

{
  home.packages = with pkgs; [
    nil
    nixfmt
    niv
    nixd
    nix-update
    nixpkgs-review
  ];
}
