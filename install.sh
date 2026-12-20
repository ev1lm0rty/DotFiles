#!/usr/bin/env bash
# One-command bootstrap for a fresh machine.
#
#   sh -c "$(curl -fsSL https://raw.githubusercontent.com/<you>/DotFiles/main/install.sh)"
#
# Installs chezmoi (if missing) and applies this repo. On first run chezmoi
# prompts for machine type (personal/work). For `work`, first copy your age
# key to ~/.config/chezmoi/key.txt so encrypted files can decrypt.
set -eu

REPO_URL="${DOTFILES_REPO:-https://github.com/ev1lm0rty/DotFiles.git}"
BIN="${HOME}/.local/bin"

if ! command -v chezmoi >/dev/null 2>&1; then
  echo ">> Installing chezmoi to $BIN"
  mkdir -p "$BIN"
  sh -c "$(curl -fsSL https://chezmoi.io/get)" -- -b "$BIN"
  export PATH="$BIN:$PATH"
fi

echo ">> chezmoi init + apply from $REPO_URL"
chezmoi init --apply "$REPO_URL"

echo ">> Done. Restart your shell (exec zsh)."
