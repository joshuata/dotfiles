{ lib, ... }:

{
  imports = [
    ../../profiles/base.nix
  ];

  # Containers have no systemd and no Attic token; only pull from the cache.
  my.attic.push = false;

  home.sessionVariables = {
    EDITOR = "code";
  };

  programs = {
    vim = {
      defaultEditor = lib.mkForce false;
    };
  };
}
