{ pkgs, lib, ... }: {
  imports = [
    ./8hours.nix
    ./sway-desktop.nix
  ];

  # ---- System packages ----
  environment.systemPackages = with pkgs; [
    git curl wget ripgrep fd btop nvtop pciutils usbutils file
    tree gnumake unzip tree-sitter gcc sbctl neovim
    p7zip btrfs-progs dosfstools exfatprogs ntfs3g gptfdisk parted gparted
    dmidecode ethtool inxi hwinfo smartmontools lshw chntpw mtools
    dnsmasq iptables net-tools wakeonlan wireguard-tools bind inetutils
    wayland-utils wev wtype wl-clipboard
    evtest brightnessctl acpi libva-utils vulkan-tools mesa-demos
    efibootmgr sqlite
    qemu_full
    lsof
    virtiofsd
    firefox
    wireshark
  ];
  fonts.packages = with pkgs; [
    noto-fonts
    noto-fonts-color-emoji
    fira-code
    nerd-fonts.fira-code
    nerd-fonts.jetbrains-mono
    nerd-fonts.iosevka
    nerd-fonts.hack
    nerd-fonts.caskaydia-mono
    nerd-fonts.noto
    nerd-fonts.symbols-only
    dejavu_fonts
    liberation_ttf
    font-awesome
    gyre-fonts
  ];

  # ---- Boot ----
  boot.loader = {
    systemd-boot = {
      enable = false;
      configurationLimit = 5;
    };
    limine = {
      enable = true;
      efiSupport = true;
      maxGenerations = 5;
      secureBoot.enable = true;

      extraEntries = ''
        /Windows 11
            protocol: efi_chainload
            image_path: guid(2e1649f9-653a-4e4a-a834-f2fa94a53ae7):/EFI/Microsoft/Boot/bootmgfw.efi
      '';
    };
    timeout = 10;
    efi.canTouchEfiVariables = true;
  };
  boot = {
    resumeDevice = "/dev/disk/by-uuid/c24b4ce3-d2d4-4d0c-bb28-d31f29dfa40f";
    kernelParams = [ 
    "resume_offset=533760"
    "quiet"
    "splash"
    "loglevel=3"
    ];
    plymouth.enable = true;
  };

  # ---- Secure Boot (Lanzaboote) ----
  boot.lanzaboote = {
    enable = false;
    pkiBundle = "/var/lib/sbctl";
  };

  # ---- Networking ----
  
  networking.nameservers = [
    "1.1.1.1#cloudflare-dns.com"
    "1.0.0.1#cloudflare-dns.com"
  ];

  networking.networkmanager = {
    enable = true;
    dns = "systemd-resolved";
    wifi.macAddress = "stable";
  };

  services.resolved = {
    enable = true;
    settings.Resolve = {
      DNSSEC = "allow-downgrade";
      DNSOverTLS = "opportunistic";
      Domains = [ "~." ];
      FallbackDNS = [
        "9.9.9.9#dns.quad9.net"
        "8.8.8.8#dns.google"
      ];
    };
  };
  networking.firewall.enable = true;

  # ---- Users & shell ----
  programs.fish.enable = true;
  users.users.puchan = {
    isNormalUser = true;
    shell = pkgs.fish;
    extraGroups = [ "wheel" "networkmanager" "docker" "libvirtd" "video" "wireshark"];
  };

  # ---- Nix ----
  nixpkgs.config.allowUnfree = true;
  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
    auto-optimise-store = true;
  };
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 30d";
  };
  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [
      stdenv.cc.cc.lib
      zlib
    ];
  };

  # ---- Security ----
  security.sudo.wheelNeedsPassword = true;
  security.rtkit.enable = true;
  security.polkit.enable = true;
  security.polkit.enablePkexecWrapper = true;
  security.pam.services = {
    swaylock.kwallet.enable = true;
    plasmalogin.kwallet.enable = true;
    login.kwallet.enable = true;
  };

  # ---- Services ----
  services.cloudflare-warp = {
    enable = true;
    openFirewall = true;
  };
  services.openssh = {
    enable = true;
    openFirewall = true;
    settings = {
      UseDns = true;
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "no";
    }
    ;
  };
  services.keyd = {
    enable = true;
    keyboards.default = {
      ids = [ "*" ];
      settings.main = {
        capslock = "overload(control, esc)";
      };
    };
  };
  services.btrfs.autoScrub = {
    enable = true;
    interval = "monthly";
    fileSystems = [ "/" ];
  };
  services.snapper = {
    persistentTimer = true;
    configs.home = {
      SUBVOLUME = "/home";
      ALLOW_USERS = [ "puchan" ];
      TIMELINE_CREATE = true;
      TIMELINE_CLEANUP = true;
      TIMELINE_LIMIT_HOURLY = "5";
      TIMELINE_LIMIT_DAILY = "7";
      TIMELINE_LIMIT_WEEKLY = "4";
      TIMELINE_LIMIT_MONTHLY = "2";
      TIMELINE_LIMIT_YEARLY = "0";
    };
  };
  services.flatpak.enable = true;
  programs.appimage = {
    enable = true;
    binfmt = true;
    package = pkgs.appimage-run.override {
      extraPkgs = pkgs: [ pkgs.icu ];
    }
    ;
  };
  virtualisation = {
    docker.enable = false;
    podman = {
      enable = true;
      dockerCompat = true;
      defaultNetwork.settings = { dns_enabled = true; };
    };
    libvirtd.enable = true;
  };
  programs.virt-manager.enable = true;
  programs.wireshark.enable = true;
  programs.steam.enable = true;
  programs.gamemode.enable = true;
  services.thermald.enable = true;
  services.fwupd.enable = true;
  services.fprintd.enable = true;
  programs.kdeconnect.enable = true;
  programs.localsend = {
    enable = true;
    openFirewall = true;
  };
  hardware.bluetooth.enable = true;
  hardware.uinput.enable = true;

  # ---- DE/WM ----
  services.desktopManager.plasma6.enable = true;
  services.displayManager.plasma-login-manager.enable = true;
  services.displayManager.defaultSession = "plasma";
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };
  i18n.inputMethod = {
    enable = true;
    type = "fcitx5";
    fcitx5 = {
      waylandFrontend = true;
      addons = with pkgs; [ fcitx5-bamboo fcitx5-gtk qt6Packages.fcitx5-configtool ];
    };
  };

  # ---- Hyprland ----
  # programs.hyprland = {
  #   enable = true;
  #   withUWSM = true;
  #   xwayland.enable = true;
  # };
  # environment.sessionVariables.NIXOS_OZONE_WL = "1";
  # environment.systemPackages = with pkgs; [ wl-clipboard grim slurp ];

  # ---- NVIDIA (RTX 2050) + Intel iGPU, PRIME offload ----
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
    extraPackages = with pkgs; [ intel-media-driver vpl-gpu-rt nvidia-vaapi-driver ];
  };
  services.xserver.videoDrivers = [ "nvidia" ];
  hardware.nvidia = {
    branch = "latest";
    open = true;
    modesetting.enable = true;
    powerManagement.enable = true;
    powerManagement.finegrained = true;
    nvidiaSettings = true;
    prime = {
      offload.enable = true;
      offload.enableOffloadCmd = true;
      # Verify with: lspci | grep -E "VGA|3D"
      intelBusId = "PCI:0@0:2:0";
      nvidiaBusId = "PCI:1@0:0:0";
    };
  };
}
