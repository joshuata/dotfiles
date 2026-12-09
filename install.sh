#!/usr/bin/env bash
# Dev container bootstrap. VS Code clones this repo (dotfiles.repository) and runs
# this script (dotfiles.installCommand). It needs Nix, from the dev container nix
# feature (dev.containers.defaultFeatures), and applies the home-manager config for
# the container user (homeConfigurations.<user>, e.g. "vscode").
set -euo pipefail
cd "$(dirname "$0")"

# The nix feature's profile script isn't sourced in this non-login shell.
if ! command -v nix >/dev/null 2>&1; then
  set +u
  for f in /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh \
    "$HOME/.nix-profile/etc/profile.d/nix.sh"; do
    if [ -r "$f" ]; then
      # shellcheck disable=SC1090
      . "$f"
      break
    fi
  done
  set -u
fi
if ! command -v nix >/dev/null 2>&1; then
  echo "install.sh: nix not found; enable the ghcr.io/devcontainers/features/nix feature" >&2
  exit 1
fi

config="${DOTFILES_HOME_CONFIG:-$(id -un)}"

# Build with the home-manager pinned in flake.lock, then activate. Files that
# home-manager would replace (e.g. the base image's ~/.zshrc) are kept as *.hm-backup.
out="$(nix --extra-experimental-features 'nix-command flakes' build --no-link --print-out-paths \
  ".#homeConfigurations.${config}.activationPackage")"
HOME_MANAGER_BACKUP_EXT=hm-backup "${out}/activate"
