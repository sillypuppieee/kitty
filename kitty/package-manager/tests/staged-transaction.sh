#!/usr/bin/env bash
# Run inside the disposable stage with its packaged Portage installed.
set -euxo pipefail

repo=$(mktemp -d /scratch/fixture.XXXXXX)
name=kitty-staged-test
repository=kitty-fixture
if [[ "${1:-}" == approved ]]; then
    name=kitty-approved-test
    repository=kitty-approved-fixture
    catalog=/etc/portage/kitty-repositories.toml
    test ! -e "$catalog"
    trap 'rm -f -- "$catalog"' EXIT
    cat > "$catalog" <<REPO
[repositories.kitty-unavailable]
location = "/scratch/nonexistent"

[repositories.kitty-approved-fixture]
location = "$repo"
masters = ["gentoo"]
REPO
else
    mkdir -p /etc/portage/repos.conf
    cat > /etc/portage/repos.conf/kitty-fixture.conf <<REPO
[kitty-fixture]
location = $repo
auto-sync = no
REPO
fi
mkdir -p "$repo"/{profiles,metadata,"app-test/$name"}
printf '%s\n' "$repository" > "$repo/profiles/repo_name"
printf '%s\n' app-test > "$repo/profiles/categories"
printf '%s\n' 'masters = gentoo' 'thin-manifests = true' > "$repo/metadata/layout.conf"
cat > "$repo/app-test/$name/$name-1.ebuild" <<'EBUILD'
EAPI=8
DESCRIPTION="Offline Kitty Portage installation fixture"
SLOT="0"
KEYWORDS="amd64"
IUSE="+kitty-demo"
S="$WORKDIR"

src_prepare() {
    default
    printf '%s\n' 'prepared fixture' > "$S/fixture.txt"
}

src_install() {
    insinto "/usr/share/$PN"
    printf '%s\n' 'Kitty transaction fixture' > "$T/marker"
    doins "$T/marker" "$S/fixture.txt"
}
EBUILD
if [[ "${1:-}" == source || "${1:-}" == registry || "${1:-}" == series || "${1:-}" == restore || "${1:-}" == stock-restore ]]; then
    cat >> "$repo/app-test/$name/$name-1.ebuild" <<'EBUILD'

src_compile() {
    printf '#include <stdio.h>\nint main(void) { puts("%s"); }\n'         "$(cat fixture.txt)" > fixture.c
    "${CC:-cc}" ${CFLAGS:-} fixture.c ${LDFLAGS:-} -o kitty-source-check || die
    printf "%s\n" "$MAKEOPTS" > "$T/jobs.txt"
    printf "%s\n" "${CC:-cc}" "$CFLAGS" "$LDFLAGS" > "$T/toolchain.txt"
}
src_test() {
    [[ "$(./kitty-source-check)" == "$(cat fixture.txt)" ]] || die
}
src_install() {
    insinto "/usr/share/$PN"
    printf '%s\n' 'Kitty transaction fixture' > "$T/marker"
    doins "$T/marker" "$S/fixture.txt"
    doins "$T/jobs.txt" "$T/toolchain.txt"
    if [[ -f "$S/addon.txt" ]]; then doins "$S/addon.txt"; fi
    if [[ -f "$S/version.txt" ]]; then doins "$S/version.txt"; fi
    dobin kitty-source-check
}
EBUILD
fi
export FEATURES="-sandbox -usersandbox -userpriv -userfetch -pid-sandbox -network-sandbox -ipc-sandbox -mount-sandbox -news -parallel-install -preserve-libs"
export CLEAN_DELAY=0
export FETCHCOMMAND=/bin/false RESUMECOMMAND=/bin/false
options=(--kitty-progress=verbose --color=n --ignore-default-opts --package-moves=n)
atom="app-test/$name"
marker="/usr/share/$name/marker"
manager=emerge
request=$atom
if [[ "${1:-}" == kat || "${1:-}" == dashboard ]]; then
    manager=kat
    request=$name
fi
if [[ "${1:-}" == dashboard ]]; then
    options=(--ignore-default-opts --package-moves=n)
