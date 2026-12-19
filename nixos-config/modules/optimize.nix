# System tuning: swap, IO, kernel, disk hygiene
{ ... }:

{
  # ---------------------------------------------------------------- compressed RAM
  # zram is much faster than the swap partition for a 14 GiB laptop; the disk
  # swap stays as an emergency overflow (lower priority).
  zramSwap = {
    enable = true;
    algorithm = "zstd";
    memoryPercent = 50; # ~7 GiB of compressed swap: room for kernel/nvidia builds
    priority = 5;
  };

  # -------------------------------------------------------------------- sysctl
  boot.kernel.sysctl = {
    # Prefer cache over swapping; zram absorbs the pressure.
    "vm.swappiness" = 10;
    "vm.page-cluster" = 0; # one page per zram swap-in instead of 8
    "vm.vfs_cache_pressure" = 50;
    "vm.dirty_ratio" = 10;
    "vm.dirty_background_ratio" = 5;
    "vm.max_map_count" = 2147483642; # games / Wine / Proton

    # BBR congestion control — better throughput and latency on wifi.
    "net.core.default_qdisc" = "fq";
    "net.ipv4.tcp_congestion_control" = "bbr";

    # More inotify watchers for language servers / VS Code / file watchers.
    "fs.inotify.max_user_watches" = 524288;
    "fs.inotify.max_user_instances" = 1024;

    # Slightly stricter kernel info exposure.
    "kernel.dmesg_restrict" = 1;
    "kernel.kptr_restrict" = 2;
  };

  # ---------------------------------------------------------------- disk hygiene
  services.fstrim.enable = true; # weekly TRIM for the NVMe

  # Cap the journal so it cannot eat the root filesystem.
  services.journald.settings.Journal = {
    SystemMaxUse = "500M";
    SystemMaxFileSize = "50M";
  };

  # Skip building NixOS manuals/dev docs on every rebuild (saves minutes + GBs).
  documentation.nixos.enable = false;
  documentation.dev.enable = false;

  # Fewer surprises from firmware: enable the redistributable/CPU microcode
  # updates (hardware-configuration.nix already turns amd microcode on).
  hardware.enableRedistributableFirmware = true;

  # LVFS firmware updates (`fwupdmgr`), e.g. NVMe/BIOS where the vendor ships them.
  services.fwupd.enable = true;

  # Kill the largest process instead of letting the 14 GiB machine thrash/OOM.
  # Kill a runaway build, never the session: the desktop processes are
  # explicitly spared and nix/compilers are the preferred victims.
  services.earlyoom = {
    enable = true;
    freeMemThreshold = 5; # percent
    freeSwapThreshold = 10;
    extraArgs = [
      "--prefer"
      "^(nix|nix-daemon|cc1plus|rustc|gcc|ld|node)$"
      "--avoid"
      "^(niri|Xwayland|pipewire|wireplumber|quickshell|sddm)$"
    ];
  };
}
