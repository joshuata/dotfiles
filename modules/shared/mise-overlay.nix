# TEMPORARY: mise from upstream until nixpkgs-unstable has >= 2026.12.2.
# The assert fails the build once nixpkgs catches up; then delete this file
# and its imports in modules/darwin/default.nix and modules/home/standalone.nix.
{ lib, ... }:
{
  nixpkgs.overlays = [
    (final: prev: {
      mise =
        assert lib.assertMsg (lib.versionOlder prev.mise.version "2026.12.2")
          "nixpkgs now has mise ${prev.mise.version}: remove modules/shared/mise-overlay.nix";
        prev.mise.overrideAttrs (
          finalAttrs: old: {
            version = "2026.12.2";
            src = final.fetchFromGitHub {
              owner = "jdx";
              repo = "mise";
              tag = "v${finalAttrs.version}";
              hash = "sha256-p3X7UW/d4jzUqgce7XdpAU6GCRr/18uujXYFqkkJ+Ng=";
            };
            cargoHash = "sha256-2KtJQ5Jwt+zVUZuMcaljDJuKPApiOlTpyftCDRJ7HWE=";
            # Walks up from $TMPDIR and finds the sandbox's vendored-sources
            # cargo config ([source.crates-io] replace-with), which it reads as
            # a non-crates.io registry.
            checkFlags = (old.checkFlags or [ ]) ++ [
              "--skip"
              "backend::cargo::native_binstall::tests::cargo_registry_config_sends_the_install_to_cargo"
              # ownership checks want every path component up to / owned by root or the
              # build user, which the sandbox's user namespace does not show
              "--skip"
              "plugins::system_plugins::tests::"
              "--skip"
              "config::config_file::typed_consent::tests::ownership_checks_each_link_on_the_way"
              "--skip"
              "config::config_file::typed_consent::tests::ownership_checks_the_directories_a_link_leads_through"
              "--skip"
              "sandbox::landlock::tests::test_network_only_sandbox_keeps_reparenting_an_outer_sandbox_allows"
            ];
          }
        );
    })
  ];
}
