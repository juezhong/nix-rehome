#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-or-later
set -euo pipefail
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
export XDG_STATE_HOME=$tmp
trap 'rm -f "$tmp/tool" "$tmp/log" "$tmp"/nix-rehome/*/install/*.log; rmdir "$tmp"/nix-rehome/*/install "$tmp"/nix-rehome/* "$tmp/nix-rehome" "$tmp"' EXIT
export tmp
sed 's/\[\[ $EUID != 0 .*arch-release \]\]/true/' nix-rehome > "$tmp/tool"
nix-instantiate() {
  if [[ $* == '--eval --strict --raw --expr ""' ]]; then return 0; fi
  [[ $REHOME_FILE == "$PWD/file with spaces.nix" ]] || return 45
  [[ $mode != invalid ]] || return 46
  printf 'git\nemacs\nemacs\n'
}
nix() { echo fallback >> "$tmp/log"; return 1; }
pacman() {
  case "$*" in
    -Qq) echo unrelated; echo git; if [[ -s $tmp/log ]]; then echo emacs; fi ;;
    '-Spdd --print-format %n -- emacs')
      [[ $mode != unknown ]] || return 47
      if [[ $mode == group ]]; then echo other; else echo emacs; fi ;;
    '-Q -- emacs') echo 'emacs 31.1'; [[ $mode != unverified && -s $tmp/log ]] ;;
    *) return 48 ;;
  esac
}
sudo() {
  echo "$*" >> "$tmp/log"
  echo 'Packages (2) dependency emacs'
  [[ $mode != failed ]] || { echo 'transaction failed' >&2; return 49; }
}
export -f nix-instantiate nix pacman sudo
export mode
run_install() { bash "$tmp/tool" install 'file with spaces.nix'; }
for mode in invalid group unknown; do
  if run_install <<< y; then exit 1; fi
done
mode=ok
if preview=$(run_install <<< '' 2>&1); then exit 1; fi
[[ $preview == *'sudo /usr/bin/pacman -S --needed -- emacs'*'[y/N]'* ]]
if run_install </dev/null; then exit 1; fi
[[ ! -e $tmp/log ]]
for mode in failed unverified; do
  if output=$(run_install <<< y 2>&1); then exit 1; fi
  [[ $output != *'已安装'* && $output == *dependency* ]]
  if [[ $mode == failed ]]; then [[ $output == *'transaction failed'* ]]; fi
  [[ -s $tmp/log ]]
  : > "$tmp/log"
done
mode=ok
output=$(run_install <<< y 2>&1)
[[ $output == *"sudo $(cat "$tmp/log")"*'[y/N]'*'Packages (2)'* ]]
[[ $output == *'Packages (2) dependency emacs'*'已安装 emacs' ]]
[[ $(run_install </dev/null 2>&1) == '没有需要安装的软件。' ]]
[[ $(cat "$tmp/log") == '/usr/bin/pacman -S --needed -- emacs' ]]
logs=("$tmp"/nix-rehome/????-??-??/install/*.log)
[[ ${#logs[@]} == 9 ]]
for log in "${logs[@]}"; do
  grep -q 'op=install stage=start begin' "$log"
  grep -q 'result=' "$log"
  if grep -q unrelated "$log"; then exit 1; fi
  tail -1 "$log" | grep -q 'stage=end exit='
done
success=$(grep -l 'result=success' "${logs[@]}")
grep -q 'Packages (2) dependency emacs' "$success"
grep -q 'emacs 31.1' "$success"
grep -q 'present=git' "$success"
grep -q '已安装 emacs' "$success"
grep -q 'transaction failed' "$(grep -l 'stage=pacman result=failed code=49' "${logs[@]}")"
grep -q 'result=cancelled' "${logs[@]}"
grep -q 'result=unchanged' "${logs[@]}"
echo PASS
