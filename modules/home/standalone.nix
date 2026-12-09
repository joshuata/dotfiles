{ pkgs, ... }:

{
  imports = [
    ../shared/nix.nix
    ../shared/mise-overlay.nix
  ];

  nix.package = pkgs.nix;
  nixpkgs.config.allowUnfree = true;
}
