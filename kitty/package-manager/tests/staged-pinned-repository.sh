#!/usr/bin/env bash
set -euxo pipefail
export PATH="/scratch:$PATH"
scratch=$(mktemp -d /scratch/kitty-pinned-repo.XXXXXX)
source="$scratch/repo"
catalog=/etc/portage/kitty-repositories.toml
test ! -e "$catalog"
trap 'rm -f -- "$catalog"' EXIT
mkdir -p "$source"/{profiles,metadata,app-test/kitty-pinned-fixture}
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
packages = ["app-test/kitty-pinned-fixture"]
masters = ["gentoo"]
TOML
export FEATURES="-sandbox -usersandbox -userpriv -userfetch -pid-sandbox -network-sandbox -ipc-sandbox -mount-sandbox -news -parallel-install -preserve-libs"
export FETCHCOMMAND=/bin/false RESUMECOMMAND=/bin/false CLEAN_DELAY=0
opts=(--ignore-default-opts --package-moves=n --color=n)
exec 3>"$scratch/install.jsonl"
KITTY_EVENT_FD=3 kat "${opts[@]}" --oneshot app-test/kitty-pinned-fixture
grep -F '"event":"repository_synced"' "$scratch/install.jsonl"
mv "$source" "$scratch/unavailable"
exec 3>"$scratch/cache.jsonl"
KITTY_EVENT_FD=3 kat "${opts[@]}" --pretend app-test/kitty-pinned-fixture
grep -F '"event":"repository_cache_hit"' "$scratch/cache.jsonl"
kat "${opts[@]}" --unmerge app-test/kitty-pinned-fixture
