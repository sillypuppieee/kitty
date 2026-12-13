#!/usr/bin/env bash

set -Eeuo pipefail

# Kitty OS 1.1
# Gentoo-to-KAT migration bootstrap

REPO="kitty"
MIGRATION_PACKAGE="sys-apps/kitty-migrate::${REPO}"
MIGRATOR="/usr/sbin/kitty-migrate"

ACTION="${1:---plan}"

fail() {
    printf '\n[ERROR] %s\n' "$*" >&2
    exit 1
}

info() {
    printf '\n[KITTY] %s\n' "$*"
}

usage() {
    cat <<'EOF'
Kitty OS Migration Utility

Usage:
  kitty-upgrade.sh --check
  kitty-upgrade.sh --plan
  kitty-upgrade.sh --apply
  kitty-upgrade.sh --verify
  kitty-upgrade.sh --rollback

Default action: --plan

Requires a trusted, configured Kitty repository.
EOF
}

case "$ACTION" in
    --help|-h)
        usage
        exit 0
        ;;
    --check|--plan|--apply|--verify|--rollback)
        ;;
    *)
        usage
        exit 1
        ;;
esac

[[ $# -le 1 ]] || fail "Unexpected arguments."

[[ $EUID -eq 0 ]] || fail \
    "Run this script using sudo."

export PATH="/usr/sbin:/usr/bin:/sbin:/bin"

info "Kitty OS 1.1 migration bootstrap"

# Verification and rollback must not require a working emerge.
case "$ACTION" in
    --verify|--rollback)
        [[ -x "$MIGRATOR" ]] || fail \
            "Migration utility unavailable. Use the recovery environment."

        exec "$MIGRATOR" "$ACTION"
        ;;
esac

# If already installed, delegate directly.
if [[ -x "$MIGRATOR" ]]; then
    exec "$MIGRATOR" "$ACTION"
fi

# Check the original Gentoo environment.
[[ -d /var/db/pkg ]] || fail \
    "Standard Gentoo package database not found."

[[ -d /etc/portage ]] || fail \
    "Standard Portage configuration not found."

command -v emerge >/dev/null 2>&1 || fail \
    "Portage is unavailable."

command -v portageq >/dev/null 2>&1 || fail \
    "portageq is unavailable."

info "Checking Kitty repository"

REPO_PATH="$(portageq get_repo_path / "$REPO")" || fail \
    "Kitty repository is not configured."

[[ -d "$REPO_PATH" ]] || fail \
    "Kitty repository directory does not exist."

info "Repository: $REPO_PATH"

info "Checking installed package manager"

portageq has_version / sys-apps/portage || fail \
    "An installed Portage package was not detected."

info "Checking migration package availability"

emerge --pretend --verbose "$MIGRATION_PACKAGE" || fail \
    "Migration package cannot be resolved."

case "$ACTION" in
    --check)
        info "Bootstrap prerequisites passed."
        info "Full checks require kitty-migrate."
        exit 0
        ;;

    --plan)
        info "Bootstrap plan completed."
        info "No packages have been installed."
        info "Full migration planning requires kitty-migrate."
        exit 0
        ;;

    --apply)
        info "Installing the Kitty migration utility."
        info "Only use a verified Kitty repository."

        printf '\nHave you verified the repository and system backup?\n'
        printf 'Type MIGRATE to continue: '

        read -r CONFIRM

        [[ "$CONFIRM" == "MIGRATE" ]] || fail \
            "Migration cancelled."

        emerge --ask --verbose "$MIGRATION_PACKAGE" || fail \
            "Migration utility installation failed."

        [[ -x "$MIGRATOR" ]] || fail \
            "Migration utility executable was not installed."

        info "Performing full migration checks"
        "$MIGRATOR" --check

        info "Generating migration plan"
        "$MIGRATOR" --plan

        info "Starting controlled migration"
        "$MIGRATOR" --apply

        info "Verifying migrated system"
        "$MIGRATOR" --verify

        info "Migration completed and verification passed."
        ;;
esac
