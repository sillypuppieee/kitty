#!/bin/bash
# SPDX-License-Identifier: GPL-2.0-only
# Invoked only by the isolated Portage stage.
[[ $PWD == /scratch && -x /scratch/test-fixture.sh ]] || exit 2
set -euo pipefail
export FEATURES="-sandbox -usersandbox -userpriv -userfetch -pid-sandbox -network-sandbox -ipc-sandbox -mount-sandbox -news -parallel-install -preserve-libs"
export MAKEOPTS=-j2 CLEAN_DELAY=0 FETCHCOMMAND=/bin/false RESUMECOMMAND=/bin/false
repo=/scratch/actions
mkdir -p "$repo"/{profiles,metadata,app-test/kat-display} /etc/portage/repos.conf
printf 'kat-display\n' > "$repo/profiles/repo_name"
echo app-test > "$repo/profiles/categories"
printf 'masters = gentoo\nthin-manifests = true\n' > "$repo/metadata/layout.conf"
printf '[kat-display]\nlocation = %s\nauto-sync = no\n' "$repo" > /etc/portage/repos.conf/kat-display.conf
cat > "$repo/app-test/kat-display/kat-display-1.ebuild" <<'EB'
EAPI=8
SLOT="0"
KEYWORDS="amd64"
DESCRIPTION="KAT terminal test"
S="${WORKDIR}"
src_compile() {
    for ((i=1;i<=104;i++)); do
        printf '[%d/104] gcc -Wall -O2 -c src/sample%d.c -o sample%d.o\n' "$i" "$i" "$i"
    done
    echo "sample.c:14: warning: controlled warning"
    echo "sample.c:14: warning: controlled warning"
    echo "unrecognised fixture text"
    printf 'int main(void){return 0;}\n' > tiny.c
    gcc -c tiny.c -o tiny.o || die
    gcc tiny.o -o tiny || die
    cp "$T/build.log" "/scratch/interim-$DISPLAY_MODE" || die
}
src_install() { dobin tiny; }
EB
opts=(--ignore-default-opts --package-moves=n --color=n --quiet-build=n --oneshot)
for m in compact quiet auto live full; do
    export DISPLAY_MODE=$m
    kat "${opts[@]}" --output="$m" app-test/kat-display > "/scratch/fixture-$m" 2>&1 || { tail -45 "/scratch/fixture-$m"; exit 1; }
    /usr/bin/tiny
    grep -q 'unrecognised fixture text' "/scratch/fixture-$m"
    grep -q 'controlled warning' "/scratch/fixture-$m"
    grep -q 'sample104.c -o sample104.o' "/scratch/interim-$m"
    test "$(grep -c 'controlled warning' "/scratch/interim-$m")" = 2
    if [[ $m != full ]]; then
        test "$(grep -c 'controlled warning' "/scratch/fixture-$m")" = 1
    fi
    if [[ $m == full ]]; then
        grep -q 'gcc -Wall' "/scratch/fixture-$m"
    else
        grep -q 'compile exit 0' "/scratch/fixture-$m"
    fi
    if [[ $m != full ]]; then
        grep -q 'app-test/kat-display-1  .*  Source' "/scratch/fixture-$m"
        ! grep -q 'gcc -Wall' "/scratch/fixture-$m" || exit 1
    fi
    echo "KAT_OUTPUT_OK $m"
done
# Exercise a real tty. The same data used in a pipe must never animate.
export DISPLAY_MODE=tty
TERM=xterm-256color NO_COLOR=1 script -qec "kat ${opts[*]} --output=auto app-test/kat-display" /dev/null \
    > /scratch/fixture-tty
grep -qF $'\033[2K' /scratch/fixture-tty
grep -q '104/104' /scratch/fixture-tty
grep -q 'compile exit 0' /scratch/fixture-tty
if grep -qF $'\033[2K' /scratch/fixture-live; then exit 1; fi
echo KAT_TTY_OK

# A real linker error should expose the failed invocation even in quiet mode.
ebuild="$repo/app-test/kat-display/kat-display-1.ebuild"
sed -i 's/gcc tiny.o -o tiny/gcc tiny.o -lkat_missing_fixture -o tiny/' "$ebuild"
if KITTY_RECOVERY=disabled kat "${opts[@]}" --output=quiet app-test/kat-display > /scratch/link-failure 2>&1; then
    exit 1
fi
grep -F 'cannot find -lkat_missing_fixture' /scratch/link-failure
grep -F 'Build log:' /scratch/link-failure
sed -i 's/gcc tiny.o -lkat_missing_fixture -o tiny/gcc tiny.o -o tiny/' "$ebuild"
echo KAT_LINK_FAILURE_OK
# A build failure must also keep the original command and exit status.
sed -i "/^src_compile() {/a\    echo gcc -DDETAIL -c failing.c\n    echo failing.c:17: fatal error: controlled failure\n    die fixture" "$repo/app-test/kat-display/kat-display-1.ebuild"
if KITTY_RECOVERY=disabled kat "${opts[@]}" --output=live app-test/kat-display > /scratch/failure 2>&1; then
    exit 1
fi
grep -F 'failing.c:17: fatal error: controlled failure' /scratch/failure
grep -F 'gcc -DDETAIL -c failing.c' /scratch/failure
grep -F 'Build log:' /scratch/failure
echo KAT_FAILURE_OK
kat --output=compact --unmerge --ignore-default-opts --color=n app-test/kat-display
