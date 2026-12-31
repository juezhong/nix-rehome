#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-or-later
set -euo pipefail
cd "$(dirname "$0")/.."
pacman() { [[ $* == -Qq ]] && echo git; }
nix() { return 99; }
command() {
  if [[ $* == '-v nix-instantiate' ]]; then return 1; fi
  builtin command "$@"
}
export -f pacman nix command
expected=$(printf 'present git\nmissing neovim')
[[ $(printf 'neovim\ngit\ngit\n' | ./nix-rehome plan -) == "$expected" ]]
[[ $(printf 'zsh\ngit\nemacs\n' | ./nix-rehome plan -) == $'present git\nmissing emacs\nmissing zsh' ]]
[[ -z $(./nix-rehome plan - </dev/null) ]]
if echo 'two words' | ./nix-rehome plan -; then exit 1; fi
if ./nix-rehome plan examples/arch.nix; then exit 1; fi
nix() { printf 'neovim\ngit\n'; }
[[ $(./nix-rehome plan examples/arch.nix) == "$expected" ]]
pacman() { return 1; }
if echo git | ./nix-rehome plan -; then exit 1; fi
echo PASS
