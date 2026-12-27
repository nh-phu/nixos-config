# nixos-config

NixOS unstable, flakes, Home Manager.

    hosts/vegapunk/      this machine: hostname, timezone, filesystems, hardware
    modules/nixos/       system config: default.nix (base, boot, NVIDIA, Plasma), sway-desktop.nix, 8hours.nix
    modules/home/        home-manager.nix (user config) + dotfiles/ (raw files)

## First use
1. `nixos-generate-config --show-hardware-config > hosts/vegapunk/hardware-configuration.nix`
2. Fill in: timezone in `hosts/vegapunk/configuration.nix`, git email in `modules/home/home-manager.nix`.
3. `git add -A` (flakes only see tracked files).
4. `sudo nixos-rebuild test --flake .#vegapunk`, then `switch` once it works.

## Notes
- Plasma (default session), sway and NVIDIA PRIME offload are enabled through `modules/nixos/default.nix`. Check the GPU bus IDs there on new hardware. Hyprland is commented out.
- Limine is the bootloader, with Secure Boot on (keys in `/var/lib/sbctl`). Lanzaboote is disabled.
- `8hours.nix` needs a private .deb in the Nix store before building: `nix-store --add-fixed sha256 /path/to/8hours-linux.deb`.
- Keep `system.stateVersion` at the release you first installed.
- Upgrade: `nix flake update && sudo nixos-rebuild switch --flake .#vegapunk`
