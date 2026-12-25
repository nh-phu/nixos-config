{ pkgs, ... }:
let
  eighthours-unpacked = pkgs.stdenv.mkDerivation {
    pname = "8hours-unpacked";
    version = "0.5.5";

    # Private company .deb: register it in the Nix store on each machine via:
    #   nix-store --add-fixed sha256 /path/to/8hours-linux.deb
    # Replace the sha256 below with the output of:
    #   nix hash file --type sha256 --base32 /path/to/8hours-linux.deb
    src = pkgs.requireFile {
      name = "8hours-linux.deb";
      sha256 = "02be11d245e66c4258995a72c1ae4d53bb2f13c9d12de05bdef8e6390d613097";
      message = ''
        8hours-linux.deb is required. Run:
          nix-store --add-fixed sha256 ~/Documents/8seneca/8hours-linux.deb
      '';
    };

    nativeBuildInputs = [ pkgs.dpkg ];
    dontUnpack = true;

    installPhase = ''
      mkdir -p $out
      dpkg -x $src $out
    '';
  };

  eighthours = pkgs.buildFHSEnv {
    name = "8hours";
    targetPkgs = pkgs: with pkgs; [
      stdenv.cc.cc.lib
      zlib
      glib
      dbus
      fontconfig
      freetype
      libGL
      libdrm
      mesa
      libxkbcommon
      wayland
      libX11
      libxcb
      xcbutil
      xcbutilcursor
      xcbutilimage
      xcbutilkeysyms
      xcbutilrenderutil
      xcbutilwm
      libXext
      libXrender
      libXi
      libXrandr
      libXfixes
      polkit
    ];

    runScript = "${eighthours-unpacked}/opt/8hours/8hours";

    extraInstallCommands = ''
      if [ -f "${eighthours-unpacked}/usr/share/applications/8hours.desktop" ]; then
        mkdir -p $out/share/applications
        substitute "${eighthours-unpacked}/usr/share/applications/8hours.desktop" \
          "$out/share/applications/8hours.desktop" \
          --replace-fail "/opt/8hours/8hours" "$out/bin/8hours"
      fi
      if [ -d "${eighthours-unpacked}/usr/share/icons" ]; then
        mkdir -p $out/share
        cp -r "${eighthours-unpacked}/usr/share/icons" $out/share/
      fi
    '';
  };
in {
  environment.systemPackages = [ eighthours ];

  systemd.services."8hours-input" = {
    description = "8hours key press and click counts";
    wantedBy = [ "multi-user.target" ];
    serviceConfig = {
      ExecStart = "${eighthours}/bin/8hours --count-input";
      RuntimeDirectory = "8hours";
      Restart = "always";
      RestartSec = 5;
      ProtectHome = true;
      PrivateNetwork = true;
      DevicePolicy = "closed";
      DeviceAllow = "char-input r";
    };
  };

  # systemd.user.services."8hours" = {
  #   description = "8hours desktop app";
  #   wantedBy = [ "graphical-session.target" ];
  #   after = [ "graphical-session.target" ];
  #   partOf = [ "graphical-session.target" ];
  #   serviceConfig = {
  #     ExecStart = "${eighthours}/bin/8hours --background";
  #     Restart = "on-failure";
  #     RestartSec = 5;
  #   };
  # };
}
