{ pkgs, ... }:

{
  imports = [
    ../shared/nix.nix
    ./attic.nix
    ../shared/mise-overlay.nix
  ];

  nix.package = pkgs.nix;
  nixpkgs.config.allowUnfree = true;
}
