{ config, pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
  ];

  # Boot & hardware
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  hardware.graphics.enable = true;
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = false;
  };

  # Time & locale
  time.timeZone = "Asia/Kolkata";
  i18n.defaultLocale = "en_IN.UTF-8";
  i18n.supportedLocales = [
    "C.UTF-8/UTF-8"
    "en_US.UTF-8/UTF-8"
    "en_IN/UTF-8"
  ];
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_IN.UTF-8";
    LC_IDENTIFICATION = "en_IN.UTF-8";
    LC_MEASUREMENT = "en_IN.UTF-8";
    LC_MONETARY = "en_IN.UTF-8";
    LC_NAME = "en_IN.UTF-8";
    LC_NUMERIC = "en_IN.UTF-8";
    LC_PAPER = "en_IN.UTF-8";
    LC_TELEPHONE = "en_IN.UTF-8";
    LC_TIME = "en_IN.UTF-8";
  };

  # Networking & remote access
  networking.hostName = "nixos";
  networking.networkmanager.enable = true;
  networking.firewall.trustedInterfaces = [ "tailscale0" ];

  services.tailscale.enable = true;
  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = true; # disable once SSH keys are set up
      PermitRootLogin = "no";
    };
  };

  # Desktop & display manager
  services.xserver = {
    enable = true;
    xkb = {
      layout = "us";
      variant = "";
    };
  };
  services.displayManager.sddm = {
    enable = true;
    theme = "elarun";
  };
  services.displayManager.defaultSession = "hyprland";

  programs.hyprland.enable = true;
  services.hypridle.enable = true;
  services.blueman.enable = true;

  # Automounting and virtual filesystems for Nautilus
  services.udisks2.enable = true;
  services.gvfs.enable = true;

  xdg.portal = {
    enable = true;
    extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
  };

  # Audio
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
    jack.enable = true;
  };

  # Power management (TLP manages CPU scaling and BAT0 charge thresholds)
  services.tlp = {
    enable = true;
    settings = {
      START_CHARGE_THRESH_BAT0 = 40;
      STOP_CHARGE_THRESH_BAT0 = 80;
      CPU_SCALING_GOVERNOR_ON_AC = "performance";
      CPU_SCALING_GOVERNOR_ON_BAT = "powersave";
    };
  };

  # Virtualisation
  virtualisation.docker.enable = true;
  users.extraGroups.docker.members = [ "sushi" ];

  # User & shell
  programs.zsh.enable = true;
  users.defaultUserShell = pkgs.zsh;

  users.users.sushi = {
    isNormalUser = true;
    description = "Sushil Thakur";
    extraGroups = [ "networkmanager" "wheel" "video" "audio" "disk" "storage" ];
  };

  # Environment variables
  environment.sessionVariables = {
    NIXOS_OZONE_WL = "1"; # Wayland support for Electron/Chromium apps
  };

  environment.variables = {
    XCURSOR_THEME = "capitaine-cursors";
    XCURSOR_SIZE = "24";
    GTK_THEME = "Adwaita-dark";
  };

  # Fonts
  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
    font-awesome
  ];

  # Nix settings
  nixpkgs.config.allowUnfree = true;

  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
    auto-optimise-store = true;
  };

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };

  # Allow running unpatched dynamically linked binaries (e.g. agy)
  programs.nix-ld.enable = true;

  # System packages
  environment.systemPackages = with pkgs; [
    # Desktop & Wayland
    ghostty
    waybar
    rofi-wayland
    swww # wallpaper daemon
    swaynotificationcenter
    hyprlock
    hyprshot
    hyprpolkitagent # polkit auth agent for GUI actions (e.g. Nautilus)
    capitaine-cursors
    gnome-themes-extra
    nautilus
    networkmanagerapplet
    brightnessctl
    pavucontrol
    alsa-utils
    playerctl # Hyprland media keys
    wl-clipboard
    xdg-utils

    # CLI & system utilities
    git
    gh
    lazygit
    tmux
    curl
    wget
    fzf
    jq
    ripgrep
    fd
    unzip
    htop
    sysstat # mpstat for Waybar per-core CPU tooltip
    util-linux # cal for Waybar clock popup
    inetutils # telnet
    dmidecode # BIOS/hardware info
    wireguard-tools

    # Neovim & build essentials
    neovim
    gcc # Treesitter parsers and LuaSnip builds
    gnumake # telescope-fzf-native and LuaSnip builds
    lua-language-server
    stylua

    # Languages & databases
    go
    nodejs_24
    python3
    python3Packages.jupyterlab
    python3Packages.ipykernel
    python3Packages.pip
    postgresql
    dbeaver-bin
    postman

    # Apps & media
    brave
    vscodium
    vlc
    imv
    webcamoid
    remmina # RDP client
    libreoffice
    texlive.combined.scheme-medium # LaTeX (resume)
  ];

  # Keep at the NixOS release version this system was originally installed with.
  system.stateVersion = "25.05";
}
