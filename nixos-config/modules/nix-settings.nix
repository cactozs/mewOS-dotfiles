# Nix daemon, flakes and store maintenance
{ ... }:

{
  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];

    # Let wheel users use flakes/build remotely and keep sandboxed builds happy.
    trusted-users = [
      "root"
      "@wheel"
    ];

    # Deduplicate identical files in the store (hard links) instead of
    # rewriting them later with `nix-store --optimise`.
    auto-optimise-store = true;

    # 12 threads but only 14 GiB of RAM: 12 parallel link steps spend more time
    # in swap/OOM than in cc. 4 jobs, each with all 12 cores, is faster here.
    max-jobs = 4;
    cores = 0;

    # Free the store during a build instead of failing on a full disk.
    min-free = 5368709120; # 5 GiB
    max-free = 21474836480; # 20 GiB

    # Faster parallel downloads.
    connect-timeout = 5;
    download-buffer-size = "268435456"; # 256 MiB
    http-connections = 25;
  };

  # Builds must never starve the desktop (niri, pipewire, quickshell).
  nix.daemonCPUSchedPolicy = "batch";
  nix.daemonIOSchedClass = "best-effort";
  nix.daemonIOSchedPriority = 5;

  # Weekly garbage collection, keep two weeks of history.
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };

  # Old generations of the system profile are what eat the disk.
  nix.optimise.automatic = true;

  nixpkgs.config.allowUnfree = true;

  # Handy convenience commands.
  environment.systemPackages = [ ];
  programs.nix-ld.enable = true;
}
