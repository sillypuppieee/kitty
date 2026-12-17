# Copyright 2026 Kitty contributors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

PYTHON_COMPAT=( python3_{12..15} )
PYTHON_REQ_USE='sqlite'
inherit python-single-r1

DESCRIPTION="Kitty source, recovery, comparison and configuration tools"
HOMEPAGE="https://wiki.gentoo.org/wiki/Project:Portage"
SRC_URI="https://example.invalid/${P}.tar.gz"
KEYWORDS="~amd64"
LICENSE="GPL-2 all-rights-reserved"
SLOT="0"
RESTRICT="fetch"
REQUIRED_USE="${PYTHON_REQUIRED_USE}"
RDEPEND="
	${PYTHON_DEPS}
	dev-vcs/git
	$(python_gen_cond_dep 'sys-apps/portage[${PYTHON_USEDEP}]')
	sys-apps/util-linux
"

pkg_nofetch() {
	einfo "Generate ${A} from the Kitty project with scripts/build/kitty-tools-distfile."
	einfo "Place the verified archive in ${DISTDIR}."
}

src_install() {
	dobin kitty/config/kitty-config kitty/diff/kitty-diff \
		kitty/recovery/kitty-recover kitty/source/kitty-ebuild kitty/source/kitty-source \
		kitty/package-manager/kitty-benchmarks kitty/package-manager/kitty-transaction
	newbin scripts/portage-to-cat.sh kitty-migrate
	python_fix_shebang "${ED}/usr/bin"

	insinto /usr/share/kitty
	doins branding/kitty-mascot.txt
	insinto /etc/fastfetch
	newins branding/fastfetch.jsonc config.jsonc

	dodoc docs/development/KAT-FORMAT.md docs/development/GENTOO-MIGRATION.md
}
