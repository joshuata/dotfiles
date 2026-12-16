# Nix settings shared by nix-darwin and standalone home-manager; both expose
# the same `nix.settings` option.
{
  imports = [ ./attic.nix ];

  my.attic = {
    enable = true;
    endpoint = "https://nix-cache.mediamanager.home.joshasplund.com";
    cache = "home";
    publicKey = "home:ArFWccTV8f34QqZiKgvkmNSY8O/py0wmZEi2FtODNZU=";
  };

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];
}
