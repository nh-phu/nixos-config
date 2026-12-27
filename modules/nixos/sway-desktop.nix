# sway-desktop.nix
#
#   wayland.windowManager.sway.config   keybindings, bars, input, output, colours, rules
#   programs.i3status                   status line for swaybar
#   programs.foot                       terminal (footclient for instant windows)
#   services.mako                       notifications
#   services.swayosd                    volume / brightness / caps-lock OSD
#   launcher: wmenu-run (dmenu for Wayland), j4-dmenu-desktop for .desktop apps
# KDE pieces kept: polkit agent and KWallet.
{ config, lib, pkgs, ... }:

let
  user = "puchan";
  polkitAgent = "${pkgs.kdePackages.polkit-kde-agent-1}/libexec/polkit-kde-authentication-agent-1";

  # NixOS side: HM must use the same D-Bus implementation as the system.
  dbusImplementation = config.services.dbus.implementation;
in
{
  ############################################################
  # Compositor and session (shows up as "sway" in SDDM)
  ############################################################
  programs.sway = {
    enable = true;
    wrapperFeatures.gtk = true;
    extraPackages = with pkgs; [ swaylock swayidle swaybg ];

    # The NVIDIA kernel module is loaded for PRIME offload, and sway refuses to
    # start with it unless told otherwise. These live here (not in HM) because
    # HM's package is null.
    extraOptions = [ "--unsupported-gpu" ];

    extraSessionCommands = ''
      # Render on the Intel iGPU first so the NVIDIA card can power down.
      # /dev/dri/igpu and /dev/dri/dgpu come from the udev rules below.
      export WLR_DRM_DEVICES=/dev/dri/igpu:/dev/dri/dgpu

      export QT_QPA_PLATFORM=wayland
      export QT_QPA_PLATFORMTHEME=gtk3
      export _JAVA_AWT_WM_NONREPARENTING=1
      export ELECTRON_OZONE_PLATFORM_HINT=auto
      export MOZ_ENABLE_WAYLAND=1
      export GTK_IM_MODULE="wayland;fcitx"
      export SDL_IM_MODULE=fcitx
    '';
  };

  services.udev = {
    # Stable names for the two GPUs (PCI 0000:00:02.0 = Intel, 0000:01:00.0 = NVIDIA,
    # matching intelBusId/nvidiaBusId in your hardware.nvidia block).
    # Verify with:  ls -l /dev/dri/
    extraRules = ''
      KERNEL=="card*", SUBSYSTEM=="drm", SUBSYSTEMS=="pci", KERNELS=="0000:00:02.0", SYMLINK+="dri/igpu"
      KERNEL=="card*", SUBSYSTEM=="drm", SUBSYSTEMS=="pci", KERNELS=="0000:01:00.0", SYMLINK+="dri/dgpu"
    '';
    # swayosd's rules let the "video" group change the backlight
    packages = [ pkgs.swayosd ];
  };
  users.users.${user}.extraGroups = [ "video" ];

  environment.sessionVariables = {
    NIXOS_OZONE_WL = "1";
    XDG_MENU_PREFIX = lib.mkDefault "plasma-";  # Dolphin "Open with" outside Plasma
  };

  ############################################################
  # KDE integration
  ############################################################
  # Portals: gtk default, wlr for screen capture, KDE's file chooser.
  xdg.portal = {
    enable = true;
    extraPortals = with pkgs; [
      kdePackages.xdg-desktop-portal-kde
      xdg-desktop-portal-gtk
    ];
    config.sway = lib.mkForce {
      default = [ "gtk" ];
      "org.freedesktop.impl.portal.ScreenCast" = [ "wlr" ];
      "org.freedesktop.impl.portal.Screenshot" = [ "wlr" ];
      "org.freedesktop.impl.portal.FileChooser" = [ "kde" ];
    };
  };

  # foot, i3status, mako and swayosd come from their Home Manager modules below.
  environment.systemPackages = with pkgs; [
    wmenu
    j4-dmenu-desktop
    satty
    adwaita-icon-theme
    wiremix
    wl-clipboard
    cliphist
    grim
    slurp
    libnotify
    kdePackages.polkit-kde-agent-1
    kdePackages.kwallet
    kdePackages.kwalletmanager
    kdePackages.dolphin
  ];

  ############################################################
  # Per-user config (Home Manager). Merges with your existing
  # home-manager.users.${user} definition.
  ############################################################
  home-manager.users.${user} = { pkgs, ... }:
    let
      mod = "Mod4";
      foot = "${pkgs.foot}/bin/foot";
      footclient = "${pkgs.foot}/bin/footclient";
      osd = "${pkgs.swayosd}/bin/swayosd-client";
      makoctl = "${pkgs.mako}/bin/makoctl";

      screenshot = "exec sh -c 'grim -g \"$(slurp)\" - | satty -f -'";
    in
    {
      # Run Wayland services (mako, swayosd) only inside the sway session.
      wayland.systemd.target = "sway-session.target";

      # ---------- sway ----------
      wayland.windowManager.sway = {
        enable = true;
        package = null;
        xwayland = true;
        systemd = {
          enable = true;
          inherit dbusImplementation;
        };

        config = {
          defaultWorkspace = "workspace number 1";
          modifier = mod;
          terminal = footclient;
          menu = "wmenu-run";

          fonts = { names = [ "monospace" ]; size = 10.0; };
          gaps.inner = 4;
          focus.followMouse = "no";

          window = {
            border = 1;
            titlebar = false;

            commands = [
              {
                criteria.app_id = "^(wiremix|bluetui|blueman-manager|nm-connection-editor|org\\.pulseaudio\\.pavucontrol|com\\.saivert\\.pwvucontrol|org\\.fcitx\\.fcitx5-config-qt|nwg-look|Lxappearance|opensnitch_ui)$";
                command = "floating enable, resize set 1070 800, move position center";
              }
              {
                criteria = { app_id = "firefox"; title = "^Picture-in-Picture$"; };
                command = "floating enable, sticky enable";
              }
              {
                criteria.title = "^Picture in picture$";
                command = "floating enable, sticky enable";
              }
            ];
          };

          floating = {
            border = 1;
            titlebar = false;
            modifier = mod;
            criteria = [
              { title = ".*Zalo.*"; }
              { title = ".*Extension.*Bitwarden.*"; }
              { app_id = "com\\.gabm\\.satty"; }
              { app_id = "org\\.telegram\\.desktop"; title = "^Media viewer$"; }
              { class = "steam"; title = "^Friends List$"; }
            ];
          };

          colors = {
            focused = {
              border = "#42A5F5"; background = "#1a1b26"; text = "#c0caf5";
              indicator = "#42A5F5"; childBorder = "#42A5F5";
            };
            focusedInactive = {
              border = "#505050"; background = "#1a1b26"; text = "#888888";
              indicator = "#505050"; childBorder = "#505050";
            };
            unfocused = {
              border = "#505050"; background = "#1a1b26"; text = "#888888";
              indicator = "#505050"; childBorder = "#505050";
            };
            urgent = {
              border = "#9b0000"; background = "#9b0000"; text = "#ffffff";
              indicator = "#9b0000"; childBorder = "#9b0000";
            };
          };

          seat.seat0.xcursor_theme = "Adwaita 24";

          input = {
            "type:keyboard" = {
              xkb_layout = "us";
              xkb_options = "compose:ralt";
            };
            "type:touchpad" = {
              dwt = "enabled";
              tap = "enabled";
              natural_scroll = "enabled";
            };
            "type:pointer" = {
              accel_profile = "adaptive";
              pointer_accel = "-1";
            };
          };

          # HDMI above the laptop panel, like your niri layout
          output = {
            "*".bg = "~/Pictures/wallpapers/socson.jpg fill";
            HDMI-A-1 = { mode = "1920x1080"; pos = "0 0"; };
            eDP-1 = { mode = "1920x1080"; pos = "0 1080"; };
          };

          # swaybar + i3status, i3 style
          bars = [
            {
              command = "swaybar";
              position = "top";
              statusCommand = "${pkgs.i3status}/bin/i3status";
              fonts = { names = [ "monospace" ]; size = 10.0; };
              extraConfig = "separator_symbol \" | \"";
              colors = {
                background = "#1a1b26";
                statusline = "#c0caf5";
                separator = "#505050";
                focusedWorkspace = { border = "#42A5F5"; background = "#42A5F5"; text = "#1a1b26"; };
                activeWorkspace = { border = "#505050"; background = "#1a1b26"; text = "#c0caf5"; };
                inactiveWorkspace = { border = "#1a1b26"; background = "#1a1b26"; text = "#7a7f99"; };
                urgentWorkspace = { border = "#9b0000"; background = "#9b0000"; text = "#ffffff"; };
              };
            }
          ];

          startup = [
            { command = "${foot} --server"; }
            { command = "wl-paste --watch cliphist store"; }
            { command = polkitAgent; }
            { command = ''sh -c 'f=$(find ~/wallpapers -type f 2>/dev/null | shuf -n 1); [ -n "$f" ] && swaymsg "output * bg \"$f\" fill"' ''; }
            { command = ''swayidle -w timeout 300 'swaylock -f' timeout 600 'swaymsg "output * power off"' resume 'swaymsg "output * power on"' before-sleep 'swaylock -f' ''; }
          ];

          # Replaces HM's default keybindings entirely: this is your own scheme.
          keybindings = {
            # apps
            "${mod}+Return" = "exec ${footclient}";
            "${mod}+space" = "exec wmenu-run";
            "${mod}+Shift+space" = "exec j4-dmenu-desktop --dmenu='wmenu -l 12' --term=${footclient}";
            "${mod}+v" = "exec sh -c 'cliphist list | wmenu -l 15 | cliphist decode | wl-copy'";
            "${mod}+b" = "exec firefox";
            "${mod}+e" = "exec dolphin";
            "${mod}+z" = "exec sh -c 'pkill fcitx5 || fcitx5'";
            "${mod}+Shift+a" = "exec ${footclient} -a wiremix -e wiremix";
            "${mod}+Shift+b" = "exec ${footclient} -a bluetui -e bluetui";
            "${mod}+n" = "exec ${makoctl} restore";
            "${mod}+w" = "bar mode toggle";
            "--locked ${mod}+Mod1+l" = "exec swaylock -f";
            "${mod}+q" = "kill";
            "${mod}+Shift+c" = "reload";

            # screenshots
            "Print" = screenshot;
            "${mod}+Shift+s" = screenshot;
            "Ctrl+Print" = "exec sh -c 'grim - | satty -f -'";

            # swayosd: volume, mic, brightness, caps lock
            "--locked XF86AudioRaiseVolume" = "exec ${osd} --output-volume raise";
            "--locked XF86AudioLowerVolume" = "exec ${osd} --output-volume lower";
            "--locked XF86AudioMute" = "exec ${osd} --output-volume mute-toggle";
            "--locked XF86AudioMicMute" = "exec ${osd} --input-volume mute-toggle";
            "--locked XF86MonBrightnessUp" = "exec ${osd} --brightness raise";
            "--locked XF86MonBrightnessDown" = "exec ${osd} --brightness lower";
            "--release Caps_Lock" = "exec ${osd} --caps-lock";

            # Switch to workspace
            "${mod}+1" =  "workspace number 1";
            "${mod}+2" =  "workspace number 2";
            "${mod}+3" =  "workspace number 3";
            "${mod}+4" =  "workspace number 4";
            "${mod}+5" =  "workspace number 5";
            "${mod}+6" =  "workspace number 6";
            "${mod}+7" =  "workspace number 7";
            "${mod}+8" =  "workspace number 8";
            "${mod}+9" =  "workspace number 9";
            "${mod}+0" =  "workspace number 10";
            # Move focused container to workspace
            "${mod}+Shift+1" = "move container to workspace number 1";
            "${mod}+Shift+2" = "move container to workspace number 2";
            "${mod}+Shift+3" = "move container to workspace number 3";
            "${mod}+Shift+4" = "move container to workspace number 4";
            "${mod}+Shift+5" = "move container to workspace number 5";
            "${mod}+Shift+6" = "move container to workspace number 6";
            "${mod}+Shift+7" = "move container to workspace number 7";
            "${mod}+Shift+8" = "move container to workspace number 8";
            "${mod}+Shift+9" = "move container to workspace number 9";
            "${mod}+Shift+0" = "move container to workspace number 10";
            # focus and move (your niri hjkl keys)
            "${mod}+h" = "focus left";
            "${mod}+l" = "focus right";
            "${mod}+j" = "focus down";
            "${mod}+k" = "focus up";
            "${mod}+Shift+h" = "move left";
            "${mod}+Shift+l" = "move right";
            "${mod}+Shift+j" = "move down";
            "${mod}+Shift+k" = "move up";

            # monitors on the arrow keys, like niri
            "${mod}+Left" = "focus output left";
            "${mod}+Right" = "focus output right";
            "${mod}+Up" = "focus output up";
            "${mod}+Down" = "focus output down";
            "${mod}+Shift+Left" = "move container to output left";
            "${mod}+Shift+Right" = "move container to output right";
            "${mod}+Shift+Up" = "move container to output up";
            "${mod}+Shift+Down" = "move container to output down";

            # workspaces
            "${mod}+Tab" = "workspace back_and_forth";
            "${mod}+Page_Down" = "workspace next";
            "${mod}+Page_Up" = "workspace prev";

            # layout (sway has no automatic columns, so pick the split yourself)
            "${mod}+bracketleft" = "splith";
            "${mod}+bracketright" = "splitv";
            "${mod}+t" = "layout toggle tabbed split";
            "${mod}+f" = "fullscreen toggle";
            "${mod}+m" = "floating toggle";
            "${mod}+Shift+m" = "focus mode_toggle";
            "${mod}+minus" = "resize shrink width 10 ppt";
            "${mod}+equal" = "resize grow width 10 ppt";
            "${mod}+Shift+minus" = "resize shrink height 10 ppt";
            "${mod}+Shift+equal" = "resize grow height 10 ppt";

            # session
            "${mod}+Shift+p" = "exec swaymsg 'output * power toggle'";
            "${mod}+Shift+F4" = "exit";
            "Ctrl+Alt+Delete" = "exit";
          };
        };
      };

      # ---------- status line ----------
      programs.i3status = {
        enable = true;
        enableDefault = false;
        general = {
          interval = 5;
          output_format = "i3bar";
        };
        modules = {
          "wireless _first_" = {
            position = 1;
            settings = { format_up = "W: %essid %quality"; format_down = "W: down"; };
          };
          "ethernet _first_" = {
            position = 2;
            settings = { format_up = "E: %ip"; format_down = "E: down"; };
          };
          "battery all" = {
            position = 3;
            settings = {
              format = "%status %percentage %remaining";
              status_chr = "CHR";
              status_bat = "BAT";
              status_full = "FULL";
              low_threshold = 15;
            };
          };
          cpu_usage = { position = 4; settings.format = "CPU %usage"; };
          memory = { position = 5; settings.format = "MEM %used"; };
          "volume master" = {
            position = 6;
            settings = { format = "VOL %volume"; format_muted = "VOL muted"; device = "pulse"; };
          };
          "tztime local" = { position = 7; settings.format = "%a %d %b %H:%M"; };
        };
      };

      # ---------- terminal ----------
      programs.foot = {
        enable = true;
        settings.main = {
          font = "FiraCode Nerd Font:size=12";
          pad = "1x1";
        };
      };

      # ---------- OSD ----------
      services.swayosd = {
        enable = true;
        topMargin = 0.85;
      };

      # ---------- notifications ----------
      services.mako = {
        enable = true;
        settings = {
          anchor = "top-right";
          default-timeout = 6000;
          margin = "10";
          border-size = 1;
          border-radius = 6;
          background-color = "#1a1b26e6";
          text-color = "#c0caf5";
          border-color = "#42A5F5";
        };
      };
    };
}

# After first login, check:
#   ls -l /dev/dri/                                        # igpu and dgpu symlinks exist
#   systemctl --user status swayosd mako                   # running, and only in the sway session
#   busctl --user list | grep -E 'secrets|Notifications'   # kwalletd6 and mako own them
#   swaymsg -t get_outputs                                 # eDP-1 and HDMI-A-1 present
