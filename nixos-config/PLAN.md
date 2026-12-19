# Plan: optimize the system and its rebuild

> **Status (2026-12-13):** phases 1–2 are implemented and the configuration
> builds (`nixos-rebuild build` → `/nix/store/msbyqr6f…-nixos-system`).
> New closure: **8.74 GiB**, 1482 paths (was 11.6 GiB, 1630).
> Activation needs root: `cd ~/nixos-config && ./apply.sh`, then
> `doas nix-collect-garbage -d` to reclaim the old closures.
>
> Done: git repo + `.gitignore`, `max-jobs = 4`, daemon batch/IO priority,
> auto-GC thresholds, kernel pinned to 7.3, root-free `apply.sh`
> (build → switch), `services.speechd = false`, `qylock.quickshell = false`,
> breeze → Bibata cursors (+ niri `xcursor-theme`), `enable32Bit = false`,
> `nvtopPackages.nvidia` → `nvtop`, tumbler off, zram 50 %, earlyoom
> prefer/avoid, `boot.loader.timeout = 3` (multi-boot menu).
>
> Kept on purpose: nautilus + gvfs + `xdg-desktop-portal-gnome` (file manager,
> trash, screen sharing) and `telegram-desktop`/`helium`. Removing them is
> another −2.9 GiB; see phase 2.

Measured baseline (2026-12-13, Ryzen 5 7535HS, 14 GiB RAM, 12 threads, ext4, kernel 7.3.8):

| metric | value |
| --- | --- |
| flake eval (`nix eval …toplevel.drvPath`) | 6.9 s |
| system closure | **11.6 GiB**, 1630 store paths |
| /nix/store | 24 GiB, 19690 paths |
| dead paths awaiting GC | 713 |
| nixpkgs sources in store | 3 × 657 MiB |
| root fs | 28 G / 123 G used |

Biggest closure contributors (`nix path-info -rS`):

| path | closure | note |
| --- | --- | --- |
| telegram-desktop | 2.0 GiB | desktop app |
| qylock-quickshell | 2.07 GiB | built from source, no cache |
| kdePackages.breeze | 1.8 GiB | **only used as a cursor theme** |
| speech-dispatcher | 1.55 GiB | on by default via `graphical-desktop.nix` |
| ├ espeak-ng / mbrola-voices | 0.98 / 0.65 GiB | TTS data, unused |
| helium | 1.39 GiB | prebuilt |
| qtspeech | 1.35 GiB | pulled in by breeze |
| nvidia-x11 + bin + lib32 | 1.14 + 1.16 + 0.84 GiB | lib32 only for 32-bit games |
| nautilus / tumbler / gvfs | 1.1 / 1.0 / 0.76 GiB | file-manager stack |
| linux-firmware | 850 + 779 MiB | two versions kept |

## Phase 1 — rebuild speed (config only, reversible)

1. **`git init` + `.gitignore`** (`result`, `*.hm-backup`, `quickshell/**/out`).
   Non-git flakes get their whole directory copied to the store on every eval;
   git also gives diffs and rollback points. `--impure` disappears from workflows.
2. **`nix.settings.max-jobs = 4`** (instead of `"auto"` = 12 on this box).
   12 parallel link steps on 14 GiB RAM = OOM kills and swap thrash, which is
   slower than 4 clean jobs. `cores = 0` (all 12 for one job) stays.
3. **`nix.daemonCPUSchedPolicy = "batch"`, `nix.daemonIOSchedClass = "best-effort"`,
   `nix.daemonIOSchedPriority = 5`** — builds stop starving the desktop.
4. **Pin the kernel**: `boot.kernelPackages = linuxPackages_7_3` instead of
   `linuxPackages_latest`. Every nixpkgs bump currently rebuilds the kernel,
   all out-of-tree modules, nvidia-kernel-module and re-fetches a new
   linux-firmware (two copies already in store). Bump it deliberately.
   Keep `_latest` for one cycle if amdgpu regresses.
