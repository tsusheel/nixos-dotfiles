{ config, lib, ... }:

let
  dotfiles = "${config.home.homeDirectory}/nixos-dotfiles";
  link = path: config.lib.file.mkOutOfStoreSymlink "${dotfiles}/${path}";

  # Symlink each .desktop file individually so apps (e.g. Brave)
  # can still manage their own files and mimeapps.list in ~/.local/share/applications.
  desktopFiles = builtins.filter
    (name: lib.hasSuffix ".desktop" name)
    (builtins.attrNames (builtins.readDir ./applications));
in
{
  home.username = "sushi";
  home.homeDirectory = "/home/sushi";
  home.stateVersion = "25.05";
  home.sessionPath = [ "$HOME/.local/bin" ];

  programs.home-manager.enable = true;

  programs.zsh = {
    enable = true;
    oh-my-zsh = {
      enable = true;
      theme = "robbyrussell";
      plugins = [ "git" ];
    };
  };

  programs.direnv = {
    enable = true;
    enableZshIntegration = true;
    nix-direnv.enable = true;
  };

  # Mutable out-of-store symlinks: edits apply immediately without rebuilding
  # and tools that write into these directories (e.g. wallpaper script, lazy.nvim)
  # keep working normally.
  xdg.configFile = {
    alacritty.source = link "config/alacritty";
    hypr.source = link "config/hypr";
    imv.source = link "config/imv";
    nvim.source = link "config/nvim";
    rofi.source = link "config/rofi";
    swaync.source = link "config/swaync";
    waybar.source = link "config/waybar";
  };

  xdg.dataFile = builtins.listToAttrs (map (name: {
    name = "applications/${name}";
    value.source = link "applications/${name}";
  }) desktopFiles);

  # Declarative Git config (matches existing ~/.gitconfig)
  programs.git = {
    enable = true;
    userName = "Sushil Thakur";
    userEmail = "tsusheel.135@gmail.com";
    extraConfig = {
      "credential \"https://github.com\"".helper = [
        ""
        "!/run/current-system/sw/bin/gh auth git-credential"
      ];
      "credential \"https://gist.github.com\"".helper = [
        ""
        "!/run/current-system/sw/bin/gh auth git-credential"
      ];
    };
  };
}
