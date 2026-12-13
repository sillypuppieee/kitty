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

src_install() {
    insinto "/usr/share/$PN"
    printf '%s\n' 'Kitty transaction fixture' > "$T/marker"
    doins "$T/marker"
}
EBUILD
export FEATURES="-sandbox -usersandbox -userpriv -pid-sandbox -network-sandbox -ipc-sandbox -mount-sandbox -news -parallel-install -preserve-libs"
export CLEAN_DELAY=0
export FETCHCOMMAND=/bin/false RESUMECOMMAND=/bin/false
options=(--kitty-progress=verbose --color=n --ignore-default-opts --package-moves=n)
atom="app-test/$name"
marker="/usr/share/$name/marker"
if [[ "${1:-}" == cleanup ]]; then
    emerge "${options[@]}" --unmerge "$atom"
    test ! -e "$marker"
    exit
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
        KITTY_EVENT_FD=3 emerge "${options[@]}" --oneshot "$atom"
        grep -Fx 'Kitty transaction fixture' "$marker"
        emerge "${options[@]}" --unmerge "${packages[@]}"

        exec 3>/scratch/package-prompt-decline.jsonl
        KITTY_EVENT_FD=3 emerge "${options[@]}" --oneshot "$atom"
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
KITTY_EVENT_FD=3 emerge "${options[@]}" --pretend --oneshot "$atom"
test ! -e "$marker"

exec 3>"/scratch/$name-install.jsonl"
KITTY_EVENT_FD=3 emerge "${options[@]}" --oneshot "$atom"
grep -Fx 'Kitty transaction fixture' "$marker"
portageq has_version / "$atom"

exec 3>"/scratch/$name-unmerge.jsonl"
KITTY_EVENT_FD=3 emerge "${options[@]}" --unmerge "$atom"
test ! -e "$marker"
if portageq has_version / "$atom"; then
    echo 'Fixture still present in staged package database' >&2
    exit 1
fi
