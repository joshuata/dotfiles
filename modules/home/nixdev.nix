{ pkgs, ... }:

{
  home.packages = with pkgs; [
    attic-client
    deadnix
    statix
    nil
    nixfmt
    niv
    nixd
    nix-update
    nixpkgs-review
  ];
}
