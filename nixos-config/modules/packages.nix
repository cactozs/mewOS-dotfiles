# System-wide packages
{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    # --- basics -------------------------------------------------------------
    git
    efibootmgr
    wget
    curl
    unzip
    zip
    xz
    file
    jq
    tree
    pciutils
    usbutils
    lsof
    htop
    lm_sensors # `sensors`: CPU/NVMe temperatures, fan
    tealdeer # `tldr`

    # --- shell / editors ----------------------------------------------------
    neovim
    ripgrep
    fzf
    bat
    eza

    # --- desktop apps -------------------------------------------------------
    # terminal is foot (quickshell-mew-aqua / arch-dots keybinds use it)
    helium # from the helium flake input (overlay)
    pavucontrol
    playerctl
    brightnessctl
    wl-clipboard
    cliphist
    nautilus
    xdg-utils
    telegram-desktop # messenger (Qt6; runs X11/XWayland under niri if needed)
    vlc # media player (Qt5; the palette comes from qt5ct in modules/desktop.nix)
    prismlauncher # Minecraft launcher (Qt6 + bundled JRE 21)

    # --- development --------------------------------------------------------
    nodejs_27
    bun

    # --- Blood-lang tools (see pkgs/bgrep.nix, pkgs/bfd.nix) ----------------
    bgrep # ripgrep-compatible, faster
    bfd # fd-compatible, faster
  ];

  environment.shellAliases = {
    # the usual "did you mean" guard while learning bgrep
    rg = "bgrep";
  };
}
