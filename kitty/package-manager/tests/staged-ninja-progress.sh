#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-only
set -euxo pipefail
repo=$(mktemp -d /scratch/kitty-ninja.XXXXXX)
atom=app-test/kitty-ninja-steps
conf=/etc/portage/repos.conf/kitty-ninja.conf
test ! -e "$conf"
trap 'rm -f -- "$conf"' EXIT
mkdir -p "$repo"/{profiles,metadata,"$atom"} /etc/portage/repos.conf
printf 'kitty-ninja\n' > "$repo/profiles/repo_name"
printf 'app-test\n' > "$repo/profiles/categories"
printf '%s\n' 'masters = gentoo' 'thin-manifests = true' > "$repo/metadata/layout.conf"
printf '[kitty-ninja]\nlocation = %s\nauto-sync = no\n' "$repo" > "$conf"
cat > "$repo/$atom/kitty-ninja-steps-1.ebuild" <<'EBUILD'
EAPI=8
DESCRIPTION="Actual Ninja compilation steps for the Kitty progress journal"
SLOT="0"
KEYWORDS="amd64"
S="${WORKDIR}"

src_compile() {
    cat > build.ninja <<'NINJA'
rule fixture
  command = sleep 1 && touch $out
build first: fixture
build second: fixture first
build third: fixture second
NINJA
    ninja -j1 || die
}
src_install() {
    insinto /usr/share/kitty-ninja-steps
    doins third
}
EBUILD
export FEATURES="-sandbox -usersandbox -userpriv -userfetch -pid-sandbox -network-sandbox -ipc-sandbox -mount-sandbox -news -parallel-install -preserve-libs"
export CLEAN_DELAY=0
exec 3>"$repo/events.jsonl"
KITTY_EVENT_FD=3 kat --kitty-progress=dashboard --ignore-default-opts --oneshot "$atom"
test -f /usr/share/kitty-ninja-steps/third
python - "$repo/events.jsonl" <<'PY'
import json
import sys
events = [json.loads(row) for row in open(sys.argv[1])]
steps = [event for event in events if event["event"] == "compile_steps"]
assert len(steps) >= 2, steps
assert any(0 < event["completed"] < event["total"] == 3 for event in steps), steps
assert steps[-1]["completed"] == steps[-1]["total"] == 3, steps
for event in steps:
    print(event)
PY
kat --ignore-default-opts --unmerge "$atom"
