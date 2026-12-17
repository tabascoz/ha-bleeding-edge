# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

# Upstream builds the Goose desktop client with Electron Forge and publishes the
# Linux result only as a prebuilt .deb/.rpm payload: an Electron/Chromium runtime,
# the goose CLI it spawns, and a bundled node/npx/uvx/jbang launcher set.  So
# nothing here is compiled - the payload's own FHS tree (/usr/lib/goose plus the
# /usr/bin/goose symlink into it) is installed verbatim, and that is what keeps
# upstream's desktop entry (absolute /usr/lib/goose/Goose path), its goose: URI
# handler and the app's own resource lookup (RPATH = $ORIGIN) pointing at one
# place.
#
# Upstream ships two Linux variants that differ only in the inference backend of
# the bundled CLI; the ${vulkan} use flag asks for upstream's -vulkan payload,
# which is the only one needing a Vulkan driver at runtime.
#
# One path needs care: the payload's /usr/bin/goose launcher is the same path
# dev-util/goose claims for the CLI it builds there, so src_install defers that
# launcher when that CLI is installed or is being installed in the same run - the
# two then never collide, and Goose keeps working because its entry points are
# the desktop entry (/usr/lib/goose/Goose) and the CLI it bundles. dev-util/
# goose-bin keeps its CLI at /opt/bin/goose, so it cannot clash at all.

inherit desktop optfeature xdg