5. **Auto-GC during builds**: `nix.settings.min-free = "5G"`, `max-free = "20G"`
   so a long update cannot die on a full disk.
6. **`apply.sh` improvements**: `exec doas nixos-rebuild switch --flake "$FLAKE" "$@"`,
   `--log-format internal-json -v |& nom` when `nix-output-monitor` is installed,
   and a `--dry` path using `build` + `switch` so a failed eval costs nothing.
7. **Optional: `nh`** (nix-helper) as the everyday driver — incremental build
   tree, `nh clean`, fewer keystrokes. Adds one small closure.
8. **qylock is the uncached build.** Its flake has no `nixConfig`/cache, so
   updating it compiles the quickshell fork (≈590 MiB output, Qt6) locally.
   Options: leave the input pinned and update it rarely, or add a cachix
   substituter if upstream publishes one (none today).

## Phase 2 — system weight and tuning

1. **`services.speechd.enable = false`** — `nixos/modules/services/misc/graphical-desktop.nix`
   sets it to `mkDefault true`. Nothing here uses TTS:
   **−1.5 GiB closure** (speech-dispatcher + espeak-ng + mbrola voices).
2. **Replace `kdePackages.breeze` with a cursor-only theme** (bibata, phinger,
   or breeze's cursors output). **−1.7 GiB closure**, and it also drops the
   `qtspeech`/KDE-frameworks chain (another −1.35 GiB).
3. **Drop the file-manager stack** if `nautilus`/`tumbler`/`gvfs` are not used
   in the niri session: **−2.8 GiB**. Keep `udisks2` for automounting USB.
4. **`hardware.graphics.enable32Bit = false`** unless 32-bit games are played
   (nvidia lib32 alone is 842 MiB).
5. **`nvtopPackages.nvidia` → `nvtop`** — deprecated alias, prints an eval
   warning on every rebuild.
6. **zram `memoryPercent` 25 → 50** (`zstd`), `vm.page-cluster = 0`; add
   `services.earlyoom.extraArgs = [ "--prefer" "^(nix|cc1plus|rustc|node|helium)$"
   "--avoid" "^(niri|Xwayland|pipewire|quickshell)$" ]` so a heavy build kills
   itself, never the session.
7. **Faster boot**: `boot.initrd.systemd.enable = true` (timeout stays 3: multi-boot).
8. **`nix-collect-garbage -d`** now: 713 dead paths, two stale nixpkgs sources
   (1.3 GiB) and old firmware copies. Expect 5–8 GiB back.
9. **Keep** `auto-optimise-store = true` (cheap on text-heavy stores) and the
   weekly `nix.optimise`; the real disk hog is generations, and
   `--delete-older-than 14d` already covers that.

## Phase 3 — verification

```sh
cd /home/cactoz/nixos-config
nix flake check                      # eval + formatting, no build
time nix eval --raw .#nixosConfigurations.nixos.config.system.build.toplevel.drvPath
doas nixos-rebuild dry-activate --flake .#nixos     # what actually changes
doas nixos-rebuild switch --flake .#nixos
nix path-info -rS /run/current-system | wc -l       # path count
nix path-info -S /run/current-system                # closure size
```

Success criteria: eval ≤ 5 s, cold `switch` after `nix flake update` down from
its current value (measure once first), closure ≤ 8 GiB, desktop stays
responsive during a build.

Rollback: `doas nixos-rebuild switch --rollback`, plus git for the config.

## Risks

- Pinning the kernel can lose a fix Rembrandt needs — keep the old generation
  bootable (`configurationLimit = 5` already).
- `max-jobs = 4` makes single huge builds (qylock, kernel) marginally longer on
  paper, but avoids the OOM restarts that make full updates take an hour.
- Removing nautilus/tumbler/gvfs breaks file-manager thumbnails and trash in
  GUI apps; `niri` itself does not need them.
- `services.speechd = false` breaks screen readers only.
