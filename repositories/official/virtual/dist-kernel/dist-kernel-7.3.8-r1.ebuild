# Copyright 2021-2026 Gentoo Authors
# Copyright 2026 Kitty contributors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DESCRIPTION="Virtual to depend on a distribution kernel with module development support"
SLOT="0/${PV}"
KEYWORDS="~amd64"

RDEPEND="
	|| (
		~sys-kernel/kitty-kernel-${PV}
		~sys-kernel/kitty-kernel-bin-${PV}[devel]
		~sys-kernel/gentoo-kernel-bin-${PV}
		~sys-kernel/gentoo-kernel-${PV}
		~sys-kernel/vanilla-kernel-${PV%_p*}
		~sys-kernel/gentoo-kernel-modprep-${PV}
	)
"
