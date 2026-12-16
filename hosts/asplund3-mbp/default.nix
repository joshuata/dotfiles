# System-level (nix-darwin) config for this Mac; user config is in home.nix.
{
  homebrew.importBrewfile = ./brewfile.rb;

  nix.linux-builder.config.virtualisation.darwin-builder.memorySize = 32 * 1024;
}
