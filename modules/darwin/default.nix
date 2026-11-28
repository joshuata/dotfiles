{
  imports = [
    ./nix.nix
    ./home-manager.nix
    ./users.nix
    ./sudo.nix
    ./fonts.nix
    ./homebrew.nix
    ../shared/mise-overlay.nix
    ./launchd.nix
  ];

  nixpkgs.config.allowUnfree = true;
}
