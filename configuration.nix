# jkbinf's nixos server configuration

{ config, pkgs, ... }:

{
  imports =
    [ # Include the results of the hardware scan.
      ./hardware-configuration.nix
    ];


  # Bootloader. (grub)
  boot.loader.systemd-boot.enable = false;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.grub.enable = true;
  boot.loader.grub.efiSupport = true;
  boot.loader.grub.device = "nodev";
  boot.loader.grub.useOSProber = true;
  boot.loader.grub.configurationLimit = 2;

  # not required, unless u're a lazy shit that can't setup filezilla
  boot.supportedFilesystems = [ "ntfs" ];

  # ssh, usually used when headless and for sftp on filezilla
  services.openssh.enable = true;
  services.openssh.settings.PasswordAuthentication = true;
  services.openssh.settings.KbdInteractiveAuthentication = true;

  # hostname, well no shit
  networking.hostName = "optiplex"; # Define your hostname.
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Enable networking
  networking.networkmanager.enable = true;

  # Set your time zone.
  time.timeZone = "Europe/London";

  services.getty.autologinUser = "optiplex"; # autologin on boot, so it works while headless :exploding_emoji:

  # woah bash alias cuz no ones typing sudo nixos-rebuild switch --upgrade to upgrade their shit
  programs.bash.shellAliases = {
    nrs = "sudo nixos-rebuild switch --upgrade";
  };

  # navidrome music path
  systemd.services.navidrome.serviceConfig = {
    BindPaths = [
      "/home/optiplex/music/library:/music" # CHANGE THIS TO YOUR MUSIC FOLDER
    ];
  };


  # NAVIDROME ITSELF

  services.navidrome = {
    enable = true;
    settings.MusicFolder = "/music"; # ALSO CHANGE THIS TO YOUR MUSIC FOLDER
    settings.Port = 4533; # keep this unless you have something else listening on this port.
    settings.Address = "0.0.0.0";

    # LastFM scrobbling
    settings.LastFM.Enabled = true;
    settings.LastFM.ApiKey = "LASTFM API KEY GOES HERE";
    settings.LastFM.Secret = "LASTFM SHARED SECRET GOES HERE";
  };



  # Select internationalisation properties.
  i18n.defaultLocale = "en_GB.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_GB.UTF-8";
    LC_IDENTIFICATION = "en_GB.UTF-8";
    LC_MEASUREMENT = "en_GB.UTF-8";
    LC_MONETARY = "en_GB.UTF-8";
    LC_NAME = "en_GB.UTF-8";
    LC_NUMERIC = "en_GB.UTF-8";
    LC_PAPER = "en_GB.UTF-8";
    LC_TELEPHONE = "en_GB.UTF-8";
    LC_TIME = "en_GB.UTF-8";
  };

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "gb";
    variant = "pl";
  };

  # Configure console keymap
  console.keyMap = "uk";

  # a user account so your server is actually usable
  users.users.optiplex = {
    isNormalUser = true;
    description = "optiplex";
    extraGroups = [ "networkmanager" "wheel" ];
    packages = with pkgs; [];
  };

  # allow non open source wow like woah omg foss anti foss because like malware and shii
  nixpkgs.config.allowUnfree = true;

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [
     # Do not forget to add an editor to edit configuration.nix! The Nano editor is also installed by default.
     wget # idk
     cloudflared # tunnel, configure ts urself
     alacritty # terminal for when ur on smth graphical
  ];

  # cloudflared systemd service so it starts at startup
  systemd.services.cloudflared = {
    description = "Navidrome Cloudflare Tunnel";
    wantedBy = [ "multi-user.target" ];
    after = [ "network-online.target" ];
    wants = [ "network-online.target" ];

    serviceConfig = {
      Type = "simple";
      User = "optiplex";

      ExecStart = "${pkgs.cloudflared}/bin/cloudflared tunnel run navidrome";

      Restart = "always";
      RestartSec = "5s";
    };
  };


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
  networking.firewall.enable = false;

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "25.11"; # Did you read the comment?

}
