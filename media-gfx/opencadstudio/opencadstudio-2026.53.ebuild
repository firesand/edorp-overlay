# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

# The release build needs the 1.92 that iced (git dependency) declares, but
# serial_test 4 declares 1.93.1. It is only a dev-dependency, yet cargo vendor
# copies it and the cargo QA check reads every vendored Cargo.toml. Nothing
# in the LISP plugin's own lockfile declares more than 1.92.
RUST_MIN_VER="1.93.1"

inherit cargo desktop git-r3 optfeature xdg

DESCRIPTION="A CAD application built with Rust — 2D/3D drawing, DWG/DXF support"
HOMEPAGE="https://github.com/HakanSeven12/OpenCADStudio"

EGIT_REPO_URI="https://github.com/HakanSeven12/OpenCADStudio.git"
if [[ ${PV} != *9999* ]]; then
	EGIT_COMMIT="v${PV}"
	KEYWORDS="~amd64"
fi

LICENSE="GPL-3+"
# Dependent crate licenses
LICENSE+="
	0BSD Apache-2.0 Apache-2.0-with-LLVM-exceptions BlueOak-1.0.0
	Boost-1.0 BSD BSD-2 CC0-1.0 CDLA-Permissive-2.0 GPL-3 IJG ISC
	LGPL-2.1+ LGPL-3+ MIT MIT-0 MPL-2.0 OFL-1.1 Unicode-3.0 Unlicense
	UoI-NCSA ZLIB
"
# GPL-3 is upstream's own crates/ocs_plugin_api (GPL-3.0-only), which the
# application always links. The OpenCAD LISP & IDE plugin has the same
# licence, and its lockfile adds none that is not listed above.

SLOT="0"
# On by default: every bundle upstream publishes since 2026.49 carries the
# plugin, so without it the package is short of upstream's own feature set
IUSE="+lisp"

BDEPEND="
	virtual/pkgconfig
"
DEPEND="
	dev-libs/wayland
	media-libs/libglvnd
	x11-libs/libX11
	x11-libs/libXcursor
	x11-libs/libXi
	x11-libs/libXrandr
	x11-libs/libxcb
	x11-libs/libxkbcommon[X]
"
RDEPEND="
	${DEPEND}
	media-libs/vulkan-loader
"

# Upstream's release profile (strip = true) pre-strips the binary, which
# USE=lisp installs in a private directory instead of /usr/bin
QA_PRESTRIPPED="
	usr/bin/OpenCADStudio
	usr/lib[^/]*/opencadstudio/OpenCADStudio
"

# Upstream's first-party plugin: a separate Cargo workspace with its own
# lockfile that depends on ../../crates/ocs_plugin_api by path
OCS_LISP_DIR="plugins/opencad-lisp-and-ide"
OCS_LISP_VENDOR="${ECARGO_HOME}/gentoo-lisp"

src_unpack() {
	git-r3_src_unpack

	# cargo_live_src_unpack is restricted to 9999 ebuilds, so replicate it
	# here: fetch all dependencies (crates.io + git) into a shared registry
	# and vendor them for the offline build done by the cargo eclass.
	mkdir -p "${ECARGO_VENDOR}" "${ECARGO_HOME}" || die

	local registry_dir="${ECARGO_REGISTRY_DIR:-${PORTAGE_ACTUAL_DISTDIR:-${DISTDIR}}/cargo-registry}"
	addwrite "${registry_dir}"
	mkdir -p "${registry_dir}" || die

	# This export must stay in the global scope so that portage carries it
	# into later phases via the saved environment; src_compile runs with no
	# network access and depends on the offline config in ${ECARGO_HOME}.
	export CARGO_HOME="${registry_dir}"
	pushd "${S}" > /dev/null || die
	"${CARGO}" fetch --locked || die
	"${CARGO}" vendor --locked "${ECARGO_VENDOR}" || die
	if use lisp; then
		# The plugin's lockfile gets a vendor directory of its own. The two
		# lockfiles are kept apart upstream: in 2026.51 the plugin pinned
		# iced-rs/winit where the application pinned a fork of it, and one
		# directory cannot hold the same version of a crate (dpi, winit)
		# from two sources: "cargo vendor -s" refuses. They agree again in
		# 2026.52, but nothing keeps them in step.
		"${CARGO}" fetch --locked --manifest-path "${OCS_LISP_DIR}/Cargo.toml" || die
		"${CARGO}" vendor --locked --manifest-path "${OCS_LISP_DIR}/Cargo.toml" \
			"${OCS_LISP_VENDOR}" || die
	fi
	popd > /dev/null || die
	unset CARGO_HOME

	# cargo vendor copies the crate sources, but the git checkouts of the
	# git dependencies must stay reachable from the offline CARGO_HOME.
	if [[ -d ${registry_dir}/git && ! -L ${ECARGO_HOME}/git ]]; then
		ln -s "${registry_dir}/git" "${ECARGO_HOME}/git" || die
	fi

	cargo_gen_config

	if use lisp; then
		# cargo reads .cargo/config.toml from the current directory upwards
		# before the one in ${CARGO_HOME}, so the builds that src_compile
		# starts inside the plugin directory take their crates from the
		# plugin's own vendor directory. Append: upstream ships this file
		# since 2026.53.
		mkdir -p "${S}/${OCS_LISP_DIR}/.cargo" || die
		cat >> "${S}/${OCS_LISP_DIR}/.cargo/config.toml" <<-EOF || die

			[source.gentoo]
			directory = "${OCS_LISP_VENDOR}"
		EOF
	fi
}

