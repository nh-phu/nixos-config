{ pkgs, lib, ... }: {
  imports = [
    ./8hours.nix
  ];

  # ---- System packages ----
  environment.systemPackages = with pkgs; [
    git curl wget ripgrep fd btop pciutils usbutils
    tree gnumake unzip tree-sitter gcc sbctl neovim
    p7zip btrfs-progs dosfstools exfatprogs ntfs3g gptfdisk parted gparted
    dmidecode ethtool inxi hwinfo smartmontools lshw chntpw mtools
    dnsmasq iptables net-tools wakeonlan wireguard-tools bind inetutils
    wayland-utils wev wtype wl-clipboard
    evtest brightnessctl acpi libva-utils vulkan-tools mesa-demos
    efibootmgr
    # qemu_full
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
    iosevka
    dejavu_fonts
    liberation_ttf
    font-awesome
    gyre-fonts
  ];

  # ---- Boot ----
  boot.loader = {
    systemd-boot = {
      enable = false;
      configurationLimit = 10;
    };
    limine = {
      enable = true;
      efiSupport = true;
      maxGenerations = 10;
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
  boot.resumeDevice = "/dev/disk/by-uuid/c24b4ce3-d2d4-4d0c-bb28-d31f29dfa40f";
  boot.kernelParams = [ "resume_offset=533760" ];
  boot.plymouth.enable = true;

  # ---- Secure Boot (Lanzaboote) ----
  # 1. Rebuild once first to get `sbctl`, then run:
  #      sudo sbctl create-keys
  #      sudo sbctl enroll-keys --microsoft   # (on hardware / OVMF with Secure Boot in Setup Mode)
  # 2. Set `systemd-boot.enable = false;` above, uncomment `boot.lanzaboote` below,
  #    and run `sudo nixos-rebuild switch --flake .#laptop`:
  boot.lanzaboote = {
    enable = false;
    pkiBundle = "/var/lib/sbctl";
  };

  # ---- Networking ----
  networking.networkmanager.enable = true;
  networking.firewall.enable = true;

  # ---- Users & shell ----
  programs.fish.enable = true;
  users.users.puchan = {
    isNormalUser = true;
    shell = pkgs.fish;
    extraGroups = [ "wheel" "networkmanager" "docker" "libvirtd" "video" ];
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

  # ---- Services ----
  services.openssh.enable = true;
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
  services.flatpak.enable = true;
  programs.appimage = {
    enable = true;
    binfmt = true;
  };
  virtualisation.docker.enable = true;
  virtualisation.libvirtd.enable = true;
  # programs.virt-manager.enable = true;
  programs.wireshark.enable = true;
  # programs.steam.enable = true;
  # programs.gamemode.enable = true;
  services.thermald.enable = true;
  services.fwupd.enable = true;
  services.fprintd.enable = true;
  hardware.bluetooth.enable = true;
  hardware.uinput.enable = true;

  # ---- Plasma 6 + SDDM + audio + Vietnamese input ----
  services.desktopManager.plasma6.enable = true;
  services.displayManager.plasma-login-manager.enable = true;
  security.polkit.enable = true;
  security.polkit.enablePkexecWrapper = true; # GUI apps elevate via pkexec; off by default since nixpkgs 26.11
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
    open = true;
    modesetting.enable = true;
    powerManagement.enable = true;
    powerManagement.finegrained = true;
    nvidiaSettings = true;
    prime = {
      offload.enable = true;
      offload.enableOffloadCmd = true;
      # Verify with: lspci | grep -E "VGA|3D"
      intelBusId = "PCI:0:2:0";
      nvidiaBusId = "PCI:1:0:0";
    };
  };
}
