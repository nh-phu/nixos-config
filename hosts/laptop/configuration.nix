{ ... }: {
  imports = [
    ./hardware-configuration.nix
    ../../modules/nixos
  ];

  networking.hostName = "vegapunk";
  time.timeZone = "Asia/Ho_Chi_Minh";
  i18n.defaultLocale = "en_US.UTF-8";

  fileSystems = {
    "/".options = [ "compress=zstd" "noatime" ];
    "/var/log".options = [ "compress=zstd" "noatime" ];
    "/nix".options = [ "compress=zstd" "noatime" ];
    "/home".options = [ "compress=zstd" "noatime" ];
    "/swap".options = [ "noatime" ];

    "/home/puchan/media" = {
      device = "/dev/disk/by-uuid/FFDF-55FB";
      fsType = "exfat";
      options = [ "uid=1000" "gid=100" "fmask=0133" "dmask=0022" "noatime" "nofail" ];
    };
  };

  system.stateVersion = "26.11";
}
