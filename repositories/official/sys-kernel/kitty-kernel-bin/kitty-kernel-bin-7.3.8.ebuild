# Copyright 2026 Kitty contributors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit kernel-install

DESCRIPTION="Prebuilt Kitty kernel for the ThinkPad E14 Gen 3 AMD"
HOMEPAGE="https://www.kernel.org/"
KITTY_VARIANT=574ab6169f36684d068e
KITTY_DIST="kitty-thinkpad-${PV}-${KITTY_VARIANT}"
SRC_URI="
	https://example.invalid/${KITTY_DIST}-image.tar.gz
	https://example.invalid/${KITTY_DIST}-modules.tar.gz
	https://example.invalid/${KITTY_DIST}-manifest.json
	devel? ( https://example.invalid/${KITTY_DIST}-module-devel.tar.gz )
"
S="${WORKDIR}"
KEYWORDS="~amd64"
KV_FULL=${PV}
IUSE="devel manual-boot"
REQUIRED_USE+=" manual-boot? ( !devel !initramfs )"
RESTRICT+=" fetch strip"
QA_PREBUILT="*"
BDEPEND="app-arch/gzip"
# The source and binary variants install the same numerical module ABI.
RDEPEND="
	!!sys-kernel/kitty-kernel:${PV}
	devel? (
		dev-libs/openssl:0/4
		=sys-libs/binutils-libs-2.47[-multitarget]
		dev-libs/xxhash
		dev-util/pahole
	)
"
PDEPEND="devel? ( ~virtual/dist-kernel-${PV} )"

pkg_nofetch() {
	einfo "Use scripts/build/kitty-kernel-distfiles to populate ${DISTDIR} from the verified release."
}

src_unpack() {
	local kind
	local kinds=( image modules )
	use devel && kinds+=( module-devel )
	for kind in "${kinds[@]}"; do
		mkdir "${WORKDIR}/${kind}" || die
		cd "${WORKDIR}/${kind}" || die
		unpack "${KITTY_DIST}-${kind}.tar.gz"
	done
}

src_test() {
	kernel-install_test "${KV_FULL}" \
		"${WORKDIR}/image/vmlinuz-${PV}" \
		"${WORKDIR}/modules/lib/modules/${PV}" \
		"${WORKDIR}/image/config-${PV}"
}

src_install() {
	local kernel_dir="/usr/src/linux-${KV_FULL}"
	local image_path
	image_path=$(dist-kernel_get_image_path)
	# Move the large, already signed module set without stripping or rebuilding.
	mv "${WORKDIR}/modules/lib" "${ED}/" || die
	rm "${ED}/lib/modules/${KV_FULL}/build" || die
	if use devel; then
		mv "${WORKDIR}/module-devel/usr" "${ED}/" || die
		[[ $(<"${ED}${kernel_dir}/include/config/kernel.release") == "${KV_FULL}" ]] || die "Mismatched module ABI"
		dosym "../../..${kernel_dir}" "/lib/modules/${KV_FULL}/build"
		dosym "../../..${kernel_dir}" "/lib/modules/${KV_FULL}/source"
	else
		insinto "${kernel_dir}/include/config"
		newins - kernel.release <<< "${KV_FULL}"
	fi
	dodir "${kernel_dir}/${image_path%/*}"
	insinto "${kernel_dir}"
	newins "${WORKDIR}/image/config-${PV}" .config
	newins "${WORKDIR}/image/System.map-${PV}" System.map
	insinto "${kernel_dir}/${image_path%/*}"
	newins "${WORKDIR}/image/vmlinuz-${PV}" "${image_path##*/}"
	printf '%s\n' "${CATEGORY}/${PF}:${SLOT}" > "${ED}${kernel_dir}/dist-kernel" || die

	dosym "../../..${kernel_dir}/.config" "/lib/modules/${KV_FULL}/config"
	dosym "../../..${kernel_dir}/System.map" "/lib/modules/${KV_FULL}/System.map"
	dosym "../../..${kernel_dir}/${image_path}" "/lib/modules/${KV_FULL}/vmlinuz"

	insinto "/usr/share/kitty/kernel/${KV_FULL}"
	newins "${DISTDIR}/${KITTY_DIST}-manifest.json" manifest.json
	dodoc "${WORKDIR}/image/COPYING" "${WORKDIR}/image/thinkpad-e14-gen3-dracut.conf"
	dodoc -r "${WORKDIR}/image/LICENSES"
}

pkg_postinst() {
	if use manual-boot; then
		einfo "Boot deployment is managed separately by the Kitty migration."
	elif use devel; then
		kernel-install_pkg_postinst
	else
		dist-kernel_compressed_module_cleanup "${EROOT}/lib/modules/${KV_FULL}"
		kernel-install_install_all "${KV_FULL}"
	fi
}
