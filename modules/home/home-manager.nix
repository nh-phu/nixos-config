{ pkgs, ... }: {
  home.username = "puchan";
  home.homeDirectory = "/home/puchan";
  home.stateVersion = "26.11";
  programs.home-manager.enable = true;

  home.packages = with pkgs; [
    # Existing tools
    urlscan w3m zathura imv xdg-utils htop jq ripgrep watch
    firefox playerctl
    fastfetch

    # CLI & system utilities
    aspell aspellDicts.en awscli2 bat bc bluetui cava chafa cliphist
    cloudflared cowsay dateutils diffstat djvulibre dua duf
    fclones fortune grc highlight imagemagick inotify-tools
    docker-compose lazydocker lazygit mediainfo nmap ouch p7zip pamixer poppler-utils
    qrencode rsync sl sshfs tmux trash-cli unrar unzip
    whois yt-dlp zip cloudflare-warp

    # Dev tools & global LSPs
    bash-language-server entr gh git-lfs graphviz hyperfine fzf
    lua-language-server stylua yaml-language-server
    tree-sitter codespell nixd nixfmt
    intellij-idea vscode
    llm-agents.claude-code
    llm-agents.claude-desktop
    llm-agents.antigravity-cli

    # Desktop, media, productivity & gaming
    ani-cli calcurse chromium dbeaver-bin discord easyeffects
    ghostty gimp irssi kiwix komikku krita libreoffice localsend
    mpc mpd mpv newsboat nicotine-plus obsidian
    picard bruno bruno-cli qbittorrent qutebrowser rmpc spotify
    tauon thunderbird vlc zim calibre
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
    DOCKER_HOST="unix://$XDG_RUNTIME_DIR/podman/podman.sock";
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

  programs.ghostty = {
    enable = true;
    enableBashIntegration = true;
    enableFishIntegration = true;
    settings = {
      font-family = "FiraCode Nerd Font";
      font-feature = "-calt, -liga, -dlig";
      font-size = 12;
      window-decoration="client";
      keybind = "ctrl+enter=unbind";
      quit-after-last-window-closed = "true";
      quit-after-last-window-closed-delay = "5m";
    };
  };
  programs.obs-studio = {
    enable = true;
    plugins = with pkgs.obs-studio-plugins; [
      wlrobs
      obs-backgroundremoval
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

  programs.gpg = {
    enable = true;
    settings = {
      default-key = "9620DA1A1BB05103";
    };
  };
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
    "nvim/init.lua".source = ./dotfiles/nvim/init.lua;
    "nvim/ftplugin".source = ./dotfiles/nvim/ftplugin;
    "nvim/stylua.toml".source = ./dotfiles/nvim/stylua.toml;
    "neomutt/mailcap".source = ./dotfiles/neomutt/mailcap;
  };

  programs.neovim = {
    enable = true;
    defaultEditor = true;
    viAlias = true;
    vimAlias = true;
  };

  programs.neomutt = {
    enable = true;
    sidebar.enable = true;
    sort = "threads";
    checkStatsInterval = 60;
    settings = {
      edit_headers = "yes";
      send_charset = "us-ascii:utf-8";
      charset = "UTF-8";
      sort_aux = "reverse-last-date-received";
      mailcap_path = "~/.config/neomutt/mailcap";
      attach_save_dir = "~/Downloads";
      pager_stop = "yes";
      mail_check = "60";
      timeout = "60";
      ssl_force_tls = "yes";
    };
    macros = [
      {
        map = [ "index" "pager" ];
        key = "\\cb";
        action = "<pipe-message> urlscan<Enter>";
      }
      {
        map = [ "attach" "compose" ];
        key = "\\cb";
        action = "<pipe-entry> urlscan<Enter>";
      }
    ];
    binds = [
      { map = [ "index" ]; key = "g"; action = "noop"; }
      { map = [ "index" ]; key = "gg"; action = "first-entry"; }
      { map = [ "index" ]; key = "G"; action = "last-entry"; }
      { map = [ "index" ]; key = "j"; action = "next-entry"; }
      { map = [ "index" ]; key = "k"; action = "previous-entry"; }
      { map = [ "index" ]; key = "\\Cj"; action = "sidebar-next"; }
      { map = [ "index" ]; key = "\\Ck"; action = "sidebar-prev"; }
      { map = [ "index" ]; key = "\\Co"; action = "sidebar-open"; }
      { map = [ "pager" ]; key = "j"; action = "next-line"; }
      { map = [ "pager" ]; key = "k"; action = "previous-line"; }
      { map = [ "pager" ]; key = "\\Cn"; action = "next-entry"; }
      { map = [ "pager" ]; key = "\\Cp"; action = "previous-entry"; }
      { map = [ "pager" "browser" ]; key = "gg"; action = "top-page"; }
      { map = [ "pager" "browser" ]; key = "G"; action = "bottom-page"; }
      { map = [ "pager" "browser" ]; key = "\\Cd"; action = "half-down"; }
      { map = [ "pager" "browser" ]; key = "\\Cu"; action = "half-up"; }
      { map = [ "editor" ]; key = "<Tab>"; action = "complete-query"; }
      { map = [ "editor" ]; key = "^T"; action = "complete"; }
      { map = [ "index" "pager" ]; key = "B"; action = "sidebar-toggle-visible"; }
    ];
    extraConfig = ''
      set index_format = "%4C %Z %{%d/%m/%Y} %-15.15L (%?l?%4l&%4c?) %s"
      auto_view text/html
      alternative_order text/plain text/html text/*
    '';
  };

  programs.mbsync.enable = true;
  services.mbsync = {
    enable = true;
    frequency = "*:0/30";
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
        userName = "nguynhaiphu@gmail.com";
        realName = "Nguyen Hai Phu";
        passwordCommand = "${pkgs.gnupg}/bin/gpg --no-tty -q -d ~/Mail/phu/pass.gpg";
        maildir.path = "phu";
        folders = {
          inbox = "Inbox";
          drafts = "[Gmail].Drafts";
          sent = "[Gmail].Sent Mail";
          trash = "[Gmail].Trash";
        };
        imap = {
          host = "imap.gmail.com";
          port = 993;
          tls.enable = true;
        };
        mbsync = {
          enable = true;
          create = "both";
          expunge = "both";
          patterns = [ "*" ];
          flatten = ".";
          subFolders = "Verbatim";
          extraConfig.account.AuthMechs = "PLAIN";
        };
        neomutt = {
          enable = true;
          extraMailboxes = [
            "[Gmail].All Mail"
            "[Gmail].Important"
            "[Gmail].Starred"
            "[Gmail].Sent Mail"
            "[Gmail].Drafts"
            "[Gmail].Trash"
            "github"
            "Kernel"
            "School"
            "School.USTH"
            "Français"
            "Issue"
            "Bill"
            "Oldie"
            "[Gmail].Spam"
          ];
        };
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
        userName = "nguyenhaiphu06@gmail.com";
        realName = "Nguyen Hai Phu";
        passwordCommand = "${pkgs.gnupg}/bin/gpg --no-tty -q -d ~/Mail/phu06/.pass06.gpg";
        maildir.path = "phu06";
        folders = {
          inbox = "Inbox";
          drafts = "[Gmail].Drafts";
          sent = "[Gmail].Sent Mail";
          trash = "[Gmail].Trash";
        };
        imap = {
          host = "imap.gmail.com";
          port = 993;
          tls.enable = true;
        };
        mbsync = {
          enable = true;
          create = "both";
          expunge = "both";
          patterns = [ "*" ];
          flatten = ".";
          subFolders = "Verbatim";
          extraConfig.account.AuthMechs = "PLAIN";
        };
        neomutt = {
          enable = false;
          extraMailboxes = [
            "[Gmail].All Mail"
            "[Gmail].Important"
            "[Gmail].Starred"
            "[Gmail].Sent Mail"
            "[Gmail].Drafts"
            "[Gmail].Trash"
            "Employ"
            "[Gmail].Spam"
          ];
        };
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
