# OpenDeck (Stream Deck software) with built-in support for the FIFINE
# Ampligame D6 deck. The package itself comes from the opendeck-nix flake
# input (Deno frontend + Rust backend); here we add the D6 device plugin to
# its builtin plugins directory, which OpenDeck copies into its config dir on
# startup.
{ inputs, pkgs, ... }:

let
  ampd6 = pkgs.callPackage ../pkgs/opendeck-ampgd6.nix { };

  # Compiled GSettings schemas + a hicolor default icon theme, installed into
  # the system profile so `gsettings` (and GIO) find them via XDG_DATA_DIRS.
  # NixOS only compiles schemas when a GNOME desktop is enabled; nixpkgs puts
  # all app icons into hicolor, so that is the sane default theme here.
  iconThemeOverride = pkgs.writeText "zz-nixos-defaults.gschema.override" ''
    [org.gnome.desktop.interface]
    icon-theme='hicolor'
  '';
  gsettingsSchemas = pkgs.runCommand "gsettings-schemas" {
    nativeBuildInputs = [ pkgs.glib ];
  } ''
    mkdir -p $out/share/glib-2.0/schemas
    cp ${pkgs.gsettings-desktop-schemas}/share/gsettings-schemas/*/glib-2.0/schemas/*.xml \
      $out/share/glib-2.0/schemas/
    cp ${iconThemeOverride} $out/share/glib-2.0/schemas/
    glib-compile-schemas $out/share/glib-2.0/schemas
  '';
in
{
  nixpkgs.overlays = [
    (final: prev: {
      opendeck =
        (inputs.opendeck-nix.packages.${prev.stdenv.hostPlatform.system}.opendeck)
          .overrideAttrs (old: {
            postInstall = (old.postInstall or "") + ''
              mkdir -p $out/usr/lib/opendeck/plugins
              cp -r ${ampd6}/st.lynx.plugins.opendeck-ampgd6.sdPlugin \
                $out/usr/lib/opendeck/plugins/
            '';
            # wrapGAppsHook puts opendeck's own gsettings-desktop-schemas dir in
            # front of XDG_DATA_DIRS, shadowing the hicolor default from
            # gsettingsSchemas below (gsettings then says "Adwaita", which does
            # not exist -> OpenDeck's app launcher renders no app icons).
            # Prepending our schema dir makes the override win for OpenDeck and
            # the plugins it spawns.
            preFixup = (old.preFixup or "") + ''
              gappsWrapperArgs+=(--prefix XDG_DATA_DIRS : "${gsettingsSchemas}/share")
            '';
          });
    })
  ];

  environment.systemPackages = [
    pkgs.opendeck
    # OpenDeck's "Linux App Launcher" plugin resolves key icons via tux-icons,
    # which shells out to `gsettings get org.gnome.desktop.interface
    # icon-theme` and panics (killing the plugin before it launches anything)
    # if the gsettings tool or the schema is missing. Hence glib + schemas.
    pkgs.glib
    gsettingsSchemas
  ];

  # NixOS only links selected /share subdirs into the system profile; without
  # this the compiled schemas above never reach $XDG_DATA_DIRS.
  environment.pathsToLink = [ "/share/glib-2.0" ];

  # Elgato rules ship inside pkgs.opendeck; the D6 needs its own from
  # https://github.com/shugotekitten/opendeck-ampgd6/blob/main/40-opendeck-ampgd6.rules
  # Needs a name sorting BEFORE 73-seat-late.rules: that file is what actually
  # applies TAG+="uaccess" ACLs, so rules in 99-local.rules (extraRules) are
  # too late and the device stays root-only -> PermissionDenied.
  services.udev.packages = [
    pkgs.opendeck
    (pkgs.writeTextDir "lib/udev/rules.d/40-opendeck-ampgd6.rules" ''
      SUBSYSTEM=="usb", ATTRS{idVendor}=="3142", ATTRS{idProduct}=="0007", MODE="0660", TAG+="uaccess"
      KERNEL=="hidraw*", SUBSYSTEM=="hidraw", ATTRS{idVendor}=="3142", ATTRS{idProduct}=="0007", MODE="0660", TAG+="uaccess"
    '')
  ];
}
