# Arch → NixOS Backup & Inventory

Snapshot of the Arch Linux setup before migrating to NixOS.

---

## 1. 200 GB `ext4` Backup Partition Plan

- **Included:** `~/Games` (87G), `~/.local/share/komikku`, `~/.local/share/fish`, `~/.config` (15G), `~/Projects` (36G raw, excluding build artifacts), `~/Documents` (4.2G), `~/Downloads` (11G), `~/Music` (8.6G), `~/Videos` (4.4G), `~/Pictures` (99M), `~/Mail` (268M), `~/AppImages` (357M), `~/phu` (1.3G), `~/dotfiles` (8.2M), `~/.mozilla` (4.9G), `~/.cache/mozilla`, `~/.thunderbird` (1.9G), `~/.ssh`, `~/.gnupg`, `~/.my_pwds.gpg`, `~/.aws`, and `/var/lib/bluetooth`.
- **Skipped:** `~/media` (180G, on another partition), the rest of `~/.cache` (45G) except `mozilla`, `~/iso` (44G, listed below), `~/.var` (30G Flatpak), and the rest of `~/.local` (54G) except `komikku` and `fish`.

### Copy commands (mount backup partition at `/mnt/backup`)

```bash
sudo mkdir -p /mnt/backup/puchan/.local/share /mnt/backup/puchan/.cache /mnt/backup/system
sudo chown -R $USER:$USER /mnt/backup/puchan

rsync -avP \
  --exclude='target' \
  --exclude='.venv' \
  --exclude='node_modules' \
  --exclude='build' \
  --exclude='S.gpg-agent*' \
  ~/.ssh ~/.gnupg ~/.my_pwds.gpg ~/.aws \
  ~/.config ~/.mozilla ~/.thunderbird \
  ~/Documents ~/Downloads ~/Music ~/Videos ~/Pictures \
  ~/Mail ~/AppImages ~/phu ~/dotfiles ~/Projects ~/Games \
  /mnt/backup/puchan/

rsync -avP ~/.local/share/komikku ~/.local/share/fish /mnt/backup/puchan/.local/share/
rsync -avP ~/.cache/mozilla /mnt/backup/puchan/.cache/

# Dual-boot Windows Bluetooth keys
sudo cp -a /var/lib/bluetooth /mnt/backup/system/
```

---

## 2. Full Migration & NixOS Install Process

### Phase 1 — Pre-flight on Arch (before rebooting)

1. **Check GPU PCI IDs & Disk Layout** (save these outputs):
   ```bash
   lspci | grep -E "VGA|3D"   # Confirm intelBusId (0:2:0) and nvidiaBusId (1:0:0)
   lsblk -f                   # Identify Windows, EFI, Arch, backup, and media partitions
   ```
2. **Push `nixos-config` to Git remote:**
   ```bash
   cd ~/Projects/nixos-config
   git add -A
   git commit -m "pre-migration snapshot"
   git push
   ```
3. **Flash NixOS ISO to USB** (e.g. `~/iso/nixos-minimal-26.11.2936.d33083e70a19-x86_64-linux.iso`):
   ```bash
   sudo dd if=~/iso/nixos-minimal-26.11.2936.d33083e70a19-x86_64-linux.iso of=/dev/sdX bs=4M status=progress conv=fsync
   ```
4. **Verify backup** on the 200 GB `ext4` partition:
   ```bash
   df -h /mnt/backup
   ls -la /mnt/backup/puchan
   ```

---

### Phase 2 — Partition & Install NixOS (from Live USB)