fi
if [[ "${1:-}" == ambiguity ]]; then
    printf '%s\n' app-misc >> "$repo/profiles/categories"
    mkdir -p "$repo/app-misc/$name"
    cp "$repo/app-test/$name/$name-1.ebuild" "$repo/app-misc/$name/$name-1.ebuild"
    kat "${options[@]}" --pretend --oneshot "$name"
    exit
fi
if [[ "${1:-}" == series ]]; then
    series_registry="/etc/portage/kitty-modifications/$atom.kat.d"
    stale=$(mktemp -d /scratch/kitty-series-previous.XXXXXX)
    for order in 0010 0020 0030; do
        path="$series_registry/$order.kat"
        if [[ -f "$path" ]]; then mv -- "$path" "$stale/"; fi
    done
fi
if [[ "${1:-}" == cleanup ]]; then
    emerge "${options[@]}" --unmerge "$atom"
    test ! -e "$marker"
    exit
fi
if [[ ( "${1:-}" == source || "${1:-}" == registry || "${1:-}" == series || "${1:-}" == restore || "${1:-}" == stock-restore ) && -e "$marker" ]]; then
    emerge "${options[@]}" --unmerge "$atom"
fi
test ! -e "$marker"

if [[ "${1:-}" == binary || "${1:-}" == binary-prompt ]]; then
    PKGDIR=$(mktemp -d /scratch/binpkgs.XXXXXX)
    export PKGDIR
    exec 3>/scratch/package-mode-no-binary.jsonl
    if KITTY_EVENT_FD=3 emerge "${options[@]}" --kitty-package-mode=binary --pretend --oneshot "$atom"; then
        echo 'Binary-only unexpectedly resolved without a binpkg' >&2
        exit 1
    fi

    packages=("$atom")
    if [[ "${1:-}" == binary-prompt ]]; then
        mkdir -p "$repo/app-test/kitty-small-test"
        cat > "$repo/app-test/kitty-small-test/kitty-small-test-1.ebuild" <<'EBUILD'
EAPI=8
DESCRIPTION="Small source job for the mixed binary prompt fixture"
SLOT="0"
KEYWORDS="amd64"
S="$WORKDIR"
src_install() {
    insinto "/usr/share/$PN"
    printf '%s\n' small > "$T/marker"
    doins "$T/marker"
}
EBUILD
        printf '\nRDEPEND="app-test/kitty-small-test"\n' >> "$repo/app-test/$name/$name-1.ebuild"
        packages+=(app-test/kitty-small-test)
    fi

    exec 3>/scratch/package-mode-source.jsonl
    KITTY_EVENT_FD=3 emerge "${options[@]}" --kitty-package-mode=source --buildpkg --oneshot "$atom"
    grep -Fx 'Kitty transaction fixture' "$marker"
    emerge "${options[@]}" --unmerge "${packages[@]}"
    test ! -e "$marker"

    if [[ "${1:-}" == binary-prompt ]]; then
        export KITTY_BINARY_ASK_PACKAGES="$atom"
        exec 3>/scratch/package-prompt-accept.jsonl
        KITTY_EVENT_FD=3 "$manager" "${options[@]}" --oneshot "$request"
        grep -Fx 'Kitty transaction fixture' "$marker"
        emerge "${options[@]}" --unmerge "${packages[@]}"

        exec 3>/scratch/package-prompt-decline.jsonl
        KITTY_EVENT_FD=3 "$manager" "${options[@]}" --oneshot "$request"
        grep -Fx 'Kitty transaction fixture' "$marker"
        emerge "${options[@]}" --unmerge "${packages[@]}"
        test ! -e "$marker"
        if portageq has_version / "$atom"; then
            exit 1
        fi
        exit 0
    fi

    exec 3>/scratch/package-mode-auto.jsonl
    KITTY_EVENT_FD=3 emerge "${options[@]}" --kitty-package-mode=auto --pretend --oneshot "$atom"
    test ! -e "$marker"

    exec 3>/scratch/package-mode-binary.jsonl
    KITTY_EVENT_FD=3 emerge "${options[@]}" --kitty-package-mode=binary --oneshot "$atom"
    grep -Fx 'Kitty transaction fixture' "$marker"
    portageq has_version / "$atom"
    emerge "${options[@]}" --unmerge "$atom"
    test ! -e "$marker"
    if portageq has_version / "$atom"; then
        exit 1
    fi

    exec 3>/scratch/package-mode-auto-mismatch.jsonl
    USE=-kitty-demo KITTY_EVENT_FD=3 emerge "${options[@]}" --kitty-package-mode=auto --pretend --oneshot "$atom"
    exec 3>/scratch/package-mode-binary-mismatch.jsonl
    if USE=-kitty-demo KITTY_EVENT_FD=3 emerge "${options[@]}" --kitty-package-mode=binary --pretend --oneshot "$atom"; then
        echo 'Binary-only unexpectedly accepted incompatible USE flags' >&2
        exit 1
    fi
    exit 0
