# Locale, time zone and keyboard layouts (US + Russian)
{ ... }:

{
  time.timeZone = "Europe/Tallinn";

  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "et_EE.UTF-8";
    LC_IDENTIFICATION = "et_EE.UTF-8";
    LC_MEASUREMENT = "et_EE.UTF-8";
    LC_MONETARY = "et_EE.UTF-8";
    LC_NAME = "et_EE.UTF-8";
    LC_NUMERIC = "et_EE.UTF-8";
    LC_PAPER = "et_EE.UTF-8";
    LC_TELEPHONE = "et_EE.UTF-8";
    LC_TIME = "et_EE.UTF-8";
  };

  # Layouts for X11, Xwayland, the SDDM greeter and niri alike:
  # niri keeps its xkb block empty on purpose, so it reads these settings
  # from org.freedesktop.locale1 (`localectl status` shows them).
  services.xserver.xkb = {
    layout = "us,ru";
    options = "grp:alt_shift_toggle,grp_led:scroll";
    model = "pc105";
  };

  # Text console (TTY) stays US; Alt+Shift is only wired up inside Wayland/X.
  console.keyMap = "us";
}