DESCRIPTION="Desktop GUI for the Goose AI agent"
HOMEPAGE="https://goose-docs.ai/ https://github.com/aaif-goose/goose"
# Upstream names each payload on its release page after the version and the
# architecture it was built for, and publishes two of them per arch: the
# standard one and a -vulkan one whose bundled CLI runs its inference on a
# Vulkan backend. ${vulkan} selects between the two; the arch conditionals
# pick the payload for the machine being built, so exactly one .deb is
# fetched per install and src_unpack only ever sees that one.
SRC_URI="
	amd64? (
		!vulkan? ( https://github.com/aaif-goose/goose/releases/download/v${PV}/goose_${PV}_amd64.deb )
		vulkan? ( https://github.com/aaif-goose/goose/releases/download/v${PV}/goose_${PV}_amd64-vulkan.deb )
	)
	arm64? (
		!vulkan? ( https://github.com/aaif-goose/goose/releases/download/v${PV}/goose_${PV}_arm64.deb )
		vulkan? ( https://github.com/aaif-goose/goose/releases/download/v${PV}/goose_${PV}_arm64-vulkan.deb )
	)
"

# Nothing is compiled here: the payload arrives as an unpacked FHS tree in the
# work directory, so the source directory portage hands to the src_* phases is
# the work directory itself - the default ${WORKDIR}/${P} is never created by
# src_unpack above, and default_prepare dies on it.
S="${WORKDIR}"

LICENSE="Apache-2.0"
SLOT="0"
KEYWORDS="~amd64 ~arm64"
IUSE="vulkan"
RESTRICT="bindist mirror strip"

# Unpacking the payload needs ar (sys-devel/binutils) and zstd; both are build-
# time only - the installed app is self-contained.
BDEPEND="
	app-arch/zstd
	sys-devel/binutils
"

# The runtime libraries the prebuilt payload needs are the DT_NEEDED entries of
# the two binaries it ships - /usr/lib/goose/Goose is the Electron app,
# /usr/lib/goose/resources/bin/goose is the CLI it spawns - mapped to the Gentoo
# packages carrying those sonames. The app bundles its own libvulkan.so.1,
# libEGL.so, libGLESv2.so, libffmpeg.so and libvk_swiftshader.so and finds them
# through $ORIGIN in its RPATH, so those are not dependencies; libgbm.so.1,
# which it does want, comes from media-libs/mesa built with its gbm feature.
# Both executables want sys-libs/glibc >= 2.28 (the Electron binary alone only
# 2.25) and a libstdc++ exporting GLIBCXX_3.4.29, i.e. sys-devel/gcc-12.
# Three more come from features rather than from those binaries: voice dictation
# records from the microphone, which needs either sound server on top of an ALSA
# backend; the desktop entry upstream bundles, whose URI-handler and move-to-
# trash file dialog are xdg-utils jobs; and the ${vulkan} payload only, which is
# the variant whose bundled CLI runs inference on a Vulkan backend instead of the
# CPU and so wants media-libs/vulkan-loader at runtime. The last entry is not a
# dependency at all. The /usr/bin/goose launcher the payload carries is the same
# path dev-util/goose claims for the CLI it builds there; src_install defers that
# one path so the two trees never collide on it, which is why no dependency here
# names dev-util/goose.
RDEPEND="
	>=app-accessibility/at-spi2-core-2.46.0:2
	>=dev-libs/glib-2.40:2
	dev-libs/expat
	dev-libs/nss
	dev-libs/nspr
	media-libs/alsa-lib
	media-libs/fontconfig
	>=media-libs/freetype-2.8
	media-libs/mesa
	net-print/cups
	>=sys-devel/gcc-12
	>=sys-libs/glibc-2.28
	sys-apps/dbus
	virtual/udev
	x11-libs/cairo
	x11-libs/gdk-pixbuf:2
	>=x11-libs/gtk+-3.11:3[X]
	x11-libs/libX11
	x11-libs/libXcomposite
	x11-libs/libXdamage
	x11-libs/libXext
	x11-libs/libXfixes
	x11-libs/libXrandr
	x11-libs/libxcb
	x11-libs/libxkbcommon
	x11-libs/libdrm
	x11-libs/pango
	|| (
		media-libs/libpulse
		media-video/pipewire
	)
	x11-misc/xdg-utils
	vulkan? ( media-libs/vulkan-loader )
"

# The payload is upstream's prebuilt ELF tree: nothing here is stripped or
# rebuilt, and its bundled .so files are not Gentoo libraries.
QA_PREBUILT="
	usr/lib/goose/*
"

src_unpack() {
	# The arch/variant conditionals in SRC_URI resolve to exactly one payload,
	# and ${A} is what portage actually fetched: asserting on that list is what
	# turns upstream changing its asset shapes, or a package manager resolving
	# the conditionals differently, into a hard failure instead of two payload
	# trees unpacked over each other.
	local -a payloads=( ${A} )
	[[ ${#payloads[@]} -eq 1 ]] \
		|| die "SRC_URI should fetch one .deb payload, it fetched ${#payloads[@]}: ${A}"
	local deb="${payloads[0]}"
	[[ ${deb} == *.deb ]] || die "the fetched ${deb} is not a .deb payload"
	PAYLOAD="${deb}"

	# A .deb is an ar archive whose only interesting member is its data payload,
	# and that payload is already an FHS tree (/usr/bin, /usr/lib/goose,
	# /usr/share/{applications,doc,pixmaps}). Split the archive and unpack that
	# payload only; control.tar and debian-binary are Debian packaging glue
	# Gentoo has no use for.
	( cd "${WORKDIR}" && ar x "${DISTDIR}/${deb}" ) || die "ar failed on ${deb}"
	[[ -f data.tar.zst ]] || die "no data payload in ${deb}"
	( cd "${WORKDIR}" && tar --zstd -xf data.tar.zst -C "${WORKDIR}" ) \
		|| die "failed to unpack the data payload of ${deb}"
	rm -f data.tar.zst control.tar.zst debian-binary
}

src_prepare() {
	default

	[[ -d usr ]] || die "the ${PAYLOAD} payload has no usr/ tree"

	# src_unpack took whatever .deb portage fetched; assert it is the variant
	# the ${vulkan} use flag asked for, so upstream renaming or re-tagging its
	# assets is a build failure rather than the wrong build being installed.
	if use vulkan; then
		[[ ${PAYLOAD} == *-vulkan.deb ]] \
			|| die "${PAYLOAD} is not the -vulkan payload the ${vulkan} flag asked for"
	else
		[[ ${PAYLOAD} != *-vulkan.deb ]] \
			|| die "${PAYLOAD} is the -vulkan payload, not the standard one"
	fi

	# Debian lintian overrides describe the packaging, not the app.
	if [[ -d usr/share/lintian ]]; then
		rm -r usr/share/lintian || die "removing lintian overrides failed"
	else
		ewarn "no lintian overrides in the ${PAYLOAD} payload; nothing to drop"
	fi

	# 46 MB of Chromium UI translations for 55 languages ship in the payload.
	# Keep the two English bundles the app falls back to and let the desktop
	# environment supply the user's own language, which is what Gentoo's
	# localisation policy expects of a prebuilt binary nobody reconfigures
	# at install time.
	if [[ -d usr/lib/goose/locales ]]; then
		( cd usr/lib/goose/locales \
			&& find . -maxdepth 1 -name '[a-z][a-z]*.pak' \
				! -name 'en-GB.pak' ! -name 'en-US.pak' -delete ) \
			|| die "pruning the Chromium locale bundles failed"
	else
		ewarn "no locales directory in the ${PAYLOAD} payload; nothing to prune"
	fi

	# The app spawns what it bundles for itself; a payload that cannot do that
	# is not worth installing.
	[[ -x usr/lib/goose/Goose ]] \
		|| die "usr/lib/goose/Goose is not executable in the ${PAYLOAD} payload"
	[[ -x usr/lib/goose/resources/bin/goose ]] \
		|| die "the bundled goose CLI is not executable in the ${PAYLOAD} payload"
}

src_install() {
	# Install upstream's tree untouched: that keeps the /usr/bin/goose symlink
	# (a relative link into /usr/lib/goose), the desktop entry with its absolute
	# Exec path and its x-scheme-handler/goose MIME type, and the app's own
	# $ORIGIN resource lookup all pointing at one place. It runs first for a
	# reason that matters: mv cannot merge a directory into a non-empty one, so
	# any helper below that creates ${ED}/usr - newicon does, under
	# ${ED}/usr/share - has to come after this move rather than before it.

	# Upstream's /usr/bin holds only its launcher symlink, which is what makes the
	# whole directory the unit to drop here: with dev-util/goose installed, or
	# being installed in this same run (has_version -r is the test firefox-bin
	# uses for its apulse wrapper), keep that CLI and install no launcher of
	# ours. The app never reaches that path: its desktop entry runs
	# /usr/lib/goose/Goose and the CLI it spawns is the bundled one.
	if has_version -r dev-util/goose; then
		rm -r usr/bin || die "removing the launcher upstream ships failed"
		ewarn "dev-util/goose is installed, so its /usr/bin/goose is kept and this"
		ewarn "package installs no launcher of its own. Goose itself is unaffected:"
		ewarn "the desktop entry runs ${EPREFIX}/usr/lib/goose/Goose, and the CLI"
		ewarn "the app spawns is the one it bundles at ${EPREFIX}/usr/lib/goose/"
		ewarn "resources/bin/goose."
	fi

	mv usr "${ED}" || die "installing the ${PAYLOAD} payload failed"

	# DEs resolve an application icon through hicolor using the Exec basename
	# (Goose); upstream only ships a /usr/share/pixmaps pixmap for it, so
	# install a copy under the name that lookup uses. The payload is already in
	# ${ED} by now, so its installed path is the source to name here.
	[ -f "${ED}/usr/share/pixmaps/goose.png" ] \
		|| die "the ${PAYLOAD} payload ships no pixmap to name after the icon"
	newicon -s 1024 "${ED}/usr/share/pixmaps/goose.png" Goose.png

	# Electron's unprivileged renderers need a setuid sandbox helper. The payload
	# carries it with the setuid bit already set; restating it here is what turns
	# a mode-drifting upstream asset into a hard failure instead of a silently
	# broken sandbox.
	fowners root:root usr/lib/goose/chrome-sandbox \
		|| die "chrome-sandbox is not owned by root in the ${PAYLOAD} payload"
	fperms 4755 usr/lib/goose/chrome-sandbox \
		|| die "chrome-sandbox is not the setuid helper upstream shipped"
}

pkg_postinst() {
	xdg_pkg_postinst

	elog "Goose is the desktop front end for the agent: it spawns the goose CLI"
	elog "it bundles at /usr/lib/goose/resources/bin/goose over an ACP server, so"
	elog "no separate CLI package is needed to use it. Start it from a desktop"
	elog "entry, or from a terminal with '${EPREFIX}/usr/lib/goose/Goose'; provider"
	elog "and model are picked on first run, or ahead of it with"
	elog "'${EPREFIX}/usr/lib/goose/resources/bin/goose configure', which is the CLI"
	elog "this payload bundles. Upstream's launcher at /usr/bin/goose is installed"
	elog "only when no other package claims that path (see above)."
	ewarn "This is upstream's prebuilt payload: it needs sys-libs/glibc >= 2.28"
	ewarn "and a libstdc++ from sys-devel/gcc-12 or newer. The ${vulkan} use"
	ewarn "flag selects upstream's Vulkan-backed build, which additionally needs"
	ewarn "media-libs/vulkan-loader and a Vulkan-capable GPU at runtime."

	# Upstream's own desktop entry claims the goose: URI handler; optfeature only
	# covers what the file dialog reaches outside the payload.
	optfeature "moving files to the trash from the app's file dialog" \
		gnome-base/gvfs
}
