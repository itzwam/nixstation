# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ config, lib, ... }:
let
  sources = import ./npins;
  pkgsConfig = {
    allowUnfree = true;

    packageOverrides = pkgs: {
      steam = pkgs.steam.override {
        extraPkgs =
          pkgs: with pkgs; [
            xorg.libXcursor
            xorg.libXi
            xorg.libXinerama
            xorg.libXScrnSaver
            libpng
            libpulseaudio
            libvorbis
            stdenv.cc.cc.lib
            libkrb5
            keyutils
          ];
      };
    };
  };
  lanzaboote = import sources.lanzaboote { inherit pkgs; };
  pkgs = import sources.nixpkgs {
    # sources.nixpkgs {
    inherit (config.nixpkgs) overlays localSystem crossSystem;
    config = config.nixpkgs.config // pkgsConfig;
    # overlays = [];
  };
  pkgsUnstable = import sources.unstable {
    # sources.nixpkgs {
    inherit (config.nixpkgs) overlays localSystem crossSystem;
    config = config.nixpkgs.config // pkgsConfig;
    # overlays = [];
  };
in
{
  imports = [
    ./patchedModules

    ./hardware-configuration.nix
    ./nvidia-configuration.nix

    ./nixConfig.nix
    ./xServer
    ./home

    # External
    "${sources.home-manager}/nixos"
    lanzaboote.nixosModules.lanzaboote
  ];

  nixpkgs.overlays = [
    (final: prev: { unstable = pkgsUnstable; })
    (final: prev: {
      # opencode = prev.opencode.overrideAttrs (
      #   finalAttrs: prevAttrs: {
      #     version = "1.14.18";
      #   }
      # );
    })
    (final: prev: {
      ollama = prev.ollama.overrideAttrs (
        finalAttrs: prevAttrs: {
          # version = "0.21.0";

          # src = prev.fetchFromGitHub {
          #   owner = "ollama";
          #   repo = "ollama";
          #   tag = "v${finalAttrs.version}";
          #   hash = "sha256-o6jjn9VyLRwD1wFoUv8nNwf5QC6TOVipmMrcHtikNjI=";
          # };

          # vendorHash = "sha256-rKRRcwmon/3K2bN7iQaMap5yNYKMCZ7P0M1C2hv4IlQ=";

          doCheck = false;
        }
      );
    })
  ];

  _module.args = {
    inherit sources;
    pkgs = lib.mkForce pkgs;
    pkgsUnstable = lib.mkForce pkgsUnstable;
    lib = lib.mkForce pkgs.lib;
  };

  # Bootloader.
  boot.loader.systemd-boot = {
    enable = lib.mkForce false;
    # enable = true;
    consoleMode = "auto";
    # bootCounting = {
    #   enable = true;
    #   trials = 2;
    # };
    netbootxyz.enable = true;
  };

  boot.lanzaboote = {
    enable = true;
    # enrollKeys = true;
    pkiBundle = "/var/lib/sbctl";
    configurationLimit = 5;
  };
  services.fwupd.enable = true;

  services.openssh = {
    enable = true;
    openFirewall = true;
  };

  # zramSwap = {
  #   enable = true;
  #   memoryPercent = 35;
  # };

  boot.swraid = {
    enable = true;
    # mdadmConf = mdadmconfigfile;
  };

  boot.loader.efi.canTouchEfiVariables = true;
  boot.initrd.systemd.enable = true;

  # Quiet boot
  boot.kernelParams = [
    "quiet"
    "panic=1"
    "stage1panic=1"
  ];
  boot.consoleLogLevel = lib.mkDefault 0;

  systemd.watchdog.runtimeTime = "30s";

  # tmpFS on /tmp
  boot.tmp.useTmpfs = lib.mkDefault true;

  programs.command-not-found.enable = false;
  services.urserver.enable = false;

  networking.hostName = "maison"; # Define your hostname.
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Enable networking
  networking.networkmanager.enable = true;

  # Set your time zone.
  time.timeZone = "Europe/Paris";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "fr_FR.UTF-8";
    LC_IDENTIFICATION = "fr_FR.UTF-8";
    LC_MEASUREMENT = "fr_FR.UTF-8";
    LC_MONETARY = "fr_FR.UTF-8";
    LC_NAME = "fr_FR.UTF-8";
    LC_NUMERIC = "fr_FR.UTF-8";
    LC_PAPER = "fr_FR.UTF-8";
    LC_TELEPHONE = "fr_FR.UTF-8";
    LC_TIME = "fr_FR.UTF-8";
  };

  services.hardware.openrgb.enable = true;
  services.ollama = {
    enable = true;
    package = pkgsUnstable.ollama;
    # acceleration = "cuda";
  };

  services.netdata = {
    enable = true;
    config = {
      global = {
        "memory mode" = "ram";
        "debug log" = "none";
        "access log" = "none";
        "error log" = "syslog";
      };
    };
  };

  # Enable CUPS to print documents.
  services.printing.enable = true;

  # Enable sound with pipewire.
  # sound.enable = true;
  hardware.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    # If you want to use JACK applications, uncomment this
    #jack.enable = true;

    # use the example session manager (no others are packaged yet so this is enabled by default,
    # no need to redefine it in your config for now)
    #media-session.enable = true;
  };

  # Enable touchpad support (enabled default in most desktopManager).
  # services.xserver.libinput.enable = true;

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.toinux = {
    isNormalUser = true;
    description = "toinux";
    extraGroups = [
      "users"
      "audio"
      "disk"
      "docker"
      "input"
      "networkmanager"
      "wheel"
    ];
    packages = with pkgs; [
      # gitkraken
      fzf
      # ripgrep
      cloc
      flatpak
      # gnome-software
      # vscode
      # prismlauncher
      # heroic
      # gamescope
      #  thunderbird
    ];
  };
  # programs.steam.enable = true;

  virtualisation.docker = {
    enable = true;

    # storageDriver = "btrfs";
  };

  programs.git.enable = true;
  programs.nix-ld.enable = true;

  # Allow unfree packages
  nixpkgs.config = pkgsConfig;

  console.earlySetup = true;

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [
    refind
    sbctl
    efibootmgr

    vim # Do not forget to add an editor to edit configuration.nix! The Nano editor is also installed by default.
    tree
    tmux
    ncdu
    htop
    pv
    nixfmt-rfc-style
    (pkgsUnstable.discord.override {
      withOpenASAR = false;
      withVencord = true; # can do this here too
    })
    # pcsx2
    # retroarchFull
    trayscale
    door-knocker
    nixd
    npins
    # npins
    piper
    usbutils
    # kitty
    nvtopPackages.nvidia
    pkgsUnstable.chromium
    pkgsUnstable.opencode
    pkgsUnstable.pi-coding-agent
  ];

  programs.chromium =
    let
      commonExtensions = [
        "eimadpbcbfnmbkopoojfekhnkhdbieeh" # dark reader
        "aeblfdkhhhdcdjpifhhbdiojplfjncoa" # 1Password
        # "gcbommkclmclpchllfjekcdonpmejbdp" # https everywhere
        "ddkjiahejlhfcafbddmgiahcphecmpfh" # ublock origin lite
      ];
    in
    {
      enable = true;
      enablePlasmaBrowserIntegration = true;

      extensions = commonExtensions ++ [
        # Additional extensions not enabled in incognito window
      ];

      extraOpts = {
        MandatoryExtensionsForIncognitoNavigation = commonExtensions;
        RestoreOnStartup = 1;
        # "ExtensionSettings" = lib.genAttrs commonExtensions (_: {
        #   incognito = "split";
        # });
      };
    };

  hardware.bluetooth.input = {
    General = {
      UserspaceHID = true;
    };
  };

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.

  # Password manager
  programs._1password-gui.enable = true;
  programs._1password.enable = true;

  # Disk manager
  programs.partition-manager.enable = true;

  # Network stuff
  programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # List services that you want to enable:

  # FlatPak
  services.flatpak.enable = true;
  services.tailscale = {
    enable = true;
    useRoutingFeatures = "client";
  };

  # Enable the OpenSSH daemon.
  # services.openssh.enable = true;

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # Versions Dump
  environment.etc."current-system-packages".text =
    let
      getName = (p: if p ? name then "${p.name}" else "${p}");
      packages = builtins.map getName config.environment.systemPackages;
      sortedUnique = builtins.sort builtins.lessThan (lib.unique packages);
      formatted = builtins.concatStringsSep "\n" sortedUnique;
    in
    formatted;

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "23.11"; # Did you read the comment?
}
