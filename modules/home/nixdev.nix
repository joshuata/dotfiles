{ pkgs, ... }:

{
  home.packages = with pkgs; [
    attic-client
    nil
    nixfmt
    niv
    nixd
    nix-update
    nixpkgs-review
  ];
}
