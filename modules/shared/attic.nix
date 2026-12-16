# Attic binary cache: options and substituter, for nix-darwin and standalone
# home-manager alike. The services that push new builds are in
# modules/darwin/attic.nix and modules/home/attic.nix.
#
# To turn it on everywhere, set this in ./nix.nix (or per host in its default.nix):
#   my.attic = {
#     enable = true;
#     endpoint = "https://attic.example.com";
#     cache = "main";
#     publicKey = "main:...";  # from `attic cache info main`
#   };
# Pushing also needs a token on each machine, kept out of the Nix store in
# ~/.config/attic/config.toml:
#   $ attic login attic https://attic.example.com <token>
{ config, lib, ... }:
let
  cfg = config.my.attic;
in
{
  options.my.attic = {
    enable = lib.mkEnableOption "the Attic binary cache";

    endpoint = lib.mkOption {
      type = lib.types.str;
      example = "https://attic.example.com";
      description = "URL of the Attic server, without the cache name.";
    };

    cache = lib.mkOption {
      type = lib.types.str;
      example = "main";
      description = "Name of the cache to pull from and push to.";
    };

    publicKey = lib.mkOption {
      type = lib.types.str;
      example = "main:AAAA...=";
      description = "Public key the cache signs with, as shown by `attic cache info`.";
    };

    serverName = lib.mkOption {
      type = lib.types.str;
      default = "attic";
      description = "Local name the server was given in `attic login`.";
    };

    push = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Whether to upload new store paths in the background as they are built.";
    };
  };

  config.nix.settings = lib.mkIf cfg.enable {
    extra-substituters = [ "${lib.removeSuffix "/" cfg.endpoint}/${cfg.cache}" ];
    extra-trusted-public-keys = [ cfg.publicKey ];
    # Give up quickly when the server is unreachable, e.g. off its network.
    connect-timeout = 5;
  };
}
