# Push new builds to the Attic cache from standalone home-manager machines;
# options are in modules/shared/attic.nix. Macs use modules/darwin/attic.nix.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.attic;
in
{
  systemd.user.services.attic-watch-store = lib.mkIf (cfg.enable && cfg.push) {
    Unit = {
      Description = "Push new store paths to the Attic cache";
      # Retry forever, e.g. until the server is reachable.
      StartLimitIntervalSec = 0;
    };
    Service = {
      ExecStart = "${lib.getExe pkgs.attic-client} watch-store ${cfg.serverName}:${cfg.cache}";
      Restart = "always";
      RestartSec = 60;
    };
    Install.WantedBy = [ "default.target" ];
  };
}
