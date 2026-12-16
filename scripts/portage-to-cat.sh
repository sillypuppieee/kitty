#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-only
set -euo pipefail
export PATH=/usr/sbin:/usr/bin:/sbin:/bin

usage() {
    cat <<'HELP'
Usage: portage-to-cat.sh --check|--plan|--apply|--verify|--rollback [options]
  --state-dir DIR      Recovery state (default /var/lib/kitty/migration)
  --engine PATH        Independent emerge executable for rollback
  --yes                Authorise noninteractive apply or rollback

A trusted Kitty repository must offer sys-apps/portage::kitty.
The migration retains the Portage package database and configuration.
HELP
}

fail() { printf 'Kitty migration: %s\n' "$*" >&2; exit 1; }
action=${1:---plan}
if [[ $# -gt 0 ]]; then shift; fi
state=/var/lib/kitty/migration
engine=
yes=no
while [[ $# -gt 0 ]]; do
    case $1 in
        --state-dir|--engine)
            [[ $# -ge 2 && $2 == /* ]] || fail "$1 needs an absolute path"
            if [[ $1 == --state-dir ]]; then state=$2; else engine=$2; fi
            shift 2
            ;;
        --yes) yes=yes; shift ;;
        *) fail "Unknown option $1" ;;
    esac
done

replacement=sys-apps/portage::kitty
options=(--ignore-default-opts --package-moves=n --oneshot)
confirm() {
    if [[ $yes == yes ]]; then return; fi
    [[ -t 0 ]] || fail "Use --yes to authorise this operation without a terminal"
    printf '%s Type %s to continue: ' "$1" "$2"
    read -r answer
    [[ $answer == "$2" ]] || fail 'Cancelled'
}
verify() {
    portageq has_version / "$replacement"
    kat --version | head -n 1 | grep -Fx 'KAT — Kitty Package Manager'
    emerge --version
}

case "$action" in
    --help|-h) usage ;;
    --check|--plan|--apply)
        command -v emerge >/dev/null && command -v portageq >/dev/null || fail 'Working Portage is required'
        installed=$(portageq best_version / sys-apps/portage)
        [[ $installed == sys-apps/portage-* ]] || fail 'No installed Portage package'
        if portageq has_version / "$replacement"; then
            verify
            exit
        fi
        emerge "${options[@]}" --pretend --verbose "$replacement"
        [[ $action == --apply ]] || exit 0
        [[ $EUID -eq 0 ]] || fail 'Apply requires package-management privileges'
        confirm "Archive $installed and install KAT." MIGRATE
        umask 077
        mkdir -p -- "$(dirname -- "$state")"
        mkdir -m 0700 -- "$state" || fail 'Recovery state already exists or its parent is missing'
        exec 9>"$state/lock"
        flock -n 9
        printf 'archiving\n' > "$state/status"
        mkdir "$state/packages"
        PKGDIR="$state/packages" BINPKG_FORMAT=gpkg quickpkg --include-config=n "=$installed"
        mapfile -t packages < <(find "$state/packages" -type f -name '*.gpkg.tar')
        [[ ${#packages[@]} -eq 1 ]] || fail 'Expected one recovery GPKG'
        (cd "$state" && sha256sum -- "${packages[0]#"$state/"}" > SHA256SUMS)
        printf '%s\n' "$installed" > "$state/installed"
        printf 'replacement pending\n' > "$state/status"
        emerge "${options[@]}" "$replacement"
        verify
        printf 'migrated\n' > "$state/status"
        ;;
    --verify) verify ;;
    --rollback)
        [[ $EUID -eq 0 ]] || fail 'Rollback requires package-management privileges'
        [[ -n $engine && -x $engine ]] || fail 'Rollback requires --engine pointing to an independent emerge'
        [[ -f $state/lock && -f $state/installed && -f $state/SHA256SUMS ]] || fail 'Recovery state is incomplete'
        exec 9<>"$state/lock"
        flock -n 9
        read -r installed < "$state/installed"
        [[ $installed =~ ^sys-apps/portage-[0-9][a-zA-Z0-9_.-]*$ ]] || fail 'Invalid saved package selector'
        (cd "$state" && sha256sum --strict -c SHA256SUMS)
        confirm "Restore $installed from the migration backup." ROLLBACK
        PKGDIR="$state/packages" KITTY_STANDARD=1 "$engine" "${options[@]}" --getbinpkg=n --usepkgonly "=$installed"
        portageq has_version / "=$installed"
        emerge --version
        printf 'rolled back\n' > "$state/status"
        ;;
    *) usage >&2; exit 2 ;;
esac
