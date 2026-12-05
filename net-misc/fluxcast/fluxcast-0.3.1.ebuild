EAPI=8

DISTUTILS_USE_PEP517=hatchling
PYTHON_COMPAT=( python3_{10..14} )

inherit desktop distutils-r1 xdg

PATCHES=(
	"${FILESDIR}/fluxcast-0.3.0-portable-fixes.patch"
)

DESCRIPTION="Stream your Linux desktop to a Smart TV via Miracast/WFD, DLNA, or Chromecast"
HOMEPAGE="https://github.com/IlyaP358/fluxcast https://pypi.org/project/fluxcast/"
SRC_URI="https://github.com/IlyaP358/fluxcast/archive/refs/tags/v${PV}.tar.gz -> ${P}.gh.tar.gz"

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"

# Since 0.2.2 the doctor's dnsmasq row is a hard gate on the WFD path
# (diagnostics.py: wfd_candidate = network_hw_ok and media_ok and dnsmasq_ok),
# so without the binary in PATH every Miracast cast aborts before it starts.
RDEPEND="
	dev-libs/libayatana-appindicator
	dev-libs/glib
	dev-python/dbus-next[${PYTHON_USEDEP}]
	dev-python/pillow[${PYTHON_USEDEP}]
	dev-python/pychromecast[${PYTHON_USEDEP}]
	dev-python/pygobject[${PYTHON_USEDEP}]
	dev-python/pystray[${PYTHON_USEDEP}]
	dev-python/python-dateutil[${PYTHON_USEDEP}]
	dev-python/upnpclient[${PYTHON_USEDEP}]
	gui-apps/wf-recorder
	media-libs/gst-plugins-bad
	media-libs/gst-plugins-base
	media-libs/gst-plugins-good
	media-libs/gstreamer
	media-libs/libpulse
	media-plugins/gst-plugins-hls
	media-plugins/gst-plugins-libav
	media-plugins/gst-plugins-pulse
	media-plugins/gst-plugins-x264
	media-video/ffmpeg[x264]
	media-video/pipewire[gstreamer]
	net-dns/dnsmasq[dhcp]
	net-misc/networkmanager[tools,wifi]
	net-wireless/iw
	net-wireless/wpa_supplicant[dbus,p2p,wps]
	sys-apps/xdg-desktop-portal
	x11-apps/xrandr
	x11-libs/libnotify
"

src_prepare() {
	distutils-r1_src_prepare

	# The release tag leaves the version for the build to fill in (PyPI's
	# sdist carries it): without this the app reports "unknown" and the
	# installed metadata says 0.1.5, the tag's stale pyproject version.
	sed -i -e "s/^__installed_version__ = \"dev\"$/__installed_version__ = \"${PV}\"/" \
		src/version.py || die
	sed -i -e "s/^version = \"[^\"]*\"$/version = \"${PV}\"/" pyproject.toml || die
	grep -qx "__installed_version__ = \"${PV}\"" src/version.py ||
		die "src/version.py no longer has the line to rewrite"
	grep -qx "version = \"${PV}\"" pyproject.toml ||
		die "pyproject.toml no longer has a top-level version line"
}

src_install() {
	distutils-r1_src_install

	domenu meta/fluxcast.desktop
	newicon -s 512 src/assets/flcast_logo_512x512.png fluxcast.png

	insinto /usr/share/dbus-1/system.d
	doins meta/zz-dev.fluxcast.wpa-supplicant.conf
}
