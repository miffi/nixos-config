# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

{ config, lib, pkgs, ... }:

{
  imports =
    [ # Include the results of the hardware scan.
      ./hardware-configuration.nix
    ];

  nixpkgs.overlays = [ (final: prev: {
    inherit (prev.lixPackageSets.stable)
      nixpkgs-review
      nix-eval-jobs
      nix-fast-build
      colmena;
  }) ];

  nix.package = pkgs.lixPackageSets.stable.lix;

  # Use the systemd-boot EFI boot loader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  boot.initrd.luks.devices.cryptroot.device = "/dev/disk/by-uuid/d4e5383c-6f27-4c80-b983-85c1661a66bd";                 

  # Use latest kernel.
  boot.kernelPackages = pkgs.linuxPackages_latest;

  networking.hostName = "spring"; # Define your hostname.

  # Configure network connections interactively with nmcli or nmtui.
  networking.networkmanager = {
    enable = true;
    dns = lib.mkForce "none";
  };

  virtualisation.podman = {
    enable = true;
    dockerCompat = true;   # adds a `docker` command that runs podman, handy for scripts
    defaultNetwork.settings.dns_enabled = true;
  };
  # For rootless kubernetes
  systemd.services."user@".serviceConfig.Delegate = "cpu cpuset io memory pids";
  boot.kernelModules = [ "ip_tables" "iptable_nat" "ip6_tables" "ip6table_nat" ];

  networking.nameservers = [
    "1.1.1.3#family.cloudflare-dns.com"
    "1.0.0.3#family.cloudflare-dns.com"
    "2606:4700:4700::1113#family.cloudflare-dns.com"
    "2606:4700:4700::1003#family.cloudflare-dns.com"
  ];


  # You might need to temporarily remove strict dns-over-TLS. This might be
  # necessary for captive portals or printers. Use the command below.
  # ```
  # sudo resolvectl dnsovertls <iface> no
  # ```
  services.resolved = {
    enable = true;
    settings.Resolve = {
      DNSOverTLS = "true";
      DNSSEC = "false";
      Domains = [ "~." ];
      FallbackDns = [ ];
    };
  };

  # Set your time zone.
  time.timeZone = "Asia/Dhaka";


  # Select internationalisation properties.
  i18n.defaultLocale = "en_SG.UTF-8";
  # console = {
  #   font = "Lat2-Terminus16";
  #   keyMap = "us";
  #   useXkbConfig = true; # use xkb.options in tty.
  # };

  # Enable the X11 windowing system.
  # services.xserver.enable = true;

  # Configure keymap in X11
  # services.xserver.xkb.layout = "us";
  # services.xserver.xkb.options = "eurosign:e,caps:escape";

  # Enable CUPS to print documents.
  # services.printing.enable = true;

  # Enable sound.
  # services.pulseaudio.enable = true;
  # OR
  services.pipewire = {
    enable = true;
    pulse.enable = true;
  };
  services.upower.enable = true;

  powerManagement.enable = true;
  services.tlp = {
    enable = true;
    settings = {
      CPU_SCALING_GOVERNOR_ON_AC = "performance";
      CPU_SCALING_GOVERNOR_ON_BAT = "powersave";

      CPU_ENERGY_PERF_POLICY_ON_BAT = "power";
      CPU_ENERGY_PERF_POLICY_ON_AC = "performance";

      CPU_MIN_PERF_ON_AC = 0;
      CPU_MAX_PERF_ON_AC = 100;
      CPU_MIN_PERF_ON_BAT = 0;
      CPU_MAX_PERF_ON_BAT = 20;

      # Optional helps save long term battery health
      START_CHARGE_THRESH_BAT0 = 40; # 40 and below it starts to charge
      STOP_CHARGE_THRESH_BAT0 = 80;  # 80 and above it stops charging
    };
  };

  # Enable touchpad support (enabled default in most desktopManager).
  # services.libinput.enable = true;

  # Compatibility with the previous debian system.
  users.groups.max.gid = 1000;

  users.users.max = {
    group = "max";
    isNormalUser = true;
    uid = 1000;
    extraGroups = [ "input" "wheel" "networkmanager" ];
    shell = pkgs.fish;
  };

  programs.fish.enable = true;
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };

  programs.kdeconnect.enable = true;

  environment.systemPackages = with pkgs; [
    ghostty
    noctalia
    brightnessctl
    catppuccin-cursors.mochaDark
    wl-clipboard

    neovim
    zed-editor
    just
    git
    jujutsu
    chezmoi
    xdg-user-dirs

    file
    pciutils
    usbutils
    jq
    ghostscript
    tree
    libqalculate
    ouch-rar
    nh
    numbat
    btop
    xwayland-satellite
    ripgrep

    kind

    cmus
    zathura
    qbittorrent
    (mpv.override { scripts = [ mpvScripts.mpris ]; })
    newsboat

    uv
    python3

    discord
    claude-code
    osu-lazer-bin
  ];

  programs.firefox.enable = true;
  programs.niri.enable = true;
  programs.uwsm.enable = true;

  hardware.bluetooth.enable = true;
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
    extraPackages = with pkgs; [
      intel-media-driver
      vpl-gpu-rt
    ];
  };
  programs.steam = {
    enable = true;
  };

  
  services.udev.extraHwdb = ''
evdev:atkbd:dmi:*
    KEYBOARD_KEY_3a=esc
    KEYBOARD_KEY_38=leftmeta
    KEYBOARD_KEY_db=leftalt
    '';

  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  # List packages installed in system profile.
  # You can use https://search.nixos.org/ to find more packages (and options).
  # environment.systemPackages = with pkgs; [
  #   vim # Do not forget to add an editor to edit configuration.nix! The Nano editor is also installed by default.
  #   wget
  # ];

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  # services.openssh.enable = true;

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # Copy the NixOS configuration file and link it from the resulting system
  # (/run/current-system/configuration.nix). This is useful in case you
  # accidentally delete configuration.nix.
  # system.copySystemConfiguration = true;

  # This option defines the first version of NixOS you have installed on this particular machine,
  # and is used to maintain compatibility with application data (e.g. databases) created on older NixOS versions.
  #
  # Most users should NEVER change this value after the initial install, for any reason,
  # even if you've upgraded your system to a new NixOS release.
  #
  # This value does NOT affect the Nixpkgs version your packages and OS are pulled from,
  # so changing it will NOT upgrade your system - see https://nixos.org/manual/nixos/stable/#sec-upgrading for how
  # to actually do that.
  #
  # This value being lower than the current NixOS release does NOT mean your system is
  # out of date, out of support, or vulnerable.
  #
  # Do NOT change this value unless you have manually inspected all the changes it would make to your configuration,
  # and migrated your data accordingly.
  #
  # For more information, see `man configuration.nix` or https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion .
  system.stateVersion = "26.11"; # Did you read the comment?

}

