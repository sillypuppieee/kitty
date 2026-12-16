#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-only
set -euxo pipefail
repo=$(mktemp -d /scratch/kitty-real-timing.XXXXXX)
atom=app-test/kitty-zlib-timing
repo_name=kitty-real-timing
archive=/scratch/zlib-v1.4.tar.gz
conf=/etc/portage/repos.conf/kitty-real-timing.conf
test ! -e "$conf"
trap 'rm -f -- "$conf"' EXIT
printf 'b5f97f4f8d2a20084b0b829a785f14180f6280c826ba3fa39deb5d4c50f25034  %s\n' "$archive" | sha256sum -c -
mkdir -p "$repo"/{profiles,metadata,"$atom",distfiles} /etc/portage/repos.conf
printf '%s\n' "$repo_name" > "$repo/profiles/repo_name"
printf 'app-test\n' > "$repo/profiles/categories"
printf '%s\n' 'masters = gentoo' 'thin-manifests = true' > "$repo/metadata/layout.conf"
printf '[%s]\nlocation = %s\nauto-sync = no\n' "$repo_name" "$repo" > "$conf"
cp "$archive" "$repo/distfiles/"
cat > "$repo/$atom/kitty-zlib-timing-1.4.ebuild" <<'EBUILD'
EAPI=8
DESCRIPTION="Local compilation timing for the pinned zlib 1.4 source"
SLOT="0"
KEYWORDS="amd64"
LICENSE="ZLIB"
SRC_URI="https://github.com/madler/zlib/tarball/v1.4 -> zlib-v1.4.tar.gz"
S="${WORKDIR}/madler-zlib-dd9d5c2"
RESTRICT="fetch"

src_configure() {
    ./configure --prefix=/opt/kitty-zlib-timing || die
}
src_test() {
    emake test
}
src_install() {
    emake DESTDIR="${D}" install
}
EBUILD
python - "$archive" "$repo/$atom/Manifest" <<'PYTHON'
import hashlib
from pathlib import Path
import sys
archive, manifest = map(Path, sys.argv[1:])
data = archive.read_bytes()
manifest.write_text(f"DIST {archive.name} {len(data)} BLAKE2B {hashlib.blake2b(data).hexdigest()} SHA512 {hashlib.sha512(data).hexdigest()}\n")
PYTHON
export DISTDIR="$repo/distfiles" MAKEOPTS=-j4 CLEAN_DELAY=0
export FEATURES="test -ccache -sandbox -usersandbox -userpriv -userfetch -pid-sandbox -network-sandbox -ipc-sandbox -mount-sandbox -news -parallel-install -preserve-libs"
for round in 1 2 3 4 5; do
    echo "Timed zlib build $round"
    kat --ignore-default-opts --oneshot "=$atom-1.4::$repo_name"
    test -f /opt/kitty-zlib-timing/include/zlib.h
done
exec 3>"$repo/estimate.jsonl"
KITTY_EVENT_FD=3 kat --ignore-default-opts --pretend --oneshot "=$atom-1.4::$repo_name"
python - "$repo/estimate.jsonl" <<'PYTHON'
import json
import sqlite3
import sys
from _emerge.kitty_build_history import _database
import portage
events = [json.loads(line) for line in open(sys.argv[1])]
jobs = next(event["jobs"] for event in events if event["event"] == "install_plan")
job = next(job for job in jobs if job["package"] == "app-test/kitty-zlib-timing-1.4")
assert job["source_basis"] == "measured" and job["source_samples"] >= 5, job
assert job["source_confidence"] == "high", job
print(json.dumps(job))
with sqlite3.connect(_database(portage.settings)) as database:
    database.row_factory = sqlite3.Row
    records = database.execute(
        "SELECT * FROM source_samples WHERE cpv = ? AND repo = ?",
        ("app-test/kitty-zlib-timing-1.4", "kitty-real-timing"),
    )
    for record in records:
        print(json.dumps(dict(record)))
PYTHON
kat --ignore-default-opts --unmerge "$atom"
