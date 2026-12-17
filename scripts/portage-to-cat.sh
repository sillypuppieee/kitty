#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-only
set -euo pipefail
export PATH=/usr/sbin:/usr/bin:/sbin:/bin

usage() {
    cat <<'HELP'
Usage: portage-to-cat.sh --check|--plan|--apply|--verify|--rollback [options]
  --state-dir DIR      Recovery state (default /var/lib/kitty/migration)
  --engine PATH        Independent emerge executable for rollback
  --snapshot-tool PATH Independent quickpkg executable for rollback
  --system             Include native Kitty identity and utilities
  --yes                Authorise noninteractive apply or rollback

A trusted Kitty repository must offer sys-apps/portage::kitty.
The migration retains the Portage package database and configuration.
System migration preserves the existing kernel and boot entries.
HELP
}

fail() { printf 'Kitty migration: %s\n' "$*" >&2; exit 1; }
action=${1:---plan}
if [[ $# -gt 0 ]]; then shift; fi
state=/var/lib/kitty/migration
engine=
snapshot=
yes=no
system=no
while [[ $# -gt 0 ]]; do
    case $1 in
        --state-dir|--engine|--snapshot-tool)
            [[ $# -ge 2 && $2 == /* ]] || fail "$1 needs an absolute path"
            case $1 in
                --state-dir) state=$2 ;;
                --engine) engine=$2 ;;
                --snapshot-tool) snapshot=$2 ;;
            esac
            shift 2
            ;;
        --yes) yes=yes; shift ;;
        --system) system=yes; shift ;;
        *) fail "Unknown option $1" ;;
    esac
done

replacement=sys-apps/portage::kitty
base=sys-apps/baselayout::kitty
tools=sys-apps/kitty-tools::kitty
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
    kat --version | grep -Fx 'KAT — Kitty Package Manager'
    emerge --version
    if [[ $system == yes || -f $state/baselayout ]]; then
        portageq has_version / "$base"
        portageq has_version / "$tools"
        grep -Fx "ID='kitty'" /usr/lib/os-release
        grep -Fx "NAME='Kitty'" /usr/lib/os-release
        kitty-source --help >/dev/null
    fi
}

