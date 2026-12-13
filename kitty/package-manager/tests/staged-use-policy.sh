#!/usr/bin/env bash
set -euxo pipefail

scratch=$(mktemp -d /scratch/use-policy.XXXXXX)
repo="$scratch/repo"
policy=/etc/portage/kitty-use.toml
repo_config=/etc/portage/repos.conf/kitty-use-fixture.conf
manual=/etc/portage/package.use/99-kitty-use-fixture-manual
test ! -e "$policy" && test ! -e "$repo_config" && test ! -e "$manual"
trap 'rm -f -- "$policy" "$repo_config" "$manual"' EXIT
mkdir -p "$repo"/{profiles,metadata,app-test/kitty-flag,app-test/kitty-flag-consumer}
mkdir -p /etc/portage/{repos.conf,package.use}
printf '%s\n' kitty-use-fixture > "$repo/profiles/repo_name"
printf '%s\n' app-test > "$repo/profiles/categories"
printf '%s\n' 'masters = gentoo' 'thin-manifests = true' > "$repo/metadata/layout.conf"
printf '[kitty-use-fixture]\nlocation = %s\nauto-sync = no\n' "$repo" > "$repo_config"
cat > "$repo/app-test/kitty-flag/kitty-flag-1.ebuild" <<'EBUILD'
EAPI=8
DESCRIPTION="KAT automatic USE fixture"
SLOT="0"
KEYWORDS="amd64"
IUSE="kitty-required"
S="$WORKDIR"
EBUILD
cat > "$repo/app-test/kitty-flag-consumer/kitty-flag-consumer-1.ebuild" <<'EBUILD'
EAPI=8
DESCRIPTION="KAT automatic USE dependency"
SLOT="0"
KEYWORDS="amd64"
RDEPEND="app-test/kitty-flag[kitty-required]"
S="$WORKDIR"
EBUILD
cat > "$policy" <<'POLICY'
[allow]
"app-test/kitty-flag" = ["kitty-required"]
POLICY
export FEATURES="-sandbox -usersandbox -userpriv -userfetch -pid-sandbox -network-sandbox -ipc-sandbox -mount-sandbox -news -parallel-install -preserve-libs"
export FETCHCOMMAND=/bin/false RESUMECOMMAND=/bin/false CLEAN_DELAY=0
opts=(--ignore-default-opts --package-moves=n --color=n)
atom=app-test/kitty-flag-consumer
sha256sum /etc/portage/make.conf > "$scratch/make-conf.sha256"
printf '%s\n' 'app-test/kitty-flag -kitty-required' > "$manual"
if kat "${opts[@]}" --oneshot "$atom"; then
    echo 'KAT unexpectedly overrode an explicit package.use restriction' >&2
    exit 1
fi
mv "$manual" "$scratch/manual"
exec 3>"$scratch/events.jsonl"
KITTY_EVENT_FD=3 kat "${opts[@]}" --oneshot "$atom"
portageq has_version / "$atom"
grep -w kitty-required /var/db/pkg/app-test/kitty-flag-1/USE
mapfile -t generated < <(grep -l '^=app-test/kitty-flag-1::kitty-use-fixture kitty-required$' /etc/portage/package.use/00-kitty-* || true)
test "${#generated[@]}" -eq 1
mv "${generated[0]}" "$scratch/approved-dropin"
grep -F '"event":"use_repair_staged"' "$scratch/events.jsonl"
sha256sum -c "$scratch/make-conf.sha256"
kat "${opts[@]}" --unmerge "$atom" app-test/kitty-flag
