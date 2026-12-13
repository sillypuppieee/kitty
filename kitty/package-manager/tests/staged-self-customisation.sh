#!/usr/bin/env bash
# Package a real parallel KAT installation without replacing the stage engine.
set -euxo pipefail

workspace=$(mktemp -d /scratch/kitty-self.XXXXXX)
repo="$workspace/repo"
conf=/etc/portage/repos.conf/kitty-self.conf
atom=app-test/kitty-kat-self
repository=kitty-self
prefix=/opt/kitty-kat-self
test ! -e "$conf"
trap 'rm -f -- "$conf"' EXIT
mkdir -p "$repo"/{profiles,metadata,"$atom"} /etc/portage/repos.conf
printf '%s\n' "$repository" > "$repo/profiles/repo_name"
printf '%s\n' app-test > "$repo/profiles/categories"
printf '%s\n' 'masters = gentoo' 'thin-manifests = true' > "$repo/metadata/layout.conf"
printf '[%s]\nlocation = %s\nauto-sync = no\n' "$repository" "$repo" > "$conf"
cat > "$repo/$atom/kitty-kat-self-1.ebuild" <<'EBUILD'
EAPI=8
DESCRIPTION="Real KAT parallel installation for self-customisation validation"
SLOT="0"
KEYWORDS="amd64"
S="${WORKDIR}/kat"

src_unpack() {
    mkdir -p "${S}" || die
    cp -a /scratch/source/. "${S}/" || die
}

src_configure() {
    meson setup "${WORKDIR}/build" "${S}" --prefix=/opt/kitty-kat-self -Dcode-only=true || die
}

src_compile() {
    meson compile -C "${WORKDIR}/build" -j2 || die
}

src_install() {
    meson install -C "${WORKDIR}/build" --destdir "${D}" --no-rebuild || die
}
EBUILD
export PATH="/scratch:$PATH"
export FEATURES="-sandbox -usersandbox -userpriv -userfetch -pid-sandbox -network-sandbox -ipc-sandbox -mount-sandbox -news -parallel-install -preserve-libs"
export CLEAN_DELAY=0

if [[ -e "$prefix/bin/kat" ]]; then
    active=/etc/portage/kitty-modifications/app-test/kitty-kat-self.kat
    if [[ -f "$active" ]]; then mv -- "$active" "$workspace/previous.kat"; fi
    test -f /var/db/pkg/app-test/kitty-kat-self-1/CONTENTS
    kat --ignore-default-opts --unmerge "$atom"
fi
kat --ignore-default-opts --oneshot "$atom"
staged_version() {
    local package_lib
    package_lib=$(find "$prefix" -type d -name site-packages -print -quit)
    test -n "$package_lib"
    PYTHONPATH="$package_lib" "$prefix/bin/kat" --version
}
staged_version | grep -Fx 'KAT — Kitty Package Manager'
kitty-source prepare "$atom" --workspace "$workspace/source"
sed -i 's/KAT — Kitty Package Manager/KAT — Kitty Package Manager (self-customised)/g' "$workspace/source/kat/lib/_emerge/kat_identity.py"
kitty-source export "$atom" --version 1 --repository "$repository" \
    --workspace "$workspace/source" --output "$workspace/self.kat"
kitty-source build "$workspace/self.kat" --output-dir "$workspace/binaries"
kitty-source apply "$workspace/binaries" --backup-dir "$workspace/backup" --yes
kitty-source enable "$workspace/self.kat"
kitty-source list | grep -F "$atom"
staged_version | grep -Fx 'KAT — Kitty Package Manager (self-customised)'
/usr/bin/kat --version | grep -Fx 'KAT — Kitty Package Manager'

kitty-recover restore "$workspace/backup" --archive-dir "$workspace/recovery" \
    --source "$workspace/source" --modification "$workspace/self.kat" --yes
staged_version | grep -Fx 'KAT — Kitty Package Manager'
archive=("$workspace/recovery/"*)
test -f "${archive[0]}/modification.kat"
cmp "$workspace/self.kat" "${archive[0]}/active-modification.kat"
test ! -e /etc/portage/kitty-modifications/app-test/kitty-kat-self.kat
grep -F inactive_modification "${archive[0]}/metadata.json"
test -f "${archive[0]}/source/kat/lib/_emerge/kat_identity.py"
kat --ignore-default-opts --unmerge "$atom"
test ! -e "$prefix/bin/kat"