write_checksums() {
    local directory=$1 expected=$2
    local archive
    local -a packages
    mapfile -t packages < <(find "$directory" -type f -name '*.gpkg.tar' | sort)
    [[ ${#packages[@]} -eq $expected ]] || fail "Expected $expected recovery GPKG files in $directory"
    (
        cd "$directory"
        for archive in "${packages[@]}"; do
            sha256sum -- "${archive#"$directory/"}"
        done > SHA256SUMS
        sha256sum --strict -c SHA256SUMS
    )
}

has_kitty_package() {
    local package=$1 repository
    for repository in /var/db/pkg/sys-apps/"$package"-*/repository; do
        if [[ -f $repository && $(cat "$repository") == kitty ]]; then
            return 0
        fi
    done
    return 1
}

case "$action" in
    --help|-h) usage ;;
    --check|--plan|--apply)
        command -v emerge >/dev/null && command -v portageq >/dev/null || fail 'Working Portage is required'
        installed=$(portageq best_version / sys-apps/portage)
        [[ $installed == sys-apps/portage-* ]] || fail 'No installed Portage package'
        targets=()
        portageq has_version / "$replacement" || targets+=("$replacement")
        if [[ $system == yes ]]; then
            portageq has_version / "$base" || targets+=("$base")
            portageq has_version / "$tools" || targets+=("$tools")
        fi
        if [[ ${#targets[@]} -eq 0 ]]; then
            verify
            exit
        fi
        emerge "${options[@]}" --pretend --verbose "${targets[@]}"
        [[ $action == --apply ]] || exit 0
        [[ $EUID -eq 0 ]] || fail 'Apply requires package-management privileges'
        confirm "Archive the installed packages and install ${targets[*]}." MIGRATE
        umask 077
        mkdir -p -- "$(dirname -- "$state")"
        mkdir -m 0700 -- "$state" || fail 'Recovery state already exists or its parent is missing'
        exec 9>"$state/lock"
        flock -n 9
        printf 'archiving\n' > "$state/status"
        mkdir "$state/packages"
        PKGDIR="$state/packages" BINPKG_FORMAT=gpkg quickpkg --include-config=n "=$installed"
        printf '%s\n' "$installed" > "$state/installed"
        expected=1
        if [[ $system == yes ]]; then
            old_base=$(portageq best_version / sys-apps/baselayout)
            [[ $old_base == sys-apps/baselayout-* ]] || fail 'No installed baselayout package'
            printf '%s\n' "$old_base" > "$state/baselayout"
            PKGDIR="$state/packages" BINPKG_FORMAT=gpkg quickpkg --include-config=y "=$old_base"
            expected=$((expected + 1))
            old_tools=$(portageq best_version / sys-apps/kitty-tools || true)
            if portageq has_version / "$tools"; then
                printf 'retained\n' > "$state/tools"
            elif [[ -n $old_tools ]]; then
                printf '%s\n' "$old_tools" > "$state/tools"
                PKGDIR="$state/packages" BINPKG_FORMAT=gpkg quickpkg --include-config=y "=$old_tools"
                expected=$((expected + 1))
            else
                printf 'absent\n' > "$state/tools"
            fi
        fi
        write_checksums "$state/packages" "$expected"
        sed 's|  |  packages/|' "$state/packages/SHA256SUMS" > "$state/SHA256SUMS"
        (cd "$state" && sha256sum --strict -c SHA256SUMS)
        printf 'replacement pending\n' > "$state/status"
        emerge "${options[@]}" "${targets[@]}"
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
        if has_kitty_package portage; then
            snapshot=${snapshot:-"$(dirname -- "$engine")/quickpkg"}
            [[ -x $snapshot ]] || fail 'Provide independent quickpkg with --snapshot-tool to archive KAT'
            umask 077
            archived=$(mktemp -d "$state/kat-before-rollback.XXXXXX")
            PKGDIR="$archived" BINPKG_FORMAT=gpkg KITTY_STANDARD=1 "$snapshot" --include-config=n "$replacement"
            write_checksums "$archived" 1
            printf 'Archived installed KAT in %s\n' "$archived"
        fi
        PKGDIR="$state/packages" KITTY_STANDARD=1 "$engine" "${options[@]}" --getbinpkg=n --usepkgonly "=$installed"
        portageq has_version / "=$installed"
        emerge --version
        if [[ -f $state/baselayout ]]; then
            read -r old_base < "$state/baselayout"
            read -r old_tools < "$state/tools"
            [[ $old_base =~ ^sys-apps/baselayout-[0-9][a-zA-Z0-9_.-]*$ ]] || fail 'Invalid saved baselayout selector'
            [[ $old_tools == absent || $old_tools == retained || $old_tools =~ ^sys-apps/kitty-tools-[0-9][a-zA-Z0-9_.-]*$ ]] || fail 'Invalid saved tools selector'
            if has_kitty_package baselayout; then
                umask 077
                archived=$(mktemp -d "$state/baselayout-before-rollback.XXXXXX")
                PKGDIR="$archived" BINPKG_FORMAT=gpkg quickpkg --include-config=y "$base"
                write_checksums "$archived" 1
            fi
            PKGDIR="$state/packages" KITTY_STANDARD=1 "$engine" "${options[@]}" --getbinpkg=n --usepkgonly "=$old_base"
            portageq has_version / "=$old_base"
            if [[ $old_tools != retained ]] && has_kitty_package kitty-tools; then
                umask 077
                archived=$(mktemp -d "$state/tools-before-rollback.XXXXXX")
                PKGDIR="$archived" BINPKG_FORMAT=gpkg quickpkg --include-config=y "$tools"
                write_checksums "$archived" 1
                if [[ $old_tools == absent ]]; then
                    KITTY_STANDARD=1 "$engine" --ignore-default-opts --depclean "$tools"
                    if has_kitty_package kitty-tools; then
                        fail 'Kitty tools remain installed; inspect their reverse dependencies'
                    fi
                else
                    PKGDIR="$state/packages" KITTY_STANDARD=1 "$engine" "${options[@]}" --getbinpkg=n --usepkgonly "=$old_tools"
                    portageq has_version / "=$old_tools"
                fi
            fi
        fi
        printf 'rolled back\n' > "$state/status"
        ;;
    *) usage >&2; exit 2 ;;
esac
