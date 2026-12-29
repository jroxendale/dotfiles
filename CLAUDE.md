# dotfiles

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

This repository holds the configuration that lives in a user's home folder, managed with [chezmoi](https://www.chezmoi.io/). It sets up two machines the same way: a Mac on Apple Silicon, and a Linux PC running [jamie-os](https://github.com/jroxendale/jamie-os), a Fedora COSMIC Atomic image. Running `chezmoi init --apply` against this repository on either machine should give the same tools and the same terminal.

## What belongs here and what belongs in jamie-os

This repository covers everything in the home folder: shell configuration, the files that programs keep in `~/.config`, Homebrew command-line tools, fonts for the user's own terminal, and Claude Code's own settings. The jamie-os repository covers the Linux system as a whole: system packages, services, configuration under `/usr` and `/etc`, `ujust` recipes and Homebrew itself. When something could live in either place, it goes here, unless every user of the image needs it or it needs root access. On jamie-os, `/usr` is read-only and rebuilt with each image, so nothing in this repository may write outside the home folder.

## How chezmoi reads this repository

chezmoi treats this repository as its source directory and turns each file name into a path in the home folder, so names follow chezmoi's conventions rather than the final paths:

- `dot_` becomes a leading dot, so `dot_claude/CLAUDE.md` becomes `~/.claude/CLAUDE.md`.
- `executable_` marks a file that must be executable, and `.tmpl` marks a template that chezmoi fills in, for example to choose a path per operating system.
- `run_onchange_` scripts run on `chezmoi apply` the first time and again whenever their contents change. The number after it sets the order in which they run.
- `.chezmoiexternal.toml` lists files that chezmoi downloads itself, such as font archives.
- `.chezmoiignore` lists source files that chezmoi must not copy into the home folder. Any file at the root of this repository that is not meant for the home folder, such as this `CLAUDE.md` or a README, must be listed there, or chezmoi will install it as `~/CLAUDE.md`.

`dot_claude/CLAUDE.md` is not about this repository: it becomes `~/.claude/CLAUDE.md`, the working preferences that Claude Code reads in every project, so a change to it changes behaviour everywhere.

## The two machines

Everything here must work on both machines unless it is clearly specific to one, in which case a template or a check on `uname` chooses between them.

| | Mac | jamie-os |
|---|---|---|
| Shell | zsh | bash |
| Homebrew prefix | `/opt/homebrew` | `/home/linuxbrew/.linuxbrew` |
| Shell startup file | `~/.zshrc` | `~/.bashrc`, which loads every file in `~/.bashrc.d/` |
| User fonts | `~/Library/Fonts` | `~/.local/share/fonts` |
| Terminal | macOS terminal of choice | COSMIC Terminal, configured under `~/.config/cosmic` |

Homebrew on Linux supports only those casks that are published for Linux, and many casks are for macOS alone, so check a cask's supported platforms before installing it on both machines. Anything that has no Linux cask comes from a formula or from `.chezmoiexternal.toml` instead.

## Homebrew tools

`run_onchange_10_install-brew-tools.sh` installs Homebrew if it is missing and then installs the command-line tools, on both machines. On jamie-os the image provides Homebrew, so the script only installs the tools. Add a tool by adding it to the list in alphabetical order; because the script changes, chezmoi runs it again on the next `chezmoi apply`.

## Terminal

The terminal follows the setup that Bluefin calls "bling", from `system_files/shared/usr/share/ublue-os/bling/bling.sh` in [projectbluefin/common](https://github.com/projectbluefin/common), so that a new terminal looks and behaves like Bluefin's on both machines: starship draws the prompt, zoxide, direnv, mise and atuin are hooked into the shell, and `ls`, `cat` and `grep` are aliased to `eza`, `bat` and `ug`. Copy lines from Bluefin's script rather than sourcing it, because it exists only on Bluefin.

The setup lives in one POSIX shell file that works in both bash and zsh. On jamie-os it is installed into `~/.bashrc.d/`, so that Fedora's own `~/.bashrc` stays untouched, and on the Mac `~/.zshrc` loads it. Each line checks that its tool is installed with `command -v` before using it, so a machine that lacks a tool still gets a working shell. Starship and `eza --icons` need a Nerd Font, which `.chezmoiexternal.toml` downloads into each machine's user font folder, and each terminal's configuration sets it as the terminal font.

## Checking changes

There is no test suite. Run `bash -n` on every shell script you edit, and `shellcheck` too if it is installed. Check the syntax of TOML, YAML and JSON files before committing. If chezmoi is installed, `chezmoi diff` shows what an apply would change in the home folder without changing anything, and `chezmoi apply --dry-run --verbose` shows which scripts would run. Do not install chezmoi or run `chezmoi apply` unless asked, since it changes the real home folder.

Never commit secrets, tokens, private keys or personal details such as email addresses. Anything secret belongs in a password manager that chezmoi reads at apply time, never in a file in this repository.

## Commits and pushing

Commit little and often, one logical change per commit. Titles take the form `type(scope): summary`, with the scope only where the summary alone would leave it unclear, in the imperative, in lower case, without a full stop and at most 50 characters long. Most commits need only a title; when one needs a body, it is a single prose paragraph wrapped at 72 characters that explains why. Run `git pull` before committing, and ask before every push.
