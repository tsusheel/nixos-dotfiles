# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ config, pkgs, ... }:

{
  imports =
    [ 
      # Include the results of the hardware scan.
      ./hardware-configuration.nix
    ];

  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  networking.hostName = "nixos"; # Define your hostname.

  # Enable networking
  networking.networkmanager.enable = true;

  # Enable Docker
  virtualisation.docker.enable = true;
  users.extraGroups.docker.members = [ "sushi" ];

  # Set your time zone.
  time.timeZone = "Asia/Kolkata";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_IN";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_IN";
    LC_IDENTIFICATION = "en_IN";
    LC_MEASUREMENT = "en_IN";
    LC_MONETARY = "en_IN";
    LC_NAME = "en_IN";
    LC_NUMERIC = "en_IN";
    LC_PAPER = "en_IN";
    LC_TELEPHONE = "en_IN";
    LC_TIME = "en_IN";
  };

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  # Enable Hyprland
  services.xserver.enable = true;
  programs.hyprland.enable = true;
  services.displayManager.sddm.enable = true;
  services.displayManager.sddm.theme = "elarun";
  services.displayManager.defaultSession = "hyprland";
  
  # Enable Hypridle
  services.hypridle.enable = true;

  # Enabling for nautilus
  services.udisks2.enable = true;
  services.gvfs.enable = true;

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.sushi = {
    isNormalUser = true;
    description = "Sushil Thakur";
    extraGroups = [ "networkmanager" "wheel" "video" "audio" "disk" "storage" ];
  };

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [
    wget # ineed
    waybar # ineed
    ghostty # terminal
    lazygit # git TUI
    rofi-wayland # ineed for menu
    swww # ineed for wallpapers
    networkmanagerapplet # ineed for wifi
    brightnessctl # ineed for adjusting brightness
    pavucontrol # ineed for audio input output
    alsa-utils # ineed for audio input output
    wl-clipboard
    xdg-utils
    brave # ineed
    git # ineed
    curl # ineed
    neovim # ineed
    hyprlock # ineed
    hyprshot # ineed
    capitaine-cursors # ineed
    nautilus # ineed
    hyprpolkitagent # ineed for nautilus
    gnome-themes-extra # ineed for themes
    util-linux # ineed for calendar
    fzf # ineed for fuzzy finding
    jq # ineed for json querying
    htop # ineed for checking processes
    vlc # ineed as a media player
    sysstat # ineed for cpu core details
    tmux # ineed
    imv # ineed as image viewer
    swaynotificationcenter # ineed for notification
    stylua # ineed for nvim config
    gcc # ineed for nvim config and could be used even elsewhere
    unzip # ineed for nvim config
    gnumake # ineed for nvim config
    lua-language-server # ineed for nvim lua config
    ripgrep # ineed for nvim config
    fd # ineed for nvim config
    webcamoid # ineed for web cam
    nodejs_24 # ineed for development
    playerctl # media keys in hyprland
    inetutils # ineed for telnet
    postgresql # ineed for psql
    postman # ineed for postman
    dbeaver-bin # ineed for database client
    python3 # ineed for python
    python3Packages.jupyterlab # ineed for jupyter notebook
    python3Packages.ipykernel # ineed to run python in jupyter notebook
    python3Packages.pip # ineed for python packages
    texlive.combined.scheme-medium # ineed for LaTeX
    vscodium # ineed for open source vs code without telemetry (for LaTeX Workshop extension)
    libreoffice # ineed for office suite
    dmidecode # ineed to read information about your system's hardware from the BIOS
    wireguard-tools # ineed for vpn
    remmina # ineed for rdp
    gh # ineed for github cli
    go # ineed for golang
  ];

  # Tailscale + only trust Tailscale traffic (keeps ports closed on LAN/public)
  services.tailscale.enable = true;
  networking.firewall.trustedInterfaces = [ "tailscale0" ];

  # Terminal fallback over Tailscale
  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = true; # consider disabling after adding SSH keys
      PermitRootLogin = "no";
    };
  };

  # enable tlp for power management
  services.tlp = {
    enable = true;
    settings = {
      # Example charging thresholds (if supported by your laptop)
      START_CHARGE_THRESH_BAT0 = 40;
      STOP_CHARGE_THRESH_BAT0  = 80;

      # Optional power saving tweaks
      CPU_SCALING_GOVERNOR_ON_AC = "performance";
      CPU_SCALING_GOVERNOR_ON_BAT = "powersave";
    };
  };

  xdg.portal = {
    enable = true;
    extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
  };

  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
    font-awesome
  ];

  programs.zsh.enable = true;
  users.defaultUserShell = pkgs.zsh;

  # Set environment variables
  environment.sessionVariables = {
    NIXOS_OZONE_WL = "1";
  };

  environment.variables = {
    XCURSOR_THEME = "capitaine-cursors";
    XCURSOR_SIZE = "24";
    GTK_THEME = "Adwaita-dark";
  };

  # Enable pipewire for audio
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
    jack.enable = true;
  };

  # For input and hardware acceleration
  hardware.graphics.enable = true;

  hardware.bluetooth.enable = true;
  hardware.bluetooth.powerOnBoot = false;
  services.blueman.enable = true;

  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
    auto-optimise-store = true;
  };

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "25.05"; # Did you read the comment?

}