1. **Boot the NixOS USB** in UEFI mode (with **Secure Boot OFF** in BIOS for the initial install).
2. **Connect to the internet** (Ethernet or USB phone tethering works immediately; for Wi-Fi on minimal ISO, start `wpa_supplicant` or use `nmtui` on graphical ISO).
3. **Clean up `nvme1n1` partitions** (keep `nvme0n1` Windows, `nvme1n1p6` `media`, and your 200 GB `ext4` backup partition untouched):
   - Open `sudo cfdisk /dev/nvme1n1` from the Live USB:
     - **Delete** `nvme1n1p2` (old GRUB `/boot`), `nvme1n1p3` (old swap), and `nvme1n1p4` (old Arch Btrfs).
     - **Create** one new `Linux filesystem` partition in that freed space (say `nvme1n1p2`).
     - Write & quit.
   - Format the fresh EFI (`nvme1n1p1`) and new Btrfs partition (`nvme1n1p2`):
     ```bash
     # Fresh FAT32 EFI (Windows EFI is on nvme0n1, so nvme1n1p1 is Linux-only)
     sudo mkfs.fat -F32 -n EFI /dev/nvme1n1p1

     # Fresh Btrfs root
     sudo mkfs.btrfs -f -L nixos /dev/nvme1n1p2

     sudo mount /dev/nvme1n1p2 /mnt
     sudo btrfs subvolume create /mnt/@
     sudo btrfs subvolume create /mnt/@home
     sudo btrfs subvolume create /mnt/@nix
     sudo btrfs subvolume create /mnt/@log
     sudo btrfs subvolume create /mnt/@swap
     sudo umount /mnt

     # Mount subvolumes with compress=zstd,noatime
     sudo mount -o subvol=@,compress=zstd,noatime /dev/nvme1n1p2 /mnt
     sudo mkdir -p /mnt/{home,nix,var/log,swap,boot}
     sudo mount -o subvol=@home,compress=zstd,noatime /dev/nvme1n1p2 /mnt/home
     sudo mount -o subvol=@nix,compress=zstd,noatime /dev/nvme1n1p2 /mnt/nix
     sudo mount -o subvol=@log,compress=zstd,noatime /dev/nvme1n1p2 /mnt/var/log
     sudo mount -o subvol=@swap,noatime /dev/nvme1n1p2 /mnt/swap
     sudo mount /dev/nvme1n1p1 /mnt/boot

     # Optional 16G swapfile (no CoW)
     sudo btrfs filesystem mkswapfile --size 16g /mnt/swap/swapfile
     sudo swapon /mnt/swap/swapfile
     ```
4. **Clone `nixos-config` & generate bare-metal hardware config:**
   ```bash
   nix-shell -p git --run "git clone <your-nixos-config-url> /tmp/nixos-config"
   cd /tmp/nixos-config

   nixos-generate-config --root /mnt --show-hardware-config > hosts/vegapunk/hardware-configuration.nix
   ```
   - Edit `hosts/vegapunk/hardware-configuration.nix` to add `"compress=zstd" "noatime"` to the Btrfs subvolume `options`.
   - Edit `hosts/vegapunk/configuration.nix`: set `networking.hostName = "vegapunk";` (or your preferred name).
   - Edit `modules/nixos/default.nix`:
     - Uncomment the **NVIDIA PRIME offload** block (verify `intelBusId` / `nvidiaBusId` from Phase 1).
     - Keep `systemd-boot.enable = true;` and `lanzaboote` **commented out** for this first boot.
     - Temporarily comment out `./8hours.nix` in `imports` (or copy `8hours-linux.deb` from your backup partition and run `nix-store --store /mnt --add-fixed sha256 /mnt/backup/puchan/Documents/8seneca/8hours-linux.deb`).
5. **Install NixOS & set your user password:**
   ```bash
   git add -A
   sudo nixos-install --flake .#vegapunk
   sudo nixos-enter --root /mnt -c 'passwd puchan'
   sudo reboot
   ```

---

### Phase 3 — Post-Install Restore (booted into NixOS Plasma 6)

1. **Mount your 200 GB `ext4` backup partition** (e.g. at `/mnt/backup`) and restore your data:
   ```fish
   sudo mkdir -p /mnt/backup
   sudo mount /dev/nvme1n1pY /mnt/backup

   rsync -avP \
     /mnt/backup/puchan/.ssh /mnt/backup/puchan/.gnupg \
     /mnt/backup/puchan/.my_pwds.gpg /mnt/backup/puchan/.aws \
     /mnt/backup/puchan/.claude /mnt/backup/puchan/.claude.json \
     /mnt/backup/puchan/.mozilla /mnt/backup/puchan/.thunderbird \
     /mnt/backup/puchan/Documents /mnt/backup/puchan/Downloads \
     /mnt/backup/puchan/Music /mnt/backup/puchan/Videos \
     /mnt/backup/puchan/Pictures /mnt/backup/puchan/Mail \
     /mnt/backup/puchan/AppImages /mnt/backup/puchan/phu \
     /mnt/backup/puchan/dotfiles /mnt/backup/puchan/Projects \
     /mnt/backup/puchan/Games \
     ~/

   mkdir -p ~/.local/share ~/.cache
   rsync -avP /mnt/backup/puchan/.local/share/komikku /mnt/backup/puchan/.local/share/fish ~/.local/share/
   rsync -avP /mnt/backup/puchan/.cache/mozilla ~/.cache/

   # Restore ~/.config selectively (skip fish/config.fish & nvim so Home Manager doesn't conflict)
   rsync -avP --exclude='fish/config.fish' --exclude='nvim' /mnt/backup/puchan/.config/ ~/.config/

   # Fix SSH & GPG permissions
   chmod 700 ~/.ssh ~/.gnupg
   chmod 600 ~/.ssh/id_*
   chmod 644 ~/.ssh/*.pub

   # Dual-boot Windows Bluetooth keys
   sudo cp -a /mnt/backup/system/bluetooth/* /var/lib/bluetooth/
   sudo systemctl restart bluetooth

   # Saved Wi-Fi connections (must be root-owned, mode 600)
   sudo cp -a /mnt/backup/etc/system-connections/* /etc/NetworkManager/system-connections/
   sudo chown root:root /etc/NetworkManager/system-connections/*
   sudo chmod 600 /etc/NetworkManager/system-connections/*
   sudo systemctl restart NetworkManager
   ```
