#!/usr/bin/env bash
set -euxo pipefail
scratch=$(mktemp -d /scratch/kitty-generator.XXXXXX)
repo="$scratch/repo"
repo_config=/etc/portage/repos.conf/kitty-ebuild-fixture.conf
test ! -e "$repo_config"
trap 'rm -f -- "$repo_config"' EXIT
mkdir -p "$repo"/{profiles,metadata} "$scratch"/{distfiles,example-1}
mkdir -p /etc/portage/repos.conf
printf '%s\n' kitty-ebuild-fixture > "$repo/profiles/repo_name"
printf '%s\n' app-test > "$repo/profiles/categories"
printf '%s\n' 'masters = gentoo' 'thin-manifests = true' > "$repo/metadata/layout.conf"
printf '[kitty-ebuild-fixture]\nlocation = %s\nauto-sync = no\n' "$repo" > "$repo_config"
cat > "$scratch/example-1/example.c" <<'SOURCE'
#include <stdio.h>
int main(void) { puts("Generated native package"); return 0; }
SOURCE
cat > "$scratch/example-1/Makefile" <<'MAKE'
.RECIPEPREFIX := >
all:
>$(CC) $(CFLAGS) example.c $(LDFLAGS) -o kitty-generated-fixture
install:
>install -Dm755 kitty-generated-fixture "$(DESTDIR)/usr/bin/kitty-generated-fixture"
MAKE
archive="$scratch/distfiles/example-1.tar.gz"
tar -czf "$archive" -C "$scratch" example-1
digest=$(sha256sum "$archive")
cat > "$scratch/spec.toml" <<TOML
atom = "app-test/kitty-generated-fixture"
version = "1"
url = "https://example.invalid/example-1.tar.gz"
sha256 = "${digest%% *}"
license = "MIT"
build_system = "make"
source_directory = "example-1"
TOML
sed "s/${digest%% *}/$(printf '%064d' 0)/" "$scratch/spec.toml" > "$scratch/bad.toml"
if /scratch/kitty-ebuild "$scratch/bad.toml" --distfile "$archive" --repository "$repo"; then
    exit 1
fi
test ! -e "$repo/app-test/kitty-generated-fixture"
/scratch/kitty-ebuild "$scratch/spec.toml" --distfile "$archive" --repository "$repo"
cat "$repo/app-test/kitty-generated-fixture/Manifest"
export FEATURES="-sandbox -usersandbox -userpriv -userfetch -pid-sandbox -network-sandbox -ipc-sandbox -mount-sandbox -news -parallel-install -preserve-libs"
export FETCHCOMMAND=/bin/false RESUMECOMMAND=/bin/false CLEAN_DELAY=0
export DISTDIR="$scratch/distfiles" ACCEPT_KEYWORDS="~amd64"
opts=(--ignore-default-opts --package-moves=n --color=n)
kat "${opts[@]}" --oneshot app-test/kitty-generated-fixture
test "$(kitty-generated-fixture)" = "Generated native package"
kat "${opts[@]}" --unmerge app-test/kitty-generated-fixture
