#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-or-later
set -euo pipefail
cd "$(dirname "$0")/.."
# Simulate an installed Arch package with a listening socket and a cold store.
systemctl() { [[ $* == 'is-active --quiet nix-daemon.socket' ]]; }
pacman() { [[ $* == '-Q nix' ]]; }
sudo() { echo 'unexpected sudo' >&2; exit 95; }
nix() {
  case "$*" in
    --version) echo 'nix (Nix) 2.36.1' ;;
    *'store info'*) [[ ${unavailable:-0} == 0 ]] || return 47; ready=yes ;;
    *'eval --raw'*) [[ ${ready:-no} == yes ]] || {
      echo 'error: opening file "/nix/store": No such file or directory' >&2
      return 1
    }
    echo OK ;;
    *) return 90 ;;
  esac
}
export -f nix pacman sudo systemctl
run_init() {
  sed -e 's/\[\[ $EUID != 0 .*arch-release \]\]/true/' -e 's/$(command -v nix)/\/usr\/bin\/nix/g' nix-rehome | bash -s -- init
}
run_init
export unavailable=1
if run_init; then exit 1; else [[ $? == 47 ]]; fi
echo PASS