fi

exec 3>"/scratch/$name-plan.jsonl"
KITTY_EVENT_FD=3 "$manager" "${options[@]}" --pretend --oneshot "$request"
test ! -e "$marker"

exec 3>"/scratch/$name-install.jsonl"
KITTY_EVENT_FD=3 "$manager" "${options[@]}" --oneshot "$request"
grep -Fx 'Kitty transaction fixture' "$marker"
portageq has_version / "$atom"

if [[ "${1:-}" == source || "${1:-}" == registry || "${1:-}" == series || "${1:-}" == restore || "${1:-}" == stock-restore ]]; then
    export PATH="/scratch:$PATH"
    workspace=$(mktemp -d /scratch/kitty-source-test.XXXXXX)
    if [[ "${1:-}" == source ]]; then
        export XDG_STATE_HOME="$workspace/state"
        prepared=$(/scratch/kitty-source open /usr/bin/kitty-source-check)
        [[ $prepared == "$XDG_STATE_HOME/kitty/source/$atom-1" ]]
        [[ $(/scratch/kitty-source open "$name") == "$prepared" ]]
        mv "$prepared" "$workspace/prepared"
    else
        /scratch/kitty-source prepare "$name" --workspace "$workspace/prepared"
    fi
    grep -Fx 'prepared fixture' "$workspace/prepared/fixture.txt"
    cp -a "$workspace/prepared" "$workspace/target"
    printf '%s\n' 'patched fixture' > "$workspace/prepared/fixture.txt"
    /scratch/kitty-source export "$atom" --version 1 --repository "$repository" \
        --workspace "$workspace/prepared" --output "$workspace/fixture.kat"
    /scratch/kitty-source import "$workspace/fixture.kat" --workspace "$workspace/target"
    grep -Fx 'patched fixture' "$workspace/target/fixture.txt"
    if [[ "${1:-}" == source ]]; then
        /scratch/kitty-source status --workspace "$workspace/prepared" |
            grep -F ' M fixture.txt'
        /scratch/kitty-source test "$workspace/fixture.kat"
        [[ $(kitty-source-check) == "prepared fixture" ]]
    fi
    /scratch/kitty-source build "$workspace/fixture.kat" --output-dir "$workspace/binpkgs"
    if [[ "${1:-}" == series ]]; then
        python - "$workspace/binpkgs" "$workspace/fixture.kat" <<'PYTHON'
import hashlib, json, sys
from pathlib import Path
import portage
from portage.gpkg import gpkg

directory, tweak = map(Path, sys.argv[1:])
receipt = json.loads((directory / "kitty-source-bundle.json").read_text())
package = directory / receipt["file"]
provenance = json.loads(gpkg(portage.settings, gpkg_file=str(package)).get_metadata("KITTY_MODIFICATIONS"))
assert provenance == receipt["build_provenance"], provenance
assert provenance["modifications"][0]["sha256"] == hashlib.sha256(tweak.read_bytes()).hexdigest()
print(provenance)
PYTHON
    fi
    grep -Fx 'prepared fixture' "/usr/share/$name/fixture.txt"
    /scratch/kitty-source apply "$workspace/binpkgs" --backup-dir "$workspace/backup" --yes
    grep -Fx 'patched fixture' "/usr/share/$name/fixture.txt"
    test "$(kitty-source-check)" = "patched fixture"
    if [[ "${1:-}" == restore || "${1:-}" == stock-restore ]]; then
        /scratch/kitty-recover inspect "$workspace/backup"
        if [[ "${1:-}" == restore ]]; then
            cp -a "$workspace/backup" "$workspace/tampered-backup"
            python - "$workspace/tampered-backup/kitty-source-bundle.json" <<'PYTHON'
