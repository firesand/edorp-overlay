# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit desktop linux-info optfeature shell-completion xdg

# The vendor's install.sh reads this "unified" feed, which publishes one
# static agent-host binary per platform under an immutable versioned name.
# The Google Cloud Storage bucket is the fallback install.sh itself uses.
GROK_FEED="https://x.ai/cli/unified"
GROK_FEED_GCS="https://storage.googleapis.com/grok-build-public-artifacts/cli/unified"

DESCRIPTION="SpaceXAI's Grok Build terminal coding agent (prebuilt unified build)"
HOMEPAGE="
	https://grok.com/product/build
	https://docs.grok.com/build/overview
"
SRC_URI="
	amd64? (
		${GROK_FEED}/agent-host-${PV}-linux-x86_64.zst -> ${P}-amd64.zst
		${GROK_FEED_GCS}/agent-host-${PV}-linux-x86_64.zst -> ${P}-amd64.zst
	)
	arm64? (
		${GROK_FEED}/agent-host-${PV}-linux-aarch64.zst -> ${P}-arm64.zst
		${GROK_FEED_GCS}/agent-host-${PV}-linux-aarch64.zst -> ${P}-arm64.zst
	)
"
S="${WORKDIR}"

# Grok Build 2.0 joins the Apache-2.0 Grok TUI with Cursor's proprietary
# agent runtime (@anysphere/agent-cli-runtime). The combined binary ships
# under SpaceXSI's terms, not under the open-source repository's licence.
LICENSE="all-rights-reserved"
SLOT="0"
KEYWORDS="-* ~amd64 ~arm64"
RESTRICT="bindist mirror strip"

BDEPEND="app-arch/zstd"
# agent-host itself is static-pie, but its first launch unpacks Node, Deno
# and native addons into ~/.grok/runtime that link glibc 2.28, libstdc++,
# libgcc_s and zlib. Portage never sees those files, so list them here.
# GURU's source-built dev-util/grok-build installs the same commands.
RDEPEND="
	!dev-util/grok-build
	virtual/zlib
	elibc_glibc? ( >=sys-libs/glibc-2.28 )
"

QA_PREBUILT="usr/bin/agent-host"

CONFIG_CHECK="~SECURITY_LANDLOCK"
WARNING_SECURITY_LANDLOCK="Grok Build's sandbox profiles need Landlock (Linux 5.13 or later)."

pkg_pretend() {
	use elibc_glibc || die "The runtime Grok Build unpacks needs glibc; upstream does not support musl"
}

src_unpack() {
	# zstd skips symlinked inputs, and DISTDIR holds symlinks: use stdin.
	zstd -q -d < "${DISTDIR}/${P}-${ARCH}.zst" > agent-host || die
	chmod 0755 agent-host || die
}

src_compile() {
	# Each run extracts docs and logs into its home and may look for updates:
	# keep the former in ${T} and switch the latter off.
	local -x HOME="${T}/home" GROK_HOME="${T}/home/.grok" GROK_DISABLE_AUTOUPDATER=1
	local shell
	for shell in bash fish zsh; do
		./agent-host completions ${shell} > grok.${shell} || die
	done
}

src_install() {
	# The vendor's layout: agent-host is the program, and grok and agent are
	# sibling links to it, which it recognises as its own install.
	dobin agent-host
	dosym agent-host /usr/bin/grok
	dosym agent-host /usr/bin/agent

	newbashcomp grok.bash grok
	newfishcomp grok.fish grok.fish
	newzshcomp grok.zsh _grok

	# Upstream ships no desktop entry or icon: this one opens grok in the
	# desktop's default terminal, with a generic terminal icon.
	domenu "${FILESDIR}"/grok-build.desktop

	# requirements.toml is Grok Build's admin layer: it overrides every user
	# config, so the launch-time update check cannot replace this binary.
	insinto /etc/grok
	doins "${FILESDIR}"/requirements.toml
}

pkg_postinst() {
	xdg_pkg_postinst

	elog "Run 'grok' (or 'agent') and sign in with a SpaceXSI account, or set XAI_API_KEY."
	elog "The 'Grok Build CLI' menu entry opens it in a terminal in your home folder;"
	elog "run 'grok' inside a project folder to work on that project instead."
	elog "The first launch unpacks a Node and Deno runtime of about 400 MiB into ~/.grok/runtime."
	elog
	elog "Update Grok Build through Portage. /etc/grok/requirements.toml turns off the"
	elog "update check at launch. A manual 'grok update' only runs where"
	elog "~/.grok/config.toml defines the vendor's unified channel (the vendor's"
	elog "install.sh writes it). It then downloads a separate copy into ~/.grok/bin"
	elog "and tells you to remove /usr/bin/grok; keep the Portage copy instead."
	optfeature "git worktrees, lazy clones and repository context" dev-vcs/git
	optfeature "lazy repository clones with 'grok clone'" sys-fs/fuse:3
	optfeature "kernel-enforced deny lists in custom sandbox profiles" sys-apps/bubblewrap
	optfeature "middle-click (PRIMARY) paste under XWayland" x11-misc/xclip x11-misc/xsel
}
