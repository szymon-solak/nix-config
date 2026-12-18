{
  config,
  lib,
  pkgs,
  ...
}:
{
  imports = [
    ./hardware-configuration.nix
    ./stylix.nix
    ../modules/nix-settings.nix
    ../modules/bluetooth.nix
    ../modules/ssh.nix
    ../modules/polkit.nix
    ../modules/podman.nix
  ];

  hardware.asahi.enable = true;
  hardware.apple.touchBar = {
    enable = true;
    package = pkgs.tiny-dfr;
  };

  # Use the systemd-boot EFI boot loader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = false;

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 1w";
  };

  nixpkgs = {
    overlays = [ ];

    config = {
      allowUnfreePredicate = pkg: builtins.elem (lib.getName pkg) [ ];
      permittedInsecurePackages = [ ];
    };
  };

  networking = {
    hostName = "gin";

    networkmanager = {
      enable = true;
      wifi = {
        backend = "iwd";
        powersave = false;
      };
      dns = "systemd-resolved";
      connectionConfig = {
        mdns = 2;
      };
    };

    wireless.iwd = {
      enable = true;
      settings = {
        IPv6.Enabled = true;
        Settings.AutoConnect = true;
      };
    };

    nameservers = [
      "1.1.1.1#one.one.one.one"
      "1.0.0.1#one.one.one.one"
    ];
  };

  services.resolved = {
    enable = true;
    settings.Resolve = {
      Domains = [ "~." ];
      FallbackDNS = [
        "1.1.1.1#one.one.one.one"
        "1.0.0.1#one.one.one.one"
      ];
    };
  };

  services.avahi.enable = true;
  services.avahi.nssmdns4 = true;
  services.avahi.openFirewall = true;

  time.timeZone = "Europe/Warsaw";
  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "pl_PL.UTF-8";
    LC_IDENTIFICATION = "pl_PL.UTF-8";
    LC_MEASUREMENT = "pl_PL.UTF-8";
    LC_MONETARY = "pl_PL.UTF-8";
    LC_NAME = "pl_PL.UTF-8";
    LC_NUMERIC = "pl_PL.UTF-8";
    LC_PAPER = "pl_PL.UTF-8";
    LC_TELEPHONE = "pl_PL.UTF-8";
    LC_TIME = "pl_PL.UTF-8";
  };

  services.devmon.enable = true;
  services.gvfs.enable = true;
  services.udisks2.enable = true;
  services.udev.packages = [
    # pkgs.via
    pkgs.platformio-core.udev
  ];

  # Enable CUPS to print documents.
  services.printing.enable = true;
  services.printing.drivers = [
    pkgs.cups-filters
    pkgs.cups-browsed
    # pkgs.cnijfilter2
  ];

  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
  };
  services.pulseaudio.enable = false;

  programs.uwsm = {
    enable = true;
    waylandCompositors = {
      niri = {
        prettyName = "Niri";
        comment = "Hyprland compositor managed by UWSM";
        binPath = "/run/current-system/sw/bin/niri-session";
      };
    };
  };

  services.greetd = {
    enable = true;
    useTextGreeter = true;
    settings = {
      default_session =
        let
          sessionsDir = "${config.services.displayManager.sessionData.desktops}";
          waylandSessions = "${sessionsDir}/share/wayland-sessions";
        in
        {
          command = "${pkgs.tuigreet}/bin/tuigreet --sessions ${waylandSessions} --remember --remember-user-session --user-menu --user-menu-min-uid 1000 --asterisks --time";
        };
    };
  };

  systemd.services.greetd = {
    after = lib.mkForce [
      "sysinit.target"
      "basic.target"
      "dbus-broker.service"
      "getty@tty1.service"
    ];
    wants = lib.mkForce [ "getty@tty1.service" ];
  };

  boot.initrd.systemd.services.systemd-udevd.serviceConfig.TimeoutStopSec = lib.mkForce "500ms";

  programs.zsh.enable = true;
  environment.pathsToLink = [ "/share/zsh" ];
  programs.nm-applet.enable = true;
  programs.niri.enable = true;
  services.fwupd.enable = true;
  xdg.portal.wlr.enable = true;
  services.tuned.enable = true;
  services.upower.enable = true;

  environment.sessionVariables.NIXOS_OZONE_WL = "1";
	environment.systemPackages = [ pkgs.brightnessctl pkgs.wlr-randr ];

  users.users.szymon = {
    isNormalUser = true;
    description = "szymon";
    extraGroups = [
      "networkmanager"
      "wheel"
      "dialout"
      "adbusers"
      "i2c"
      "plugdev"
      "podman"
      "docker"
    ];
    shell = pkgs.zsh;
    packages = with pkgs; [
      git
      gcc
    ];
  };

  security.sudo.enable = false;
  security.sudo-rs.enable = true;
  security.pam.sshAgentAuth.enable = true;

  system.stateVersion = "26.11"; # Did you read the comment?
}
