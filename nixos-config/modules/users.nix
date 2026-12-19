# User account
{ username, pkgs, ... }:

{
  users.users.${username} = {
    isNormalUser = true;
    description = username;

    # Login shell. This is the only place it can be set: changing it from the
    # user side (chsh) does not survive a rebuild, because NixOS regenerates
    # /etc/passwd from this option.
    shell = pkgs.fish;
    extraGroups = [
      "networkmanager"
      "wheel"
      "video"
      "render" # GPU access (vaapi / vulkan)
      "audio"
      "input" # controllers, some keyboards
    ];
    # No `packages` list here on purpose: user packages live in
    # home/cactoz/default.nix (home-manager) so they update with the flake.
  };

  # System side of fish: installs it and fills /etc/fish/ so the login shell
  # gets the nix profile dirs in $PATH. Required by the assertion that guards
  # users.users.<name>.shell. The interactive config itself lives in
  # home/cactoz/default.nix (programs.fish there).
  programs.fish.enable = true;

  # niri + SDDM need a user session that can talk to the seat.
  security.polkit.enable = true;
}
