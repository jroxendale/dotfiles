#!/bin/bash

set -euo pipefail

if [ "$(uname)" = "Linux" ]; then
  brew_bin=/home/linuxbrew/.linuxbrew/bin/brew
elif [ "$(uname)" = "Darwin" ]; then
  brew_bin=/opt/homebrew/bin/brew
else
  echo "Unsupported OS: $(uname), quitting..."
  exit 1
fi

if [ ! -x "$brew_bin" ]; then
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi

eval "$("$brew_bin" shellenv)"

brew install \
atuin \
bat \
direnv \
eza \
fd \
gh \
mise \
ripgrep \
starship \
ugrep \
zoxide

brew install --cask claude-code
