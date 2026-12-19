# Copyright 2026 Kitty OS contributors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit kernel-build

DESCRIPTION="Kitty kernel for the ThinkPad E14 Gen 3 AMD"
HOMEPAGE="https://www.kernel.org/"
SRC_URI="
	https://cdn.kernel.org/pub/linux/kernel/v$(ver_cut 1).x/linux-${PV}.tar.xz
	https://cdn.kernel.org/pub/linux/kernel/v$(ver_cut 1).x/linux-${PV}.tar.sign
"
S=${WORKDIR}/linux-${PV}
KEYWORDS="~amd64"
IUSE="debug +modules-sign"
BDEPEND="
	app-arch/xz-utils
	app-crypt/gnupg
	dev-libs/xxhash
	dev-util/pahole
	>=sec-keys/openpgp-keys-kernel-20250702
"
PATCHES=(
	"${FILESDIR}/0001-boot-release-marker.patch"
	"${FILESDIR}/0002-kitty-boot-identity.patch"
)

KV_FULL=${PV}
MODULES_SIGN_EPHEMERAL=1

src_unpack() {
	local signing_home=${T}/kernel-signing
	mkdir -m 700 -- "${signing_home}" || die
	gpg --no-options --batch --homedir "${signing_home}" --dearmor \
		--output "${signing_home}/upstream.gpg" \
		"${BROOT}/usr/share/openpgp-keys/kernel.org.asc" || die
	local status
	status=$(
		set -o pipefail
		xz -dc -- "${DISTDIR}/linux-${PV}.tar.xz" |
			gpgv --homedir "${signing_home}" --status-fd 1 \
				--keyring "${signing_home}/upstream.gpg" \
				"${DISTDIR}/linux-${PV}.tar.sign" -
	) || die "Linux archive signature failed"
	grep -Eq '^\[GNUPG:\] VALIDSIG .* 647F28654894E3BD457199BE38DBBDC86092693E$' \
		<<< "${status}" || die "Unexpected Linux release signer"
	unpack "linux-${PV}.tar.xz"
}

src_prepare() {
	default
	cp "${FILESDIR}/thinkpad-${PV}.config" .config || die
	kernel-build_merge_configs
	scripts/config --enable BINFMT_SCRIPT --set-str LOCALVERSION "" --disable LOCALVERSION_AUTO || die
}

src_configure() {
	# An explicitly empty LOCALVERSION also suppresses the SCM "+" marker.
	export LOCALVERSION= KBUILD_BUILD_USER=kitty KBUILD_BUILD_HOST=kernel
	kernel-build_src_configure
	grep -qx CONFIG_BINFMT_SCRIPT=y "${WORKDIR}/modprep/.config" || die "Script-based init requires built-in BINFMT_SCRIPT"
}
