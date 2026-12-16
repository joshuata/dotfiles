# SSH client config. Machine-local hosts go in the unmanaged ~/.ssh/config.local.
{
  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    # Optional; its values take precedence over the ones here.
    includes = [ "config.local" ];
    settings."*" = {
      # Share one connection per user/host/port. %C is a fixed-length hash,
      # which keeps the socket path under the macOS 104-byte limit.
      ControlMaster = "auto";
      ControlPath = "~/.ssh/master-%C";
      ControlPersist = "10m";
    };
  };
}
