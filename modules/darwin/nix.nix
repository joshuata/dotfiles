# The Nix daemon: Lix, binary caches, trusted users and garbage collection.
{ config, pkgs, ... }:
{
  imports = [ ../shared/nix.nix ];

  ids.gids.nixbld = 350;

  nix = {
    package = pkgs.lixPackageSets.latest.lix;

    settings.trusted-users = [
      "root"
      config.system.primaryUser
      "@admin"
    ];
    # Flakes only: drops /nix/var/nix/profiles/per-user/root/channels from NIX_PATH.
    # nixpkgs=flake:nixpkgs is still added by nixpkgs.flake.setNixPath.
    channel.enable = false;
    settings.extra-substituters = [
      "https://cache.lix.systems"
      "https://nix-community.cachix.org"
    ];
    settings.extra-trusted-public-keys = [
      "cache.lix.systems:aBnZUw8zA7H35Cz2RyKFVs3H4PlGTLawyY5KRbvJR8o="
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
    ];
    gc.automatic = true;
  };

  # Nix tools built against Lix instead of upstream Nix. Overrides `prev`
  # directly: lixPackageSets builds its nixpkgs-review/nix-direnv/nix-fast-build/colmena
  # from the top-level (final) attrs, so inheriting them back would recurse.
  nixpkgs.overlays = [
    (
      final: prev:
      let
        lixSet = final.lixPackageSets.latest;
      in
      {
        inherit (lixSet) nix-eval-jobs;
        nixpkgs-review = prev.nixpkgs-review.override { nix = lixSet.lix; };
        nix-direnv = prev.nix-direnv.override { nix = lixSet.lix; };
        nix-fast-build = prev.nix-fast-build.override { inherit (lixSet) nix-eval-jobs; };
        colmena = prev.colmena.override { inherit (lixSet) nix-eval-jobs; };
      }
    )
  ];
}
