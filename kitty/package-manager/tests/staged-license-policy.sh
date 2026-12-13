#!/usr/bin/env bash
set -euxo pipefail

scratch=$(mktemp -d /scratch/license-policy.XXXXXX)
repo="$scratch/repo"
policy=/etc/portage/kitty-policy.toml
repo_config=/etc/portage/repos.conf/kitty-license-fixture.conf
manual=/etc/portage/package.license/99-kitty-license-fixture-manual
test ! -e "$policy" && test ! -e "$repo_config" && test ! -e "$manual"
trap 'rm -f -- "$policy" "$repo_config" "$manual"' EXIT
mkdir -p "$repo"/{profiles,metadata,app-test/kitty-license}
mkdir -p /etc/portage/{repos.conf,package.license,package.accept_keywords}
printf '%s\n' kitty-license-fixture > "$repo/profiles/repo_name"
printf '%s\n' app-test > "$repo/profiles/categories"
printf '%s\n' 'masters = gentoo' 'thin-manifests = true' > "$repo/metadata/layout.conf"
printf '[kitty-license-fixture]\nlocation = %s\nauto-sync = no\n' "$repo" > "$repo_config"
cat > "$repo/app-test/kitty-license/kitty-license-1.ebuild" <<'EBUILD'
EAPI=8
DESCRIPTION="KAT staged licence and testing keyword fixture"
SLOT="0"
KEYWORDS="~amd64"
LICENSE="MIT"
S="$WORKDIR"
EBUILD
cat > "$policy" <<'POLICY'
[licenses]
"app-test/kitty-license" = ["MIT"]

[testing_keywords]
"app-test/kitty-license" = ["~amd64"]
POLICY
export ACCEPT_LICENSE="-* GPL-2"
export FEATURES="-sandbox -usersandbox -userpriv -userfetch -pid-sandbox -network-sandbox -ipc-sandbox -mount-sandbox -news -parallel-install -preserve-libs"
export FETCHCOMMAND=/bin/false RESUMECOMMAND=/bin/false CLEAN_DELAY=0
opts=(--ignore-default-opts --package-moves=n --color=n)
atom=app-test/kitty-license
if portageq has_version / "$atom"; then kat "${opts[@]}" --unmerge "$atom"; fi
printf '%s\n' 'app-test/kitty-license -MIT' > "$manual"
if kat "${opts[@]}" --oneshot "$atom"; then
    echo 'KAT unexpectedly overrode an explicitly denied licence' >&2
    exit 1
fi
mv "$manual" "$scratch/manual"
exec 3>"$scratch/events.jsonl"
KITTY_EVENT_FD=3 kat "${opts[@]}" --oneshot "$atom"
portageq has_version / "$atom"
for category in package.license package.accept_keywords; do
    mapfile -t generated < <(grep -l '^=app-test/kitty-license-1::kitty-license-fixture ' "/etc/portage/$category"/00-kitty-* || true)
    test "${#generated[@]}" -eq 1
    cat "${generated[0]}"
    mv "${generated[0]}" "$scratch/$category"
done
grep -F '"event":"configuration_repair_staged"' "$scratch/events.jsonl"
kat "${opts[@]}" --unmerge "$atom"
