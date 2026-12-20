# Desktop: niri (wayland) + SDDM with the qylock theme + audio/bluetooth/portals
{ pkgs, ... }:

{
  # ---------------------------------------------------------------- compositor
  programs.niri.enable = true;

  # xwayland-satellite lets X11 apps run under niri (niri spawns it itself),
  # the gst plugins feed the video background of the SDDM theme (qt6 multimedia
  # is already added by the qylock module).
  environment.systemPackages = with pkgs; [
    xwayland-satellite
    gst_all_1.gstreamer
    gst_all_1.gst-plugins-base
    gst_all_1.gst-plugins-good
    gst_all_1.gst-plugins-bad
    gst_all_1.gst-plugins-ugly
  ];

  # ------------------------------------------------------------------- graphics
  # AMD Radeon 680M (Rembrandt) iGPU.
  hardware.graphics = {
    enable = true;
    # 32-bit drivers for 32-bit games (Steam/Proton). They cost ~840 MiB of
    # nvidia lib32; programs.steam.enable below forces this on anyway.
    enable32Bit = true;
    extraPackages = with pkgs; [
      libva
      libvdpau-va-gl
    ];
  };

  # ---------------------------------------------------------------------- steam
  # Steam + Proton. The module adds the 32-bit graphics libs, the steam-hardware
  # udev rules and 32-bit pipewire/alsa support by itself. NVIDIA side: launch
  # games on the dGPU with `nvidia-offload steam` (modules/nvidia.nix).
  programs.steam.enable = true;

  # ------------------------------------------------------------ display manager
  services.displayManager = {
    defaultSession = "niri";
    sddm = {
      enable = true;
      wayland.enable = true;
    };
  };

  # qylock ships the SDDM themes and a Quickshell lockscreen fork.
  # `theme` is a directory name under qylock/themes/.
  # Only the SDDM theme is used: the lockscreen is the mew-aqua Quickshell
  # shell (`qs ipc call lock lock` in ~/.config/niri/keybinds.kdl), and the
  # qylock fork compiles ~590 MiB of Qt6 locally on every update.
  programs.qylock = {
    enable = true;
    theme = "last-of-us";
    sddm.enable = true;
    quickshell.enable = false;
  };

  # Native Wayland for Chromium/Firefox based browsers (Helium included).
  environment.sessionVariables = {
    NIXOS_OZONE_WL = "1";
    MOZ_ENABLE_WAYLAND = "1";
    ELECTRON_OZONE_PLATFORM_HINT = "auto";
  };

  # niri logs every config reload at DEBUG (the shell rewrites
  # ~/.config/niri/quickshell.kdl whenever the palette changes) and those lines
  # are half of the user journal. niri reads RUST_LOG; scope it to the unit
  # instead of exporting it to every Rust tool in the session.
  systemd.user.services.niri.environment.RUST_LOG = "info";

  # Qt palette: SystemTheme.qml writes ~/.config/qt6ct/colors/mew-aqua.conf,
  # and these two pieces make Qt apps actually read it. The option installs
  # qt5ct + qt6ct, sets QT_QPA_PLATFORMTHEME and adds the profile plugin dirs;
  # the value is named "qt5ct" but covers both, the qt6ct plugin registers
  # the keys "qt6ct" and "qt5ct".
  qt = {
    enable = true;
    platformTheme = "qt5ct";
  };

  # Screen reader / speech synthesis. NixOS enables it by default through
  # modules/services/misc/graphical-desktop.nix; nothing here uses TTS and the
  # closure (speech-dispatcher + espeak-ng + mbrola voices) is ~1.5 GiB.
  services.speechd.enable = false;

  # ------------------------------------------------------------------- portals
  xdg.portal = {
    enable = true;
    extraPortals = with pkgs; [
      xdg-desktop-portal-gtk
      xdg-desktop-portal-gnome
    ];
  };

  # -------------------------------------------------------------------- session
  # Realtime scheduling for pipewire/wireplumber. Without it the journal logs
  # "RTKit error: ServiceUnknown" on every boot and audio threads run at
  # normal priority, which crackles under a heavy build.
  security.rtkit.enable = true;

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
    wireplumber.enable = true;
  };

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };

  services.power-profiles-daemon.enable = true; # needed by niri's power menu
  services.upower.enable = true; # battery status in niri/waybar
  services.udisks2.enable = true; # mount USB drives without root
  services.gvfs.enable = true;
  services.gnome.gnome-keyring.enable = true; # secrets for browsers/ssh
  # services.tumbler.enable = true; # thumbnails for file managers (1 GiB closure)

  # ---------------------------------------------------------------- fonts/icons
  fonts.packages = with pkgs; [
    noto-fonts
    noto-fonts-cjk-sans
    noto-fonts-color-emoji
    dejavu_fonts
    liberation_ttf
    nerd-fonts.jetbrains-mono
    nerd-fonts.symbols-only
  ];
}
