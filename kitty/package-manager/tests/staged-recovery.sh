#!/usr/bin/env bash
set -euxo pipefail

repo=$(mktemp -d /scratch/recovery.XXXXXX)
mkdir -p "$repo"/{profiles,metadata,app-test/kitty-recovery-base,app-test/kitty-recovery-job}
mkdir -p /etc/portage/repos.conf
config=/etc/portage/repos.conf/kitty-recovery-fixture.conf
test ! -e "$config"
trap 'rm -f -- "$config"' EXIT
printf '%s\n' kitty-recovery-fixture > "$repo/profiles/repo_name"
printf '%s\n' app-test > "$repo/profiles/categories"
printf '%s\n' 'masters = gentoo' 'thin-manifests = true' > "$repo/metadata/layout.conf"
printf '[kitty-recovery-fixture]\nlocation = %s\nauto-sync = no\n' "$repo" > "$config"
cat > "$repo/app-test/kitty-recovery-base/kitty-recovery-base-1.ebuild" <<'EBUILD'
EAPI=8
DESCRIPTION="Recovery fixture completed dependency"
SLOT="0"
KEYWORDS="amd64"
S="$WORKDIR"
src_compile() {
    printf '%s\n' "$MAKEOPTS" >> /scratch/kitty-recovery-base-attempts
}
src_install() {
    insinto /usr/share/kitty-recovery-base
    doins /scratch/kitty-recovery-base-attempts
}
EBUILD
cat > "$repo/app-test/kitty-recovery-job/kitty-recovery-job-1.ebuild" <<'EBUILD'
EAPI=8
DESCRIPTION="Recovery fixture with a controlled memory diagnostic"
SLOT="0"
KEYWORDS="amd64"
RDEPEND="app-test/kitty-recovery-base"
S="$WORKDIR"
src_prepare() {
    default
    printf '%s\n' prepared >> /scratch/kitty-recovery-prepares
    touch "$WORKDIR/fixture-work"
}
src_compile() {
    [[ -f "$WORKDIR/fixture-work" ]] || die "fixture intermediate absent"
    printf '%s\n' "$MAKEOPTS" >> /scratch/kitty-recovery-job-attempts
    if [[ "$MAKEOPTS" != "-j1" ]]; then
        die 'fixture compiler: Cannot allocate memory'
    fi
}
src_install() {
    insinto /usr/share/kitty-recovery-job
    doins /scratch/kitty-recovery-job-attempts
}
EBUILD
if [[ "${1:-}" == compiler ]]; then
    python3 - "$repo/app-test/kitty-recovery-job/kitty-recovery-job-1.ebuild" <<'PYFIX'
from pathlib import Path
import sys
p = Path(sys.argv[1])
s = p.read_text().replace('''    if [[ "$MAKEOPTS" != "-j1" ]]; then
        die 'fixture compiler: Cannot allocate memory'
    fi''','''    printf '%s\n' "$CC" >> /scratch/kitty-recovery-compilers
    if [[ "$CC" != "gcc" ]]; then
        die 'unsupported compiler: fixture configured toolchain'
    fi
    printf 'int main(void) { return 0; }\n' > smoke.c
    "$CC" smoke.c -o smoke || die
    ./smoke || die''')
p.write_text(s)
PYFIX
    export CC=kitty-invalid-cc CXX=kitty-invalid-cxx KITTY_RECOVERY_COMPILER=gcc
    : > /scratch/kitty-recovery-compilers
    set -- automatic
fi
export MAKEOPTS=-j8 KITTY_RECOVERY="${1:-automatic}" CLEAN_DELAY=0
export FEATURES="-sandbox -usersandbox -userpriv -pid-sandbox -network-sandbox -ipc-sandbox -mount-sandbox -news -parallel-install -preserve-libs"
export FETCHCOMMAND=/bin/false RESUMECOMMAND=/bin/false
options=(--ignore-default-opts --package-moves=n --color=n --jobs=1)
if portageq has_version / app-test/kitty-recovery-base; then
    emerge "${options[@]}" --unmerge app-test/kitty-recovery-base
fi
sha256sum /etc/portage/make.conf > /scratch/kitty-recovery-makeconf.sha256
: > /scratch/kitty-recovery-base-attempts
: > /scratch/kitty-recovery-job-attempts
: > /scratch/kitty-recovery-prepares
exec 3>/scratch/kitty-recovery.jsonl
KITTY_EVENT_FD=3 emerge "${options[@]}" --oneshot app-test/kitty-recovery-job
test "$(cat /scratch/kitty-recovery-base-attempts)" = "-j8"
if [[ "${KITTY_RECOVERY_COMPILER:-}" == gcc ]]; then
    test "$(cat /scratch/kitty-recovery-compilers)" = $'kitty-invalid-cc\ngcc'
    test "$(cat /scratch/kitty-recovery-prepares)" = $'prepared\nprepared'
    if grep -q '"event":"recovery_checkpoint"' /scratch/kitty-recovery.jsonl; then exit 1; fi
else
    test "$(cat /scratch/kitty-recovery-job-attempts)" = $'-j8\n-j1'
    test "$(cat /scratch/kitty-recovery-prepares)" = prepared
fi
test "$(portageq envvar MAKEOPTS)" = "-j8"
sha256sum -c /scratch/kitty-recovery-makeconf.sha256
portageq has_version / app-test/kitty-recovery-job
emerge "${options[@]}" --unmerge app-test/kitty-recovery-job app-test/kitty-recovery-base
