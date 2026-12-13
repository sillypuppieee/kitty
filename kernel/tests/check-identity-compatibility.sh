#!/usr/bin/env bash
set -euo pipefail

root=$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)
mkdir -p -- "$root/build/kernel"
scratch=$(mktemp -d -- "$root/build/kernel/uts-compat.XXXXXXXX")
trap 'rm -f -- "$scratch/uname"; rmdir -- "$scratch"' EXIT
test -x /usr/share/gnuconfig/config.guess

cat > "$scratch/uname" <<'SH'
#!/bin/sh
case "${1:--s}" in
    -s) printf '%s\n' "${KITTY_TEST_SYSNAME:-Linux}" ;;
    -r) printf '%s\n' 7.3.8 ;;
    *) exec /usr/bin/uname "$@" ;;
esac
SH
chmod +x -- "$scratch/uname"

printf 'Normal GNU config.guess\n'
/usr/share/gnuconfig/config.guess

printf '\nSimulated Linux sysname, numerical release 7.3.8\n'
PATH="$scratch:$PATH" KITTY_TEST_SYSNAME=Linux /usr/share/gnuconfig/config.guess

printf '\nSimulated Kitty sysname, same numerical release 7.3.8\n'
if PATH="$scratch:$PATH" KITTY_TEST_SYSNAME=Kitty /usr/share/gnuconfig/config.guess; then
    printf 'Unexpected acceptance of the Kitty UTS name\n' >&2
    exit 1
fi
printf 'PASS: changing the UTS name breaks this GNU host-detection path\n'

printf '\nInstalled toolchain and runtime probes\n'
python3 -c 'import platform,sys; print(platform.system(), sys.platform)'
gcc -dumpmachine
clang -print-target-triple
rustc --print cfg | grep '^target_os'
flatpak --version
