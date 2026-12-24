{ pkgs, pkgsUnstable, ... }: {
  home.username = "puchan";
  home.homeDirectory = "/home/puchan";
  home.stateVersion = "26.11";
  programs.home-manager.enable = true;

  home.packages = with pkgs; [
    # Existing tools
    urlscan w3m zathura imv xdg-utils htop jq ripgrep watch
    firefox playerctl tree-sitter fzf codespell nixd nixfmt
    vscode fastfetch

    # CLI & dev utilities (replicated from Arch)
    bat eza dua duf lazygit lazydocker gh tmux entr hyperfine
    tealdeer ouch rsync sshfs nmap yt-dlp qrencode
    bear gdb valgrind pkg-config cmake clang-tools

    # Language toolchains & LSPs
    python3 uv ruff pyright
    rustup
    jdk21 maven

    # Desktop & KDE apps
    ghostty chromium obsidian thunderbird discord mpv vlc
    gimp krita libreoffice qbittorrent dbeaver-bin
    postman localsend kdePackages.kdeconnect-kde
  ];

  home.sessionVariables = {
    # Input Method & Locale
    XMODIFIERS = "@im=fcitx";
    INPUT_METHOD = "default";
    LANG = "en_US.UTF-8";
    PINENTRY_KDE_USE_WALLET = "1";

    # Default Apps & Wayland
    EDITOR = "nvim";
    SUDO_EDITOR = "nvim";
    VISUAL = "nvim";
    MANPAGER = "nvim +Man!";

    # XDG Base Directories
    XDG_CONFIG_HOME = "$HOME/.config";
    XDG_CACHE_HOME = "$HOME/.cache";
    XDG_DATA_HOME = "$HOME/.local/share";
    XDG_STATE_HOME = "$HOME/.local/state";
    SSH_AUTH_SOCK = "$XDG_RUNTIME_DIR/ssh-agent.socket";

    # Tool-Specific Homes
    GRADLE_USER_HOME = "$XDG_DATA_HOME/gradle";
    CARGO_HOME = "$XDG_DATA_HOME/cargo";
    NPM_CONFIG_USERCONFIG = "$XDG_CONFIG_HOME/npm/npmrc";
    RUSTUP_HOME = "$XDG_DATA_HOME/rustup";
    W3M_DIR = "$XDG_STATE_HOME/w3m";
    MPD_HOST = "$XDG_RUNTIME_DIR/mpd/socket";
  };

  home.sessionPath = [
    "$HOME/.local/bin"
    "$CARGO_HOME/bin"
  ];

  programs.git = {
    enable = true;
    lfs.enable = true;
    settings = {
      user = {
        name = "Nguyen Hai Phu";
        email = "nguynhaiphu@gmail.com";
      };
      column.ui = "auto";
      core.editor = "nvim";
      pull.rebase = true;
      init.defaultBranch = "main";
      sendemail = {
        smtpEncryption = "tls";
        smtpserver = "msmtp";
        smtpuser = "nguynhaiphu@gmail.com";
        smtpserverport = 587;
      };
    };
  };

  programs.kitty.enable = true;
  programs.fish = {
    enable = true;
    interactiveShellInit = builtins.readFile ./dotfiles/fish/config.fish;
  };

  services.ssh-agent.enable = true;
  programs.ssh = {
    enable = true;
    extraConfig = "AddKeysToAgent yes";
  };

  programs.gpg.enable = true;
  services.gpg-agent = {
    enable = true;
    pinentry.package = pkgs.pinentry-qt;
  };

  programs.direnv = {
    enable = true;
    enableFishIntegration = true;
    nix-direnv.enable = true;
  };

  xdg.configFile = {
    "nvim".source = ./dotfiles/nvim;
  };

  programs.neovim = {
    enable = true;
    defaultEditor = true;
    viAlias = true;
    vimAlias = true;
  };

  programs.neomutt = {
    enable = true;
    extraConfig = builtins.readFile ./dotfiles/neomutt/neomuttrc;
  };
  xdg.configFile."neomutt/mailcap".source = ./dotfiles/neomutt/mailcap;

  programs.mbsync = {
    enable = true;
    extraConfig = builtins.readFile ./dotfiles/mbsync/isyncrc;
  };

  programs.msmtp = {
    enable = true;
  };

  # Lua config: shipped as-is. The compositor comes from modules/nixos/hyprland.nix.
  xdg.configFile."hypr/hyprland.lua".source = ./dotfiles/hypr/hyprland.lua;
}