import json
from pathlib import Path
import sys
path = Path(sys.argv[1])
receipt = json.loads(path.read_text())
receipt["sha256"] = "0" * 64
path.write_text(json.dumps(receipt))
PYTHON
            if /scratch/kitty-recover restore "$workspace/tampered-backup" \
                --archive-dir "$workspace/unexpected" --yes; then exit 1; fi
            test ! -e "$workspace/unexpected"
            touch "$workspace/unwritable"
            if /scratch/kitty-recover restore "$workspace/backup" \
                --archive-dir "$workspace/unwritable" --yes; then exit 1; fi
            if /scratch/kitty-recover restore "$workspace/backup" \
                --archive-dir "$workspace/failed-replacement" --engine /bin/false --yes; then exit 1; fi
            failure=("$workspace/failed-replacement/"*)
            grep -F '"status": "failed"' "${failure[0]}/metadata.json"
            /scratch/kitty-recover inspect "${failure[0]}/binaries"
            test "$(kitty-source-check)" = "patched fixture"
        fi
        if [[ "${1:-}" == stock-restore ]]; then
            mkdir "$workspace/disabled-kat"
            printf '#!/bin/sh\nexit 91\n' > "$workspace/disabled-kat/kat"
            chmod +x "$workspace/disabled-kat/kat"
            if PATH="$workspace/disabled-kat:$PATH" kat --version; then
                exit 1
            fi
            PATH="$workspace/disabled-kat:$PATH" \
                PYTHONPATH=/scratch/stock-prefix/lib/python3.14/site-packages \
                /scratch/kitty-recover restore "$workspace/backup" --archive-dir "$workspace/recovery" \
                --source "$workspace/target" --modification "$workspace/fixture.kat" --yes \
                --engine /scratch/stock-prefix/bin/emerge --snapshot-tool /scratch/stock-prefix/bin/quickpkg
        else
            /scratch/kitty-recover restore "$workspace/backup" --archive-dir "$workspace/recovery" \
                --source "$workspace/target" --modification "$workspace/fixture.kat" --yes
        fi
        archive=("$workspace/recovery/"*)
        grep -F '"status": "restored"' "${archive[0]}/metadata.json"
        test -f "${archive[0]}/source/fixture.txt"
        test -f "${archive[0]}/modification.kat"
        /scratch/kitty-recover inspect "${archive[0]}/binaries"
    else
        /scratch/kitty-source restore "$workspace/backup" --yes
    fi
    grep -Fx 'prepared fixture' "/usr/share/$name/fixture.txt"
    test "$(kitty-source-check)" = "prepared fixture"
    if [[ "${1:-}" == series ]]; then
        cp -a "$workspace/prepared" "$workspace/addition"
        git -C "$workspace/addition" reset --hard HEAD
        printf "%s\n" "second modification" > "$workspace/addition/addon.txt"
        git -C "$workspace/addition" add addon.txt
        /scratch/kitty-source export "$atom" --name "Add marker" --version 1 --repository "$repository" \
            --workspace "$workspace/addition" --output "$workspace/addition.kat"
        cp -a "$workspace/prepared" "$workspace/conflict"
        git -C "$workspace/conflict" reset --hard HEAD
        printf "%s\n" "conflicting edit" > "$workspace/conflict/fixture.txt"
        /scratch/kitty-source export "$atom" --name "Conflicting edit" --version 1 --repository "$repository" \
            --workspace "$workspace/conflict" --output "$workspace/conflict.kat"
        /scratch/kitty-source enable "$workspace/fixture.kat" --order 10
        /scratch/kitty-source enable "$workspace/addition.kat" --order 20
        /scratch/kitty-source list | grep -F "order=0020 Add marker"
        FEATURES="$FEATURES buildpkg" BINPKG_FORMAT=gpkg PKGDIR="$workspace/native-binpkgs" \
            kat "${options[@]}" --oneshot "$atom"
        python - "$workspace/native-binpkgs" "$workspace/fixture.kat" "$workspace/addition.kat" <<'PYTHON'
