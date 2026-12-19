{ config, lib, ... }:

let
  dotfiles = "${config.home.homeDirectory}/nixos-dotfiles";
  link = path: config.lib.file.mkOutOfStoreSymlink "${dotfiles}/${path}";

  # Symlink each .desktop file individually so apps (e.g. Wispr Flow, Brave)
  # can still manage their own files and mimeapps.list in ~/.local/share/applications.
  desktopFiles = builtins.filter
    (name: lib.hasSuffix ".desktop" name)
    (builtins.attrNames (builtins.readDir ./dotlocal/share/applications));
in
{
  home.username = "sushi";
  home.homeDirectory = "/home/sushi";
  home.stateVersion = "25.05";

  programs.home-manager.enable = true;

  # Mutable out-of-store symlinks: edits apply immediately without rebuilding
  # and tools that write into these directories (e.g. wallpaper script, lazy.nvim,
  # Wispr Flow installer) keep working normally.
  xdg.configFile = {
    alacritty.source = link "dotconfig/alacritty";
    hypr.source = link "dotconfig/hypr";
    imv.source = link "dotconfig/imv";
    nvim.source = link "dotconfig/nvim";
    rofi.source = link "dotconfig/rofi";
    swaync.source = link "dotconfig/swaync";
    waybar.source = link "dotconfig/waybar";
  };

  xdg.dataFile = builtins.listToAttrs (map (name: {
    name = "applications/${name}";
    value.source = link "dotlocal/share/applications/${name}";
  }) desktopFiles);

  # Declarative Git config (matches existing ~/.gitconfig)
  programs.git = {
    enable = true;
    userName = "Sushil Thakur";
    userEmail = "thesusheelthakur@gmail.com";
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
