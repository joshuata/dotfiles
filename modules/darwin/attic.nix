# Push new builds to the Attic cache; options are in modules/shared/attic.nix.
# A system daemon rather than a user agent, because macOS blocks agents from the
# local network until allowed in Privacy & Security, but exempts launchd daemons.
# Still runs as the user, whose `attic login` token it needs.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.attic;
  user = config.system.primaryUser;
  inherit (config.users.users.${user}) home;
  log = "${home}/Library/Logs/attic-watch-store.log";
in
{
  launchd.daemons.attic-watch-store = lib.mkIf (cfg.enable && cfg.push) {
    command = "${lib.getExe pkgs.attic-client} watch-store ${lib.escapeShellArg "${cfg.serverName}:${cfg.cache}"}";
    environment.HOME = home;
    serviceConfig = {
      UserName = user;
      RunAtLoad = true;
      # Exits if the server is unreachable or there is no token yet; keep retrying.
      KeepAlive = true;
      ThrottleInterval = 60;
      ProcessType = "Background";
      StandardOutPath = log;
      StandardErrorPath = log;
    };
  };
}