import hashlib, json, sys
from pathlib import Path
import portage
from portage.gpkg import gpkg

directory, *tweaks = map(Path, sys.argv[1:])
package, = directory.rglob("*.gpkg.tar")
provenance = json.loads(gpkg(portage.settings, gpkg_file=str(package)).get_metadata("KITTY_MODIFICATIONS"))
expected = [hashlib.sha256(tweak.read_bytes()).hexdigest() for tweak in tweaks]
assert [entry["sha256"] for entry in provenance["modifications"]] == expected, provenance
installed = Path("/var/db/pkg/app-test/kitty-staged-test-1/KITTY_MODIFICATIONS")
assert json.loads(installed.read_text()) == provenance
print(provenance)
PYTHON
        test "$(kitty-source-check)" = "patched fixture"
        grep -Fx "second modification" "/usr/share/$name/addon.txt"
        /scratch/kitty-source enable "$workspace/conflict.kat" --order 30
        if kat "${options[@]}" --oneshot "$atom"; then
            echo "Overlapping modification unexpectedly installed" >&2
            exit 1
        fi
        test "$(kitty-source-check)" = "patched fixture"
        /scratch/kitty-source disable "$atom" --order 30
        /scratch/kitty-recover restore "$workspace/backup" --archive-dir "$workspace/recovery" --yes
        archive=("$workspace/recovery/"*)
        cmp "$workspace/fixture.kat" "${archive[0]}/modifications/0010.kat"
        cmp "$workspace/addition.kat" "${archive[0]}/modifications/0020.kat"
        test "$(kitty-source-check)" = "prepared fixture"
        test ! -e "/usr/share/$name/addon.txt"
        if /scratch/kitty-source list | grep -F "$atom"; then
            exit 1
        fi
    fi
    if [[ "${1:-}" == registry ]]; then
        /scratch/kitty-source enable "$workspace/fixture.kat"
        /scratch/kitty-source list
        registered="/etc/portage/kitty-modifications/$atom.kat"
        cmp "$registered" "$workspace/fixture.kat"
        python - "$atom" "${options[@]}" <<'PYTHON'
import os, pty, subprocess, sys
master, terminal = pty.openpty()
os.write(master, b"n\n")
run = subprocess.run(["kat", *sys.argv[2:], "--output=compact", "--ask", "--oneshot", sys.argv[1]],
                     stdin=terminal, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, timeout=45)
text = run.stdout
assert ".kat" in text and text.index(".kat") < text.index("Proceed with this transaction?"), text
assert "Reapply" in text and "Quitting." in text, text
print(text)
print("KAT_MODIFICATION_BEFORE_CONFIRMATION_OK")
PYTHON
        test "$(kitty-source-check)" = "prepared fixture"
        PKGDIR="$workspace/backup" kat "${options[@]}" --usepkg --oneshot "$atom"
        test "$(kitty-source-check)" = "patched fixture"
        cp "$repo/app-test/$name/$name-1.ebuild" "$repo/app-test/$name/$name-2.ebuild"
        kat "${options[@]}" --pretend "=$atom-2" | grep -F 'Carry forward from 1'
        test "$(kitty-source-check)" = "patched fixture"
        cat >> "$repo/app-test/$name/$name-2.ebuild" <<'EBUILD'

