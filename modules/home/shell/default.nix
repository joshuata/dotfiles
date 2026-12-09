{
  config,
  pkgs,
  lib,
  ...
}:

{
  programs = {
    zoxide.enable = true;
    starship = {
      enable = true;
      settings = builtins.fromTOML (builtins.readFile ./starship.toml);
    };
    atuin = {
      enable = true;
      # Threads capture (AI agent sessions) requires the daemon.
      daemon.enable = true;
      settings = {
        enter_accept = false;
        inline_height = 20;
        threads.enabled = true;
      };
    };
    zsh = {
      enable = true;
      enableCompletion = true;
      autosuggestion.enable = true;
      dotDir = "${config.xdg.configHome}/zsh";
      completionInit = "autoload -U compinit && compinit -d \"${config.xdg.cacheHome}/zsh/zcompdump\"";
      history = {
        append = true;
        path = "${config.xdg.dataHome}/zsh/history";
      };
      initContent = lib.mkOrder 1200 (builtins.readFile ./zshconfig.zsh);
    };
    tmux = {
      enable = true;
      prefix = "C-a";
      terminal = "tmux-256color";
      keyMode = "vi";
      plugins = with pkgs.tmuxPlugins; [
        vim-tmux-navigator
        catppuccin
        yank
      ];
      extraConfig = ''
        bind C-l send-keys 'C-l'
      '';
    };
  };

  home.shell.enableShellIntegration = true;
}
