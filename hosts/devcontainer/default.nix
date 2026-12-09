{ lib, ... }:

{
  imports = [
    ../../profiles/base.nix
  ];

  home.sessionVariables = {
    EDITOR = "code";
  };

  programs = {
    vim = {
      defaultEditor = lib.mkForce false;
    };
  };
}