src_prepare() {
    default
    printf '%s\n' 'prepared fixture' > "$S/fixture.txt"
    printf '%s\n' 'new version file' > "$S/version.txt"
}
EBUILD
        # The old registration survives a clean upgrade and a second install.
        kat "${options[@]}" --oneshot "=$atom-2"
        test "$(kitty-source-check)" = "patched fixture"
        grep -Fx "new version file" "/usr/share/$name/version.txt"
        kat "${options[@]}" --oneshot "$name"
        test "$(kitty-source-check)" = "patched fixture"
        cmp "$registered" "$workspace/fixture.kat"
        grep -F "$(sha256sum "$registered" | cut -d " " -f1)" "/var/db/pkg/$atom-2/KITTY_MODIFICATIONS"
        echo KAT_CARRY_FORWARD_OK
        mv "$registered" "$workspace/missing.kat"
        if kat "${options[@]}" --pretend --oneshot "$atom"; then exit 1; fi
        mv "$workspace/missing.kat" "$registered"
        cp "$repo/app-test/$name/$name-2.ebuild" "$repo/app-test/$name/$name-3.ebuild"
        sed -i 's/prepared fixture/incompatible upstream/g' "$repo/app-test/$name/$name-3.ebuild"
        if kat "${options[@]}" --oneshot "=$atom-3"; then exit 1; fi
        portageq has_version / "=$atom-2"
        test "$(kitty-source-check)" = "patched fixture"
        cmp "$registered" "$workspace/fixture.kat"
        echo KAT_CONFLICT_PRESERVED_OK
        # Return to v1 to exercise the separate manual rebase/recovery workflow.
        kat "${options[@]}" --oneshot "=$atom-1"
        /scratch/kitty-source prepare "=$atom-2::$repository" --available --workspace "$workspace/new-version"
        /scratch/kitty-source rebase "$workspace/fixture.kat" --workspace "$workspace/new-version" --output "$workspace/rebased.kat"
        /scratch/kitty-source import "$workspace/rebased.kat" --workspace "$workspace/new-version" --dry-run
        /scratch/kitty-source test "$workspace/rebased.kat" --available
        /scratch/kitty-source build "$workspace/rebased.kat" --available --output-dir "$workspace/update-bundle"
        portageq has_version / "=$atom-1"
        test "$(kitty-source-check)" = "patched fixture"
        /scratch/kitty-source apply "$workspace/update-bundle" --backup-dir "$workspace/pre-update" --yes
        portageq has_version / "=$atom-2"
        grep -Fx "new version file" "/usr/share/$name/version.txt"
        test "$(kitty-source-check)" = "patched fixture"
        if [[ "${2:-}" == update-recover ]]; then
            /scratch/kitty-recover restore "$workspace/pre-update" --archive-dir "$workspace/update-recovery" \
                --installed-selector "=$atom-2::$repository" --yes
            recovered=("$workspace/update-recovery/"*)
            /scratch/kitty-recover inspect "${recovered[0]}/binaries" | grep -F "=$atom-2::$repository"
            /scratch/kitty-source enable "$workspace/fixture.kat"
        else
            /scratch/kitty-source restore "$workspace/pre-update" --yes
        fi
        portageq has_version / "=$atom-1"
        test ! -e "/usr/share/$name/version.txt"
        /scratch/kitty-source disable "$atom"
        mv "/etc/portage/kitty-modifications/$atom.kat.disabled" "$workspace/disabled.kat"
        /scratch/kitty-source prepare "$name" --workspace "$workspace/override-source"
        /scratch/kitty-source export "$atom" --version 1 --repository "$repository" \
            --jobs 3 --compiler gcc --optimization 1 --linker bfd --workspace "$workspace/override-source" --output "$workspace/jobs.kat"
        /scratch/kitty-source enable "$workspace/jobs.kat"
        MAKEOPTS=-j8 kat "${options[@]}" --oneshot "=$atom-1"
        grep -Fx -- -j3 "/usr/share/$name/jobs.txt"
        grep -Fx gcc "/usr/share/$name/toolchain.txt"
        grep -E -- "(^| )-O1( |$)" "/usr/share/$name/toolchain.txt"
        grep -E -- "(^| )-fuse-ld=bfd( |$)" "/usr/share/$name/toolchain.txt"
        test "$(kitty-source-check)" = "prepared fixture"
        /scratch/kitty-source disable "$atom"
        mv "/etc/portage/kitty-modifications/$atom.kat.disabled" "$workspace/disabled-jobs.kat"
    fi
fi

exec 3>"/scratch/$name-unmerge.jsonl"
KITTY_EVENT_FD=3 "$manager" "${options[@]}" --unmerge "$atom"
test ! -e "$marker"
if portageq has_version / "$atom"; then
    echo 'Fixture still present in staged package database' >&2
    exit 1
fi
