# The Nix daemon: Lix, binary caches, trusted users and garbage collection.
{ config, pkgs, ... }:
{
  imports = [ ../shared/nix.nix ];

  ids.gids.nixbld = 350;

  nix = {
    package = pkgs.lixPackageSets.latest.lix;

    settings = {
      trusted-users = [
        "root"
        config.system.primaryUser
        "@admin"
      ];
      extra-substituters = [
        "https://cache.lix.systems"
        "https://nix-community.cachix.org"
      ];
      extra-trusted-public-keys = [
        "cache.lix.systems:aBnZUw8zA7H35Cz2RyKFVs3H4PlGTLawyY5KRbvJR8o="
        "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      ];
    };
    # Flakes only: drops /nix/var/nix/profiles/per-user/root/channels from NIX_PATH.
    # nixpkgs=flake:nixpkgs is still added by nixpkgs.flake.setNixPath.
    channel.enable = false;
    gc.automatic = true;

    # NixOS VM registered as a remote builder, for building Linux configs
    # (devcontainers) from macOS. Runs on Virtualization.framework (vz) and
    # builds x86_64-linux through Rosetta, which must be installed on the host.
    # The VM image is cached on cache.nixos.org; these sizes only change its
    # darwin-side launch script.
    linux-builder = {
      enable = true;
      package = pkgs.darwin.linux-builder-vz;
      systems = [
        "aarch64-linux"
        "x86_64-linux"
      ];
      # Wipe the VM's store on each restart; results are copied back anyway.
      ephemeral = true;
      maxJobs = 4;
      # Compressed swap in RAM: big Rust crates (e.g. mise at opt-level=3)
      # otherwise get OOM-killed, since the VM has no swap. Changes the guest
      # image, so it's built by the builder itself rather than fetched.
      config.zramSwap.enable = true;
      config.virtualisation = {
        cores = 8;
        # memorySize is set per host.
        darwin-builder.diskSize = 64 * 1024;
      };
    };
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
