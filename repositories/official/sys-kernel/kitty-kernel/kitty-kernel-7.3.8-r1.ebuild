# Copyright 2026 Kitty OS contributors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit kernel-build

DESCRIPTION="Kitty OS downstream Linux distribution kernel"
HOMEPAGE="https://www.kernel.org/"
SRC_URI="
	https://cdn.kernel.org/pub/linux/kernel/v$(ver_cut 1).x/linux-${PV}.tar.xz
	https://cdn.kernel.org/pub/linux/kernel/v$(ver_cut 1).x/linux-${PV}.tar.sign
"
S=${WORKDIR}/linux-${PV}
KEYWORDS="~amd64"
BDEPEND="
	app-arch/xz-utils
	app-crypt/gnupg
	sec-keys/openpgp-keys-kernel
"
PATCHES=( "${FILESDIR}/0001-boot-release-marker.patch" )

src_unpack() {
	local signing_home=${T}/kernel-signing
	mkdir -m 700 -- "${signing_home}" || die
	local status
	status=$(
		set -o pipefail
		xz -dc -- "${DISTDIR}/linux-${PV}.tar.xz" |
			gpgv --homedir "${signing_home}" --status-fd 1 \
				--keyring "${BROOT}/usr/share/openpgp-keys/kernel.org.asc" \
				"${DISTDIR}/linux-${PV}.tar.sign" -
	) || die "Linux archive signature failed"
	grep -Eq '^\[GNUPG:\] VALIDSIG .* 647F28654894E3BD457199BE38DBBDC86092693E$' \
		<<< "${status}" || die "Unexpected Linux release signer"
	unpack "linux-${PV}.tar.xz"
}

src_prepare() {
	default
	emake ARCH=x86_64 defconfig
	scripts/config --set-str LOCALVERSION "-kitty.${PR#r}" \
		--disable LOCALVERSION_AUTO --enable KITTY_BOOT_DIAGNOSTICS || die
}
