#!/usr/bin/env bash
set -euxo pipefail
scratch=$(mktemp -d /scratch/provider-test.XXXXXX)
catalog=/etc/portage/kitty-providers.toml
test ! -e "$catalog"
trap 'rm -f -- "$catalog"' EXIT
printf '%s\n' '{"version":5,"type":"multiinfo","results":[{"Name":"kitty-external-fixture","Version":"1.0-1"}]}' > "$scratch/aur.json"
digest=$(sha256sum "$scratch/aur.json")
cat > "$catalog" <<TOML
[aur]
index = "$scratch/aur.json"
sha256 = "${digest%% *}"

[upstream.kitty-external-fixture]
version = "1.0"
url = "https://example.invalid/kitty-fixture-1.0.tar.gz"
sha256 = "0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef"
TOML
exec 3>"$scratch/events.jsonl"
if KITTY_EVENT_FD=3 kat --ignore-default-opts --package-moves=n --pretend app-test/kitty-external-fixture; then
    echo 'An external metadata candidate must never become a native package plan' >&2
    exit 1
fi
grep -F '"provider":"aur","package":"kitty-external-fixture"' "$scratch/events.jsonl"
grep -F '"provider":"upstream","package":"kitty-external-fixture"' "$scratch/events.jsonl"
printf '\n' >> "$scratch/aur.json"
exec 3>"$scratch/rejected.jsonl"
if KITTY_EVENT_FD=3 kat --ignore-default-opts --package-moves=n --pretend app-test/kitty-external-fixture; then
    exit 1
fi
grep -F '"provider":"aur","reason":"provider metadata SHA-256 mismatch"' "$scratch/rejected.jsonl"
! grep -F '"event":"external_package_candidate".*"provider":"aur"' "$scratch/rejected.jsonl"
if portageq has_version / app-test/kitty-external-fixture; then
    exit 1
fi
