#!/usr/bin/env bash
# Link (or copy) the repo's user configs into ~/.config.
#   ./install.sh          symlinks (default)
#   ./install.sh --copy   real copies
# Existing entries are moved aside to <name>.pre-mewos-backup, never deleted.
set -euo pipefail

REPO=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
MODE=symlink
[ "${1:-}" = "--copy" ] && MODE=copy

link() { # link <src> <dst> [backup]
  local src=$1 dst=$2 backup=${3:-1}
  if [ -e "$dst" ] || [ -L "$dst" ]; then
    if [ "$backup" = 1 ]; then
      mv -- "$dst" "$dst.pre-mewos-backup"
      echo "  backup: $dst.pre-mewos-backup"
    else
      rm -rf -- "$dst"
    fi
  fi
  mkdir -p "$(dirname -- "$dst")"
  if [ "$MODE" = copy ]; then cp -r -- "$src" "$dst"; else ln -s -- "$src" "$dst"; fi
  echo "$MODE: $dst -> $src"
}

mkdir -p "$HOME/.config"

for entry in "$REPO"/config/*; do
  name=$(basename -- "$entry")
  link "$entry" "$HOME/.config/$name"
done

# quickshell shell (keeps its own state/ dir, gitignored)
link "$REPO/quickshell" "$HOME/.config/quickshell"

echo
echo "done ($MODE). nix part: see nixos-config/README.md"
