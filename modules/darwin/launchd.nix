# Give GUI apps launched by launchd the same PATH as login shells.
{ config, lib, ... }:
let
  user = config.system.primaryUser;
in
{
  # nix-darwin runs `launchctl setenv PATH '<value>'`, so the $HOME/$USER in
  # systemPath (e.g. $HOME/.nix-profile) would stay literal; expand them here.
  launchd.user.envVariables.PATH =
    lib.replaceStrings
      [ "$HOME" "$USER" ]
      [ config.users.users.${user}.home user ]
      config.environment.systemPath;
}
