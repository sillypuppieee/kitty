#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-only
set -euxo pipefail
repo=$(mktemp -d /scratch/kitty-tweak-use.XXXXXX)
atom=app-test/kitty-tweak-use
dep=app-test/kitty-tweak-dependency
repository=kitty-tweak-use
conf=/etc/portage/repos.conf/kitty-tweak-use.conf
policy=/etc/portage/package.use/99-kitty-tweak-test
test ! -e "$conf"
test ! -e "$policy"
trap 'rm -f -- "$conf" "$policy"' EXIT
mkdir -p "$repo"/{profiles,metadata,"$atom","$dep"} /etc/portage/{repos.conf,package.use}
printf '%s\n' "$repository" > "$repo/profiles/repo_name"
printf 'app-test\n' > "$repo/profiles/categories"
printf '%s\n' 'masters = gentoo' 'thin-manifests = true' > "$repo/metadata/layout.conf"
printf '[%s]\nlocation = %s\nauto-sync = no\n' "$repository" "$repo" > "$conf"
cat > "$repo/$atom/kitty-tweak-use-1.ebuild" <<'EBUILD'
EAPI=8
DESCRIPTION="Scoped USE selection fixture"
SLOT="0"
KEYWORDS="amd64"
IUSE="kitty-extra"
RDEPEND="kitty-extra? ( app-test/kitty-tweak-dependency )"
BDEPEND="${RDEPEND}"
S="${WORKDIR}"

src_install() {
    insinto /usr/share/kitty-tweak-use
    if use kitty-extra; then
        printf 'enabled\n' > "$T/option"
    else
        printf 'disabled\n' > "$T/option"
    fi
    doins "$T/option"
}
EBUILD
cat > "$repo/$dep/kitty-tweak-dependency-1.ebuild" <<'EBUILD'
EAPI=8
DESCRIPTION="Dependency required by the USE fixture"
SLOT="0"
KEYWORDS="amd64"
S="${WORKDIR}"
src_install() {
    insinto /usr/share/kitty-tweak-dependency
    printf 'dependency\n' > "$T/installed"
    doins "$T/installed"
}
EBUILD
export PATH="/scratch:$PATH"
export FEATURES="-sandbox -usersandbox -userpriv -userfetch -pid-sandbox -network-sandbox -ipc-sandbox -mount-sandbox -news -parallel-install -preserve-libs"
export CLEAN_DELAY=0
settings=$(sha256sum /etc/portage/make.conf)
kat --ignore-default-opts --oneshot "$atom"
grep -Fx disabled /usr/share/kitty-tweak-use/option
kitty-source prepare "$atom" --workspace "$repo/workspace"
kitty-source export "$atom" --version 1 --repository "$repository" --use kitty-extra \
    --workspace "$repo/workspace" --output "$repo/feature.kat"
if kitty-source build "$repo/feature.kat" --output-dir "$repo/missing-dependency"; then exit 1; fi
test ! -e "$repo/missing-dependency"
! portageq has_version / "$dep"
kitty-source enable "$repo/feature.kat"
kat --ignore-default-opts --oneshot "$atom"
portageq has_version / "$dep"
grep -Fx enabled /usr/share/kitty-tweak-use/option
portageq metadata / installed "$atom-1" USE | grep -w kitty-extra
kitty-source build "$repo/feature.kat" --output-dir "$repo/test-bundle"
test -e "$repo/test-bundle/kitty-source-bundle.json"
printf '%s -kitty-extra\n' "$atom" > "$policy"
if kat --ignore-default-opts --pretend --oneshot "$atom"; then exit 1; fi
grep -Fx enabled /usr/share/kitty-tweak-use/option
kitty-source disable "$atom"
mv "/etc/portage/kitty-modifications/$atom.kat.disabled" "$repo/disabled.kat"
kat --ignore-default-opts --unmerge "$atom" "$dep"
test "$(sha256sum /etc/portage/make.conf)" = "$settings"
