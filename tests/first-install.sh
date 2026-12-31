#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-or-later
# Model the previously untested path from no package through first daemon use.
set -euo pipefail
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -f "$tmp/init" "$tmp/log"; rmdir "$tmp"' EXIT
sed -e 's/\[\[ $EUID != 0 .*arch-release \]\]/true/' \
    -e 's@\[\[ -e /nix .* \]\]@false@' \
    -e 's/command -v nix/locate_nix/g' nix-rehome > "$tmp/init"
locate_nix() { [[ ${installed:-0} == 1 ]] && echo /usr/bin/nix; }
pacman() { [[ ${installed:-0} == 1 ]]; }
systemctl() { [[ ${listening:-0} == 1 ]]; }
sudo() {
  case "$*" in
    '/usr/bin/pacman -S --needed nix') installed=1 ;;
    '/usr/bin/systemctl enable --now nix-daemon.socket') listening=1 ;;
    *) exit 94 ;;
  esac
}
nix() {
  case "$*" in
    --version) echo '2.36.1' ;;
    *'store info --store daemon') [[ $listening == 1 ]]; ready=1 ;;
    *'eval --raw'*) [[ ${ready:-0} == 1 ]] || exit 95; echo OK ;;
    *) exit 96 ;;
  esac
}
export -f locate_nix pacman systemctl sudo nix
run() { bash "$tmp/init" init >"$tmp/log" 2>&1; }
if run <<< n; then exit 1; fi
grep -q '安装 Nix' "$tmp/log"
grep -Fq 'sudo /usr/bin/pacman -S --needed nix' "$tmp/log"
if run <<< $'y\nn'; then exit 1; fi
grep -q '开机' "$tmp/log"
grep -Fq 'sudo /usr/bin/systemctl enable --now nix-daemon.socket' "$tmp/log"
run <<< $'y\ny'
grep -q OK "$tmp/log"
echo PASS