2. **Re-enable `8hours.nix`** (if disabled during install):
   ```fish
   nix-store --add-fixed sha256 ~/Documents/8seneca/8hours-linux.deb
   # Uncomment ./8hours.nix in modules/nixos/default.nix, then rebuild
   ```
3. **Enable Secure Boot (`lanzaboote`):**
   - Restore your existing `sbctl` keys from backup (skips needing to re-create/re-enroll keys in BIOS):
     ```fish
     sudo mkdir -p /var/lib/sbctl
     sudo cp -a /mnt/backup/system/sbctl/* /var/lib/sbctl/
     ```
   - *(Only if you didn't restore `/var/lib/sbctl`: run `sudo sbctl create-keys` and `sudo sbctl enroll-keys --microsoft`.)*
   - In `modules/nixos/default.nix`, set `boot.loader.systemd-boot.enable = false;` and uncomment `boot.lanzaboote`.
   - Rebuild & verify:
     ```fish
     sudo nixos-rebuild switch --flake ~/Projects/nixos-config#vegapunk
     sudo sbctl verify
     ```
   - Reboot into BIOS and enable **Secure Boot**.
4. **Restore Flatpaks:**
   ```fish
   flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
   flatpak install flathub com.heroicgameslauncher.hgl com.obsproject.Studio it.mijorus.gearlever
   ```
5. **Commit & push** your final `hardware-configuration.nix` and NVIDIA changes in `~/Projects/nixos-config`.

---

## 3. ISOs in `~/iso` (44 GB)

| File | Size |
| :--- | :--- |
| `archlinux-2026.07.01-x86_64.iso` | 1.5G |
| `debian-13.4.0-amd64-netinst.iso` | 754M |
| `en-us_windows_10_consumer_editions_version_22h2_updated_oct_2025_x64_dvd_38efd00d.iso` | 6.7G |
| `en-us_windows_11_consumer_editions_version_26h2_x64_dvd_af326c9d.iso` | 8.5G |
| `eve-ce-prod-6.2.0-4-full.iso` | 3.2G |
| `Fedora-KDE-Desktop-Live-45-1.4.x86_64.iso` | 3.4G |
| `Fedora-Workstation-Live-44-1.7.x86_64.iso` | 2.7G |
| `FreeBSD-15.0-RELEASE-amd64-bootonly.iso` | 531M |
| `install-amd64-minimal-20260426T153103Z.iso` | 1004M |
| `nixos-graphical-25.11.10031.755f5aa91337-x86_64-linux.iso` | 3.5G |
| `nixos-minimal-26.11.2936.d33083e70a19-x86_64-linux.iso` | 1.7G |
| `openSUSE-Tumbleweed-NET-x86_64-Snapshot20260425-Media.iso` | 389M |
| `proxmox-ve_8.4-1.iso` | 1.5G |
| `TempleOS.ISO` | 17M |
| `ubuntu-26.04-desktop-amd64.iso` | 6.1G |
| `ubuntu-26.04-live-server-amd64.iso` | 2.8G |

---

## 4. Installed Packages on Arch

### Flatpak (3 apps)

| Name | Application ID | Version |
| :--- | :--- | :--- |
| Heroic | `com.heroicgameslauncher.hgl` | `v2.22.4` |
| OBS Studio | `com.obsproject.Studio` | `33.0.3` |
| Gear Lever | `it.mijorus.gearlever` | `4.6.2` |

### AUR / Foreign (`pacman -Qqem`, 13 packages)

`8hours`, `ani-cli`, `antigravity`, `claude-code`, `claude-desktop`, `cyrus-sasl-xoauth2-git`, `downgrade`, `localsend-bin`, `paru`, `postman-bin`, `topgrade`, `ventoy-bin`, `visual-studio-code-bin`

### Official `pacman` (`pacman -Qqen`, 392 packages)

`7zip`, `acpi`, `actionlint`, `alsa-utils`, `aspell`, `aspell-en`, `autoconf-archive`, `awesome-terminal-fonts`, `aws-cli-v2`, `base`, `base-devel`, `bash-completion`, `bash-language-server`, `bat`, `bc`, `bear`, `biber`, `bind`, `bluetui`, `bluez`, `bluez-utils`, `breeze-grub`, `breeze-gtk`, `breeze-plymouth`, `brightnessctl`, `btop`, `btrfs-assistant`, `btrfs-progs`, `bun`, `calcurse`, `capitaine-cursors`, `cava`, `ccache`, `cdrtools`, `chafa`, `chntpw`, `chromium`, `cliphist`, `cloudflared`, `cmake`, `codespell`, `cowsay`, `cpio`, `cppcheck`, `cscope`, `ctags`, `dateutils`, `dbeaver`, `diffstat`, `discord`, `djvulibre`, `dmidecode`, `dnsmasq`, `docker`, `docker-buildx`, `docker-compose`, `dolphin-plugins`, `dosfstools`, `doxygen`, `dpkg`, `dua-cli`, `duf`, `easyeffects`, `efibootmgr`, `emacs-wayland`, `entr`, `ethtool`, `evtest`, `exfatprogs`, `exo`, `fastfetch`, `fcitx5-bamboo`, `fcitx5-configtool`, `fcitx5-gtk`, `fclones`, `fd`, `ffmpegthumbs`, `firefox`, `fish`, `flatpak`, `flatseal`, `fortune-mod`, `fprintd`, `fwupd`, `fzf`, `gamemode`, `gamescope`, `gdb`, `ghostty`, `gimp`, `git`, `git-lfs`, `github-cli`, `glib2-devel`, `go`, `gopls`, `gparted`, `gptfdisk`, `graphviz`, `grc`, `grim`, `grub`, `grub-btrfs`, `gst-plugin-pipewire`, `gst-plugin-qml6`, `gst-plugins-bad`, `gst-plugins-ugly`, `highlight`, `htop`, `hwinfo`, `hyperfine`, `hyphen-en`, `imagemagick`, `imv`, `inetutils`, `inotify-tools`, `intel-media-driver`, `intel-ucode`, `intellij-idea-oss`, `inxi`, `iptables`, `irssi`, `isync`, `jdk-openjdk`, `jq`, `kde-graphics-meta`, `kde-system-meta`, `kde-utilities-meta`, `kdeconnect`, `keyd`, `kiwix-desktop`, `komikku`, `krdc`, `krfb`, `krita`, `kvantum`, `kwallet5`, `lazydocker`, `lazygit`, `lib32-gamemode`, `lib32-gnutls`, `lib32-harfbuzz`, `lib32-libva-intel-driver`, `lib32-pipewire-jack`, `lib32-vulkan-intel`, `lib32-vulkan-nouveau`, `libappindicator`, `libinput-tools`, `libreoffice-fresh`, `librespot`, `libspectre`, `libva-intel-driver`, `libva-nvidia-driver`, `libva-utils`, `libvirt`, `linux`, `linux-firmware`, `linux-headers`, `llvm`, `lostfiles`, `lua-jsregexp`, `lua-language-server`, `lua51`, `luarocks`, `lutris`, `man-db`, `man-pages`, `mangohud`, `maven`, `mediainfo`, `mercurial`, `mesa-utils`, `meson`, `mold`, `mpc`, `mpd`, `mpd-mpris`, `mpv`, `msmtp`, `mtools`, `musl`, `nasm`, `neomutt`, `neovim`, `net-tools`, `networkmanager`, `networkmanager-qt`, `newsboat`, `nicotine+`, `nmap`, `nodejs`, `noto-fonts`, `noto-fonts-cjk`, `noto-fonts-emoji`, `noto-fonts-extra`, `npm`, `nss-mdns`, `ntfs-3g`, `nvidia-open`, `nvidia-prime`, `nvidia-settings`, `nvidia-utils`, `nvtop`, `obsidian`, `openssh`, `os-prober`, `otf-fira-mono`, `otf-font-awesome`, `ouch`, `pacman-contrib`, `pamixer`, `papirus-icon-theme`, `pcp`, `pdfjs-legacy`, `perl-authen-sasl`, `perl-file-mimeinfo`, `perl-image-exiftool`, `perl-mime-tools`, `perl-net-smtp-ssl`, `picard`, `pipectl`, `pipewire-jack`, `pipewire-pulse`, `pkgfile`, `plasma-meta`, `playerctl`, `plocate`, `plymouth`, `plymouth-kcm`, `podman`, `podman-compose`, `poppler-glib`, `postgis`, `postgresql`, `proton-vpn-gtk-app`, `pulseaudio-alsa`, `python-adblock`, `python-debugpy`, `python-httplib2`, `python-lsp-server`, `python-mutagen`, `python-oauth2client`, `python-pip`, `python-pylatexenc`, `python-ruff`, `python-tekore`, `python-tidalapi`, `qbittorrent`, `qemu-full`, `qemu-user`, `qrencode`, `qt6-tools`, `qutebrowser`, `raylib`, `reflector`, `ripgrep-all`, `riscv64-linux-gnu-binutils`, `rmpc`, `rsync`, `ruff`, `rustup`, `samba`, `sassc`, `sbctl`, `sccache`, `scdoc`, `sl`, `slurp`, `smartmontools`, `snap-pac`, `snapper`, `sof-firmware`, `solaar`, `speech-dispatcher`, `spotify-launcher`, `sshfs`, `steam`, `stylua`, `subversion`, `switcheroo-control`, `syslinux`, `sysstat`, `systemd-resolvconf`, `tauon-music-box`, `tealdeer`, `tectonic`, `telegram-desktop`, `tex-gyre-fonts`, `texlab`, `texlive-basic`, `texlive-bibtexextra`, `texlive-binextra`, `texlive-context`, `texlive-fontsextra`, `texlive-fontsrecommended`, `texlive-fontutils`, `texlive-formatsextra`, `texlive-games`, `texlive-humanities`, `texlive-latexextra`, `texlive-latexrecommended`, `texlive-luatex`, `texlive-mathscience`, `texlive-metapost`, `texlive-music`, `texlive-plaingeneric`, `texlive-pstricks`, `texlive-publishers`, `texlive-xetex`, `thermald`, `thunderbird`, `tk`, `tlp`, `tlp-pd`, `tlp-rdw`, `trash-cli`, `tree`, `tree-sitter-cli`, `ttc-iosevka`, `ttf-cascadia-mono-nerd`, `ttf-dejavu`, `ttf-fira-code`, `ttf-firacode-nerd`, `ttf-hack`, `ttf-hack-nerd`, `ttf-hannom`, `ttf-iosevka-nerd`, `ttf-jetbrains-mono-nerd`, `ttf-liberation`, `ttf-nerd-fonts-symbols`, `ttf-nerd-fonts-symbols-mono`, `ttf-noto-nerd`, `ty`, `ueberzugpp`, `ufw`, `unrar`, `unrar-free`, `unzip`, `urlscan`, `uv`, `valgrind`, `virt-manager`, `virtme-ng`, `vlc`, `vlc-plugin-archive`, `vlc-plugin-ass`, `vlc-plugin-bluray`, `vlc-plugin-dvd`, `vlc-plugin-ffmpeg`, `vlc-plugin-freetype`, `vlc-plugin-gme`, `vlc-plugin-mad`, `vlc-plugin-matroska`, `vlc-plugin-notify`, `vlc-plugin-ogg`, `vlc-plugin-srt`, `vlc-plugin-udev`, `vlc-plugin-x264`, `vlc-plugin-x265`, `vlc-plugins-visualization`, `vpl-gpu-rt`, `vulkan-intel`, `vulkan-tools`, `w3m`, `wakeonlan`, `wayland-utils`, `webkit2gtk-4.1`, `webp-pixbuf-loader`, `wev`, `wget`, `whois`, `wine`, `winetricks`, `wireguard-tools`, `wiremix`, `wireplumber`, `wireshark-qt`, `wl-clipboard`, `woff2-font-awesome`, `wtype`, `xdg-desktop-portal-gtk`, `xdotool`, `xorg-xhost`, `xwayland-satellite`, `yaml-language-server`, `yt-dlp`, `zathura`, `zathura-cb`, `zathura-pdf-mupdf`, `zig`, `zim`, `zip`
