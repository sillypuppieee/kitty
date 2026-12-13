#!/usr/bin/env bash
set -euxo pipefail
scratch=$(mktemp -d /scratch/kitty-adaptive.XXXXXX)
repo="$scratch/repo"
config=/etc/portage/repos.conf/kitty-adaptive-fixture.conf
test ! -e "$config"
trap 'rm -f -- "$config"' EXIT
mkdir -p "$repo"/{profiles,metadata,app-test/kitty-adaptive-one,app-test/kitty-adaptive-two}
mkdir -p /etc/portage/repos.conf
printf '%s\n' kitty-adaptive-fixture > "$repo/profiles/repo_name"
printf '%s\n' app-test > "$repo/profiles/categories"
printf '%s\n' 'masters = gentoo' 'thin-manifests = true' > "$repo/metadata/layout.conf"
printf '[kitty-adaptive-fixture]\nlocation = %s\nauto-sync = no\n' "$repo" > "$config"
for name in kitty-adaptive-one kitty-adaptive-two; do
    cat > "$repo/app-test/$name/$name-1.ebuild" <<'EBUILD'
EAPI=8
DESCRIPTION="KAT adaptive schedule fixture"
KEYWORDS="amd64"
SLOT="0"
S="$WORKDIR"

src_compile() {
    sleep 1
}
EBUILD
done
export KITTY_ADAPTIVE_JOBS=yes KITTY_MEMORY_RESERVE_MIB=1000000
export FEATURES="-sandbox -usersandbox -userpriv -userfetch -pid-sandbox -network-sandbox -ipc-sandbox -mount-sandbox -news -parallel-install -preserve-libs"
export FETCHCOMMAND=/bin/false RESUMECOMMAND=/bin/false CLEAN_DELAY=0
opts=(--ignore-default-opts --package-moves=n --color=n)
atoms=(app-test/kitty-adaptive-one app-test/kitty-adaptive-two)
exec 3>"$scratch/install.jsonl"
KITTY_EVENT_FD=3 kat "${opts[@]}" --jobs=2 --kitty-progress=dashboard --oneshot "${atoms[@]}"
grep -F '"event":"source_job_throttled"' "$scratch/install.jsonl"
python3 - "$scratch/install.jsonl" <<'PY'
import json
import sys
with open(sys.argv[1]) as stream:
    rows = [json.loads(line) for line in stream]
starts = [index for index, row in enumerate(rows) if row["event"] == "job_queued" and row["job"] == "build"]
finished = [index for index, row in enumerate(rows) if row["event"] == "job_finished" and row["job"] == "build"]
assert len(starts) == len(finished) == 2 and starts[0] < finished[0] < starts[1] < finished[1]
assert rows[-1]["exit_status"] == 0
print("Two jobs completed with serial admission under the configured memory reserve.")
PY
kat "${opts[@]}" --unmerge "${atoms[@]}"
