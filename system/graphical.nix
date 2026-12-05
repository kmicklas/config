{ pkgs, ... }:

{
  environment.systemPackages = [
    (pkgs.symlinkJoin {
      name = "gparted-with-shell";
      paths = [ pkgs.gparted ];
      nativeBuildInputs = [ pkgs.makeWrapper ];
      postBuild = ''
        # pkexec requires SHELL to match an entry in /etc/shells.
        rm "$out/bin/gparted" "$out/share/applications/gparted.desktop"
        makeWrapper "${pkgs.gparted}/bin/gparted" "$out/bin/gparted" --set SHELL /bin/sh
        substitute "${pkgs.gparted}/share/applications/gparted.desktop" \
          "$out/share/applications/gparted.desktop" \
          --replace-fail "Exec=${pkgs.gparted}/bin/gparted" "Exec=$out/bin/gparted"
      '';
    })
  ];

  fonts.fontDir.enable = true;
  fonts.enableGhostscriptFonts = true;
  fonts.packages = with pkgs; [
    corefonts
    google-fonts
    noto-fonts
    noto-fonts-cjk-sans
    noto-fonts-color-emoji
    source-han-sans
    ubuntu-sans
    unifont
    wqy_microhei
    wqy_zenhei
  ];

  hardware.bluetooth.enable = true;
  hardware.bluetooth.settings = {
    General = {
      Enable = "Source,Sink,Media,Socket";
    };
  };

  security.rtkit.enable = true;
  services.pipewire.enable = true;
  services.pipewire.alsa.enable = true;
  services.pipewire.alsa.support32Bit = true;
  services.pipewire.pulse.enable = true;

  networking.networkmanager.enable = true;
  networking.dhcpcd.enable = false;

  services.printing.enable = true;

  services.displayManager.gdm.enable = true;

  programs.niri.enable = true;
  security.pam.services.swaylock = { };

  security.polkit.enable = true;
  security.polkit.enablePkexecWrapper = true;

  services.flatpak.enable = true;

  i18n.inputMethod.enable = true;
  i18n.inputMethod.type = "ibus";
  i18n.inputMethod.ibus.engines = with pkgs.ibus-engines; [ anthy libpinyin ];

  services.logind.settings.Login = {
    HandleLidSwitchDocked = "suspend";
    HandlePowerKey = "suspend";
  };

  # Prevent user services from blocking shutdown for a long time
  systemd.settings.Manager = {
    DefaultTimeoutStopSec = "20s";
  };

  programs.steam.enable = true;
  programs.steam.remotePlay.openFirewall = true;
  programs.steam.dedicatedServer.openFirewall = true;
  programs.steam.gamescopeSession.enable = true;
}
