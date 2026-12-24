{ pkgs, ... }: {
  home.username = "puchan";
  home.homeDirectory = "/home/puchan";
  home.stateVersion = "26.11";
  programs.home-manager.enable = true;

  home.packages = with pkgs; [
    # Existing tools
    urlscan w3m zathura imv xdg-utils htop jq ripgrep watch
    firefox playerctl tree-sitter fzf codespell nixd nixfmt
    fastfetch gearlever
    vscode claude-code antigravity-ide

    # CLI & system utilities
    aspell aspellDicts.en awscli2 bat bc bluetui cava chafa cliphist
    cloudflared cowsay dateutils diffstat djvulibre dua duf
    fclones fortune grc highlight imagemagick inotify-tools
    docker-compose lazydocker lazygit mediainfo nmap ouch p7zip pamixer poppler-utils
    qrencode rsync sl sshfs tmux trash-cli unrar unzip
    whois yt-dlp zip cloudflare-warp

    # Dev tools, compilers & LSPs
    actionlint bash-language-server bear bun ccache clang
    clang-tools cmake cppcheck cscope ctags doxygen entr gdb gh
    git-lfs go gopls graphviz hyperfine jdk21
    llvm lua-language-server luarocks maven mercurial meson mold
    nasm ninja nodejs pkg-config pyright python3 ruff rustup sccache
    stylua subversion tectonic texlab
    uv valgrind yaml-language-server zig
    intellij-idea texliveFull

    # Desktop, media, productivity & gaming
    ani-cli calcurse chromium dbeaver-bin discord easyeffects
    ghostty gimp irssi kiwix komikku krita libreoffice localsend
    mpc mpd mpv newsboat nicotine-plus obsidian
    picard bruno bruno-cli qbittorrent qutebrowser rmpc spotify
    tauon thunderbird vlc zim
    # emacs-pgtk proton-vpn 
    lutris mangohud wine winetricks

    # KDE meta equivalents (kde-graphics-meta, kde-system-meta, kde-utilities-meta + extras)
    kdePackages.ark
    kdePackages.dolphin
    kdePackages.dolphin-plugins
    kdePackages.ffmpegthumbs
    kdePackages.filelight
    kdePackages.gwenview
    kdePackages.isoimagewriter
    kdePackages.kcalc
    kdePackages.kcharselect
    kdePackages.ksshaskpass
    kdePackages.kclock
    kdePackages.kcolorchooser
    kdePackages.kdeconnect-kde
    kdePackages.kdegraphics-thumbnailers
    kdePackages.kdialog
    kdePackages.kgpg
    kdePackages.khelpcenter
    kdePackages.kio-admin
    kdePackages.kjournald
    kdePackages.kolourpaint
    kdePackages.konsole
    kdePackages.krdc
    kdePackages.krfb
    kdePackages.ksystemlog
    kdePackages.ktimer
    kdePackages.kwalletmanager
    kdePackages.okular
    kdePackages.partitionmanager
    kdePackages.skanlite
    kdePackages.skanpage
    kdePackages.svgpart
    kdePackages.sweeper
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
    SSH_AUTH_SOCK = "$XDG_RUNTIME_DIR/ssh-agent";

    # Tool-Specific Homes
    GRADLE_USER_HOME = "$XDG_DATA_HOME/gradle";
    CARGO_HOME = "$XDG_DATA_HOME/cargo";
    NPM_CONFIG_USERCONFIG = "$XDG_CONFIG_HOME/npm/npmrc";
    RUSTUP_HOME = "$XDG_DATA_HOME/rustup";
    W3M_DIR = "$XDG_STATE_HOME/w3m";
    MPD_HOST = "$XDG_RUNTIME_DIR/mpd/socket";
    SSH_ASKPASS = "${pkgs.kdePackages.ksshaskpass}/bin/ksshaskpass";
    GIT_ASKPASS = "${pkgs.kdePackages.ksshaskpass}/bin/ksshaskpass";
    SSH_ASKPASS_REQUIRE = "prefer";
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

  programs.fish = {
    enable = true;
    interactiveShellInit = builtins.readFile ./dotfiles/fish/config.fish;
  };

  programs.obs-studio = {
    enable = true;
    plugins = with pkgs.obs-studio-plugins; [
      obs-vkcapture
      obs-pipewire-audio-capture
      obs-gstreamer
      obs-wayland-hotkeys
    ];
  };

  programs.tealdeer = {
    enable = true;
    enableAutoUpdates = true; 
    settings = {
      display = {
        compact = false;
        use_pager = true;
      };
      updates = {
        auto_update = true;
        auto_update_interval_hours = 720;
      };
    };
  };

  services.ssh-agent.enable = true;
  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    settings = {
      "ssh.puchan.me" = {
        ProxyCommand = "${pkgs.cloudflared}/bin/cloudflared access ssh --hostname %h";
      };
      "github" = {
        HostName = "github.com";
        User = "git";
        IdentityFile = "~/.ssh/id_ed25519";
        IdentitiesOnly = "yes";
      };
      "github-8seneca" = {
        HostName = "github.com";
        User = "git";
        IdentityFile = "~/.ssh/8seneca";
        IdentitiesOnly = "yes";
      };
      "*" = {
        AddKeysToAgent = "yes";
      };
    };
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
  accounts.email = {
      maildirBasePath = "Mail";

      accounts = {
        gmail = {
          primary = true;
          address = "nguynhaiphu@gmail.com";
          userName = "nguynhaiphu";
          realName = "Nguyen Hai Phu";
          passwordCommand = "${pkgs.gnupg}/bin/gpg --no-tty -q -d ~/Mail/phu/pass.gpg";

          smtp = {
            host = "smtp.gmail.com";
            port = 587;
            tls = {
              enable = true;
              useStartTls = true;
            };
          };

          msmtp = {
            enable = true;
            extraConfig = {
              auth = "on";
              tls_trust_file = "/etc/ssl/certs/ca-certificates.crt";
              logfile = "~/.msmtp.log";
            };
          };
        };

        workmail = {
          address = "nguyenhaiphu06@gmail.com";
          userName = "nguyenhaiphu06";
          realName = "Nguyen Hai Phu";
          passwordCommand = "${pkgs.gnupg}/bin/gpg --no-tty -q -d ~/Mail/phu06/.pass06.gpg";

          smtp = {
            host = "smtp.gmail.com";
            port = 587;
            tls = {
              enable = true;
              useStartTls = true;
            };
          };

          msmtp = {
            enable = true;
            extraConfig = {
              auth = "on";
              tls_trust_file = "/etc/ssl/certs/ca-certificates.crt";
              logfile = "~/.msmtp.log";
          };
        };
      };
    };
  };

  # Lua config: shipped as-is. The compositor comes from modules/nixos/hyprland.nix.
  xdg.configFile."hypr/hyprland.lua".source = ./dotfiles/hypr/hyprland.lua;
}
