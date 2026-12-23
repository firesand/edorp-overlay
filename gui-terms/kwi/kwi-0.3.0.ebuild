# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

ECM_TEST="true"
KFMIN=6.29.0
QTMIN=6.11.2
PYTHON_COMPAT=( python3_{13..15} )
inherit ecm kde.org python-any-r1

DESCRIPTION="Modern and fast terminal for KDE Plasma and other desktops"
HOMEPAGE="https://apps.kde.org/kwi/ https://invent.kde.org/utilities/kwi"
SRC_URI="mirror://kde/stable/${PN}/${PV}/${P}.tar.xz"

LICENSE="
	|| ( GPL-2 GPL-3 ) GPL-2+
	|| ( LGPL-2.1 LGPL-3 ) LGPL-2+
	BSD-2 CC-BY-SA-4.0 CC0-1.0 MIT
"
SLOT="0"
KEYWORDS="~amd64"
IUSE="+app +kpart"
REQUIRED_USE="|| ( app kpart )"

# qtbase:= Qt6GuiPrivate
DEPEND="
	>=dev-libs/kirigami-addons-1.11:6
	>=dev-libs/libghostty-vt-1.1.0:=
	>=dev-qt/qtbase-${QTMIN}:6=[concurrent,dbus,gui,network,widgets]
	>=dev-qt/qtdeclarative-${QTMIN}:6
	>=dev-qt/qtsvg-${QTMIN}:6
	>=kde-frameworks/kcolorscheme-${KFMIN}:6
	>=kde-frameworks/kconfig-${KFMIN}:6
	>=kde-frameworks/kcoreaddons-${KFMIN}:6
	>=kde-frameworks/kguiaddons-${KFMIN}:6
	>=kde-frameworks/ki18n-${KFMIN}:6
	>=kde-frameworks/kio-${KFMIN}:6
	>=kde-frameworks/kirigami-${KFMIN}:6
	>=kde-frameworks/knotifications-${KFMIN}:6
	>=kde-frameworks/kpty-${KFMIN}:6
	>=kde-frameworks/kservice-${KFMIN}:6
	>=kde-frameworks/kwindowsystem-${KFMIN}:6
	app? (
		>=dev-libs/kirigami-app-components-1.1:6
		>=kde-frameworks/kdbusaddons-${KFMIN}:6
	)
	kpart? (
		>=dev-qt/qtdeclarative-${QTMIN}:6[widgets]
		>=kde-frameworks/kconfigwidgets-${KFMIN}:6
		>=kde-frameworks/kiconthemes-${KFMIN}:6
		>=kde-frameworks/kparts-${KFMIN}:6
		>=kde-frameworks/kwidgetsaddons-${KFMIN}:6
		>=kde-frameworks/kxmlgui-${KFMIN}:6
	)
"
# QML runtime dependencies, see ecm_find_qmlmodule in CMakeLists.txt
RDEPEND="${DEPEND}
	>=kde-frameworks/qqc2-desktop-style-${KFMIN}:6
	app? ( >=kde-frameworks/kitemmodels-${KFMIN}:6 )
"
BDEPEND="
	>=dev-qt/qtshadertools-${QTMIN}:6
	virtual/pkgconfig
	test? (
		${PYTHON_DEPS}
		sys-apps/dbus
	)
"

PATCHES=( "${FILESDIR}/${P}-configgui-as-needed.patch" )

pkg_setup() {
	use test && python-any-r1_pkg_setup
}

src_configure() {
	local mycmakeargs=(
		-DBUILD_APP=$(usex app)
		-DBUILD_KPART=$(usex kpart)
	)

	if use test; then
		# A session bus without service directories. Otherwise the tests start
		# the host's xdg-desktop-portal, which outlives them and holds their
		# output pipe open until ctest gives up on every one of them.
		cat > "${T}"/test-bus.conf <<-EOF || die
			<!DOCTYPE busconfig PUBLIC "-//freedesktop//DTD D-Bus Bus Configuration 1.0//EN"
			 "http://www.freedesktop.org/standards/dbus/1.0/busconfig.dtd">
			<busconfig>
				<type>session</type>
				<listen>unix:tmpdir=/tmp</listen>
				<auth>EXTERNAL</auth>
				<policy context="default">
					<allow send_destination="*" eavesdrop="true"/>
					<allow eavesdrop="true"/>
					<allow own="*"/>
				</policy>
			</busconfig>
		EOF
		mycmakeargs+=(
			-DDBUS_RUN_SESSION_EXECUTABLE="dbus-run-session;--config-file=${T}/test-bus.conf"
			-DPython3_EXECUTABLE="${PYTHON}"
		)
	fi

	ecm_src_configure
}
