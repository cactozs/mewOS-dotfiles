# mew.aqua shell bits

Installed from:
- https://github.com/cactozs/quickshell-mew-aqua  -> `~/.config/quickshell` (git clone, writable)
- https://github.com/cactozs/arch-dots            -> `~/.config/{niri,foot,gtk-3.0,gtk-4.0,qt5ct,qt6ct,nvim}`

`matugen/` here is a copy of `~/.config/matugen` — upstream does not ship these
files, but the shell needs them to build its palette from the wallpaper
(`services/Matugen.qml` runs `matugen image <wallpaper> -c colors.toml`).

NixOS changes made while installing:
- packages added to `home/cactoz/default.nix`
- `~/.config/niri/autostart.kdl`: polkit agent path is the nix profile libexec
  path, not `/usr/lib/polkit-gnome/...`
- `~/.config/niri/output.kdl`: single display at 0,0
