{ config, pkgs, ... }:

{
  programs = {
    vim = {
      enable = true;
      defaultEditor = true;
      packageConfigurable = pkgs.vim;
      extraConfig = builtins.readFile ./baseinit.vim;
      plugins = with pkgs.vimPlugins; [
        YankRing-vim
        catppuccin-vim
        vim-indent-guides
      ];
    };
  };
}
