{ ... }:

{
  imports = [
    ./hardware-configuration.nix

    ../../system/common
    ../../system/efi-boot.nix
    ../../system/graphical.nix
    ../../system/kmicklas.nix
    ../../system/libinput.nix
    ../../system/media-keys.nix
    ../pej/cache-client.nix
  ];

  boot.loader.systemd-boot.configurationLimit = 3;

  boot.initrd.luks.devices = {
    root = {
      device = "/dev/disk/by-uuid/03f795b1-3449-44ed-992f-133c0691241d";
      allowDiscards = true;
    };
  };

  # Keep these in sync with hardware-configuration.nix
  fileSystems."/".options = [ "noatime" ];
  fileSystems."/nix".options = [ "noatime" ];
  fileSystems."/home".options = [ "noatime" ];
  fileSystems."/boot".options = [ "noatime" ];

  networking.hostId = "96a6ca18";

  nix.nixPath = [ ("nixos-config=" + builtins.toPath ./default.nix) ];

  services.automatic-timezoned.enable = true;

  services.geoclue2.enable = true;

  system.stateVersion = "26.11";
}
