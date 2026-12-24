# nixos-config

NixOS 26.11, flakes, Home Manager.

    hosts/laptop/        this machine: imports the modules it needs
    modules/nixos/       system config, one topic per file
    modules/home/        home-manager.nix (user config) + dotfiles/ (raw files)

## First use
1. `nixos-generate-config --show-hardware-config > hosts/laptop/hardware-configuration.nix`
2. Fill in: timezone in `hosts/laptop/default.nix`, git email in `modules/home/home-manager.nix`.
3. `git add -A` (flakes only see tracked files).
4. `sudo nixos-rebuild test --flake .#laptop`, then `switch` once it works.

## Notes
- nvidia, desktop and hyprland are commented out in `hosts/laptop/default.nix`. Enable them on real hardware only.
- Keep `system.stateVersion` at the release you first installed.
- Upgrade: `nix flake update && sudo nixos-rebuild switch --flake .#laptop`