src_compile() {
	# --locked: as in upstream's own release build; the lockfile pins the git
	# dependencies to the revisions that src_unpack fetched.
	# --bin: 2026.37 added src/bin/ocs_launcher.rs, a macOS-only helper that
	# compiles to an empty main() everywhere else and is not installed.
	cargo_src_compile --locked --bin OpenCADStudio

	if use lisp; then
		# The two steps of upstream's tools/stage-bundled.sh: the library
		# first and without the GUI feature, so that it does not link iced,
		# then the OCIDE editor. The $ORIGIN rpath that script adds is left
		# out, neither object loads a library from its own directory.
		pushd "${OCS_LISP_DIR}" > /dev/null || die
		cargo_src_compile --locked --lib
		cargo_src_compile --locked --bin opencad_lisp_ide --features ide-gui
		popd > /dev/null || die
	fi
}

src_install() {
	# Not cargo_src_install: the build script of ifc-lite-processing watches
	# ../core/src and other sibling directories of its upstream repository,
	# which do not exist beside the vendored crate, so cargo takes the crate
	# for changed on every run. A "cargo install" after src_compile would
	# compile it and everything that depends on it a second time.
	local bin="$(cargo_target_dir)/OpenCADStudio"

	if use lisp; then
		# The application looks for bundled plugins in "plugins" beside its
		# own executable (bundled_plugins_dir() in src/app/plugin/external.rs).
		# It finds that through /proc/self/exe, which resolves symlinks, so
		# the real binary moves to a private directory and /usr/bin keeps a
		# link to it.
		local appdir="/usr/$(get_libdir)/${PN}"
		local plugindir="${appdir}/plugins/opencad.lisp_and_ide"
		local lisp_out="${OCS_LISP_DIR}/$(cargo_target_dir)"

		exeinto "${appdir}"
		doexe "${bin}"
		dosym -r "${appdir}/OpenCADStudio" /usr/bin/OpenCADStudio

		# The layout tools/stage-bundled.sh stages. plugin.toml goes in as
		# it is: the rustc_version/acadrust_source match is only required
		# of plugin API 4 to 13, and the plugin declares API 108 as of 2026.53.
		exeinto "${plugindir}"
		newexe "${lisp_out}/libopencad_lisp.so" opencad.lisp_and_ide.so
		doexe "${lisp_out}/opencad_lisp_ide"
		insinto "${plugindir}"
		doins "${OCS_LISP_DIR}/plugin.toml"
		doins -r "${OCS_LISP_DIR}/tutorials"
	else
		dobin "${bin}"
	fi

	dodoc README.md THIRD_PARTY.md

	# Upstream's metainfo references this desktop file id
	newmenu packaging/OpenCADStudio.desktop io.github.HakanSeven12.OpenCadStudio.desktop
	insinto /usr/share/metainfo
	doins packaging/io.github.HakanSeven12.OpenCadStudio.metainfo.xml
	newicon -s scalable assets/logo.svg io.github.HakanSeven12.OpenCadStudio.svg
	insinto /usr/share/icons/hicolor/scalable/mimetypes
	doins assets/mimetypes/image-vnd.dwg.svg assets/mimetypes/image-vnd.dxf.svg
}

pkg_postinst() {
	xdg_pkg_postinst

	optfeature "system spell-checking in text audit" "app-text/hunspell app-dicts/myspell-en"
}
