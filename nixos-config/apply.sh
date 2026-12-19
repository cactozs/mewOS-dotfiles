#!/bin/sh
# Point /etc/nixos at this repo (once) and rebuild the system.
# Run as the repo's owner (not root):  ./apply.sh [nixos-rebuild args...]
#
# Two steps on purpose: `build` needs no root and touches nothing, so a broken
# eval or a failed compile leaves the running system alone. Only a successful
# build is followed by the actual switch.
set -eu

# Repo = the directory this script lives in, whatever the user name is.
# `cd -P` resolves symlinks too, so running it through /etc/nixos/apply.sh
# still yields the real directory (the `path:` fetcher needs a real one).
REPO=$(cd -P -- "$(dirname -- "$0")" && pwd)
# `path:` on purpose. The repo is a git repo; when doas runs nixos-rebuild as
# root, Nix detects the git repository and libgit2 refuses it ("repository
# path is not owned by current user"). The path fetcher skips git entirely,
# so root and the owning user evaluate exactly the same tree.
FLAKE="path:$REPO#nixos"

if [ ! -f "$REPO/flake.nix" ]; then
  echo "error: $REPO/flake.nix not found" >&2
  exit 1
fi

if [ ! -L /etc/nixos ]; then
  echo ">> moving the old /etc/nixos to /etc/nixos.old"
  doas mv /etc/nixos /etc/nixos.old
  echo ">> symlinking /etc/nixos -> $REPO"
  doas ln -s "$REPO" /etc/nixos
fi

echo ">> nixos-rebuild build --flake $FLAKE"
if command -v nom >/dev/null 2>&1; then
  # nix-output-monitor keeps a readable build tree (build failures included).
  nixos-rebuild build --flake "$FLAKE" "$@" --log-format internal-json -v 2>&1 | nom --json
else
  nixos-rebuild build --flake "$FLAKE" "$@"
fi

echo ">> nixos-rebuild switch --flake $FLAKE"
doas nixos-rebuild switch --flake "$FLAKE" "$@"
