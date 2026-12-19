# Bootloader + kernel
{ pkgs, ... }:

{
  boot.loader.efi.efiSysMountPoint = "/boot";
  # GRUB must register itself in NVRAM: without this the firmware keeps booting
  # whatever was first in BootOrder (here: an old distro's \EFI\GRUB, whose
  # NixOS entry pointed at /boot/kernels copies that NixOS later deleted).
  boot.loader.efi.canTouchEfiVariables = true;

  boot.loader.grub = {
      enable = true;
      efiSupport = true;
      device = "nodev";
      configurationLimit = 5;
  };

  # Newest mainline kernel (better amdgpu / amd-pstate support on Rembrandt).
  # Pinned on purpose: `linuxPackages_latest` follows every kernel bump, which
  # rebuilds the kernel, all out-of-tree modules and the nvidia driver, and
  # pulls a fresh linux-firmware (~800 MiB) on an ordinary nixpkgs update.
  # To move to a newer kernel, change this one line deliberately.
  boot.kernelPackages = pkgs.linuxPackages_7_3;

  # Three seconds at the boot menu; the generations are still selectable.
  boot.loader.timeout = 3;

  boot.kernelParams = [
    # AMD P-State EPP driver for Zen3+ mobile (remove if the machine misbehaves).
    "amd_pstate=active"
    # Quiet boot.
    "quiet"
    "udev.log_level=3"
    # Hand the console over to Plymouth instead of printing kernel messages.
    "splash"
  ];

  boot.consoleLogLevel = 3;

  # Graphical boot splash, shown from the GRUB menu until SDDM starts.
  # Themes live in <package>/share/plymouth/themes/<name>; the name here must
  # match that directory. Swapping the look = change `theme` (and the package
  # if the theme comes from another source, see `themePackages`).
  #   catppuccin-plymouth        -> catppuccin-macchiato
  #   adi1090x-plymouth-themes   -> abstract_ring, hexagon, loader, hud, ...
  #   nixos-minimal              -> local theme (pkgs/plymouth-nixos-minimal.nix):
  #                                 black screen, white snowflake, thin bar.
  boot.plymouth = {
    enable = true;
    theme = "nixos-minimal";
    themePackages = [ (pkgs.callPackage ../pkgs/plymouth-nixos-minimal.nix { }) ];
  };

  # Early KMS for the Radeon iGPU so Plymouth renders at native resolution
  # from the very first frame; firmware for it is already in the initrd via
  # hardware.enableRedistributableFirmware (modules/optimize.nix).
  boot.initrd.kernelModules = [ "amdgpu" ];

  # Keep /tmp from growing forever (no tmpfs: 14 GiB RAM, big builds need the disk).
  boot.tmp.cleanOnBoot = true;
}
