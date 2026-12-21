# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DESCRIPTION="Tools to convert wireless packet captures to hash formats"
HOMEPAGE="https://github.com/ZerBea/hcxtools"
SRC_URI="https://github.com/ZerBea/hcxtools/releases/download/${PV}/${P}.tar.gz"

LICENSE="MIT"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	>=dev-libs/openssl-3.0.0:=
	net-misc/curl[ssl]
	virtual/zlib:=
"
DEPEND="${RDEPEND}"
BDEPEND="virtual/pkgconfig"

src_install() {
	emake DESTDIR="${D}" PREFIX="${EPREFIX}/usr" install
	doman man/hcxtools.1
	dodoc README.md changelog
}

pkg_postinst() {
	elog "Since 8.1.0 hcxpcapngtool emits WPA*03/WPA*04 lines for 802.11r"
	elog "WPA-FT-PSK captures, including key version 2, and allows EAPOL frames up"
	elog "to 512 bytes; cracking those lines requires >=app-crypt/hashcat-8.1.0."
	elog "Standard WPA*01/WPA*02 captures remain compatible with hashcat-7.1.2."
	elog
	elog "8.1.0 moved the profile directory from ~/.hcxtools to"
	elog "~/.local/share/hcxtools; move an existing one by hand."
	elog "whoismac was removed: use hcxhashtool --show-vendor=<MAC> instead."
}
