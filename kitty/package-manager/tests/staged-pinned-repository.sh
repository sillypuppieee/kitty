#!/usr/bin/env bash
set -euxo pipefail
export PATH="/scratch:$PATH"
export FEATURES="-sandbox -usersandbox -userpriv -userfetch -pid-sandbox -network-sandbox -ipc-sandbox -mount-sandbox -news -parallel-install -preserve-libs"
export FETCHCOMMAND=/bin/false RESUMECOMMAND=/bin/false CLEAN_DELAY=0
opts=(--ignore-default-opts --package-moves=n --color=n)
if portageq has_version / app-test/kitty-pinned-resume; then
    kat "${opts[@]}" --unmerge app-test/kitty-pinned-resume
fi
scratch=$(mktemp -d /scratch/kitty-pinned-repo.XXXXXX)
source="$scratch/repo"
catalog=/etc/portage/kitty-repositories.toml
active_config=/etc/portage/repos.conf/kitty-pinned-fallback.conf
test ! -e "$catalog"
test ! -e "$active_config"
trap 'rm -f -- "$catalog" "$active_config"' EXIT
mkdir -p "$source"/{profiles,metadata,app-test/kitty-pinned-fixture,app-test/kitty-pinned-resume}
printf '%s\n' kitty-pinned-fixture > "$source/profiles/repo_name"
printf '%s\n' app-test > "$source/profiles/categories"
printf '%s\n' 'masters = gentoo' 'thin-manifests = true' > "$source/metadata/layout.conf"
cat > "$source/app-test/kitty-pinned-fixture/kitty-pinned-fixture-1.ebuild" <<'EBUILD'
EAPI=8
DESCRIPTION="Pinned optional repository fixture"
KEYWORDS="amd64"
SLOT="0"
S="$WORKDIR"
EBUILD
cat > "$source/app-test/kitty-pinned-resume/kitty-pinned-resume-1.ebuild" <<EBUILD
EAPI=8
DESCRIPTION="Optional repository resume fixture"
KEYWORDS="amd64"
SLOT="0"
S="\${WORKDIR}"
src_compile() {
    [[ -f "$scratch/resume-ready" ]] || die "Controlled interruption"
}
src_install() {
    printf '#!/bin/sh\\nprintf "resumed\\\\n"\\n' > kitty-pinned-resume
    dobin kitty-pinned-resume
}
EBUILD
git init --template= "$source"
git -C "$source" add .
git -C "$source" -c user.name=Fixture -c user.email=fixture@kitty.invalid commit -m Fixture
revision=$(git -C "$source" rev-parse HEAD)
# Make local transport use the same file paths and objects through the fixture's Git.
# Git invokes git-upload-pack by name. Its local helper comes from the test host.
cat > "$catalog" <<TOML
[repositories.kitty-pinned-fixture]
git_url = "$source"
revision = "$revision"
packages = ["app-test/kitty-pinned-fixture", "app-test/kitty-pinned-resume"]
masters = ["gentoo"]
TOML
exec 3>"$scratch/install.jsonl"
KITTY_EVENT_FD=3 kat "${opts[@]}" kitty-pinned-fixture
grep -F '"event":"repository_synced"' "$scratch/install.jsonl"
mv "$source" "$scratch/unavailable"
exec 3>"$scratch/cache.jsonl"
KITTY_EVENT_FD=3 kat "${opts[@]}" --pretend kitty-pinned-fixture::kitty-pinned-fixture
grep -F '"event":"repository_cache_hit"' "$scratch/cache.jsonl"

# A newly active repository now has the same package. Installed provenance
# must still reactivate the approved source for the user-selected update set.
fallback="$scratch/fallback"
mkdir -p "$fallback/app-test"
cp -a "$scratch/unavailable"/{profiles,metadata} "$fallback/"
cp -a "$scratch/unavailable/app-test/kitty-pinned-fixture" "$fallback/app-test/"
printf 'kitty-pinned-fallback\n' > "$fallback/profiles/repo_name"
mkdir -p /etc/portage/repos.conf
printf '[kitty-pinned-fallback]\nlocation = %s\nauto-sync = no\n' "$fallback" > "$active_config"
exec 3>"$scratch/update-plan.jsonl"
KITTY_EVENT_FD=3 kat "${opts[@]}" --pretend --update @selected
grep -F '"event":"repository_activated"' "$scratch/update-plan.jsonl" | grep -F '"repository":"kitty-pinned-fixture"'

# Explicitly approve the next revision. The real update must find and install
# it even though the active fallback contains the original package.
mv "$scratch/unavailable" "$source"
cp "$source/app-test/kitty-pinned-fixture/kitty-pinned-fixture-1.ebuild" \
    "$source/app-test/kitty-pinned-fixture/kitty-pinned-fixture-2.ebuild"
git -C "$source" add .
git -C "$source" -c user.name=Fixture -c user.email=fixture@kitty.invalid commit -m Update
new_revision=$(git -C "$source" rev-parse HEAD)
sed -i "s/$revision/$new_revision/" "$catalog"
exec 3>"$scratch/update-install.jsonl"
KITTY_EVENT_FD=3 kat "${opts[@]}" --update --oneshot app-test/kitty-pinned-fixture
grep -F '"event":"repository_synced"' "$scratch/update-install.jsonl"
test "$(portageq best_version / app-test/kitty-pinned-fixture)" = app-test/kitty-pinned-fixture-2
portageq has_version / =app-test/kitty-pinned-fixture-2::kitty-pinned-fixture
mv "$source" "$scratch/unavailable"
exec 3>"$scratch/world-plan.jsonl"
KITTY_EVENT_FD=3 kat "${opts[@]}" --pretend --update @world
grep -F '"event":"repository_activated"' "$scratch/world-plan.jsonl" | grep -F '"repository":"kitty-pinned-fixture"'
kat "${opts[@]}" --unmerge app-test/kitty-pinned-fixture

if KITTY_RECOVERY=disabled kat "${opts[@]}" --oneshot app-test/kitty-pinned-resume; then
    exit 1
fi
# Make the exact same CPV available from a competing active source only after
# the approved repository's build has failed.
mkdir -p "$fallback/app-test/kitty-pinned-resume"
cat > "$fallback/app-test/kitty-pinned-resume/kitty-pinned-resume-1.ebuild" <<'EBUILD'
EAPI=8
DESCRIPTION="Competing optional repository resume fixture"
KEYWORDS="amd64"
SLOT="0"
S="${WORKDIR}"
src_install() {
    printf '#!/bin/sh\nprintf "wrong repository\\n"\n' > kitty-pinned-resume
    dobin kitty-pinned-resume
}
EBUILD
sed -i "s/$new_revision/$revision/" "$catalog"
if KITTY_RECOVERY=disabled kat "${opts[@]}" --resume > "$scratch/revision-refusal.log" 2>&1; then
    cat "$scratch/revision-refusal.log"
    exit 1
fi
cat "$scratch/revision-refusal.log"
grep -F "approved revision $new_revision" "$scratch/revision-refusal.log"
sed -i "s/$revision/$new_revision/" "$catalog"
touch "$scratch/resume-ready"
exec 3>"$scratch/resume.jsonl"
KITTY_EVENT_FD=3 kat "${opts[@]}" --resume
grep -F '"event":"repository_cache_hit"' "$scratch/resume.jsonl"
portageq has_version / app-test/kitty-pinned-resume::kitty-pinned-fixture
kitty-pinned-resume | grep -Fx resumed
kat "${opts[@]}" --unmerge app-test/kitty-pinned-resume
