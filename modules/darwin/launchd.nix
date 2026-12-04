# Give GUI apps launched by launchd the same PATH as login shells.
#
# `launchctl setenv PATH` (launchd.user.envVariables) is ignored for apps
# started through LaunchServices (Finder, Dock, Spotlight); they take PATH from
# launchd's per-user config instead. `launchctl config user path` writes that
# config (/private/var/db/com.apple.xpc.launchd/config/user.plist) and only
# takes effect after a reboot.
{ config, lib, ... }:
let
  user = config.system.primaryUser;
  # systemPath contains literal $HOME/$USER (e.g. $HOME/.nix-profile); expand
  # them, since launchd does no shell expansion.
  path =
    lib.replaceStrings
      [ "$HOME" "$USER" ]
      [
        config.users.users.${user}.home
        user
      ]
      config.environment.systemPath;
in
{
  system.activationScripts.postActivation.text = ''
    echo "setting launchd user PATH..." >&2
    launchctl config user path ${lib.escapeShellArg path} >/dev/null
  '';
}
