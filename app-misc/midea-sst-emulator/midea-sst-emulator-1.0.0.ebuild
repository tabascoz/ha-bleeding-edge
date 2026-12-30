# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

PYTHON_COMPAT=( python3_{12..14} )
inherit python-single-r1 systemd

DESCRIPTION="Local emulator for the Midea SST cloud phone-home protocol"
HOMEPAGE="https://github.com/tabascoz/midea-sst-emulator"
SRC_URI="https://github.com/tabascoz/midea-sst-emulator/archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz"

LICENSE="MIT"
SLOT="0"
KEYWORDS="~amd64 ~arm64"
IUSE="+systemd"
REQUIRED_USE="${PYTHON_REQUIRED_USE}"

RDEPEND="
	${PYTHON_DEPS}
	systemd? ( sys-apps/systemd )
"
DEPEND="${RDEPEND}"

S="${WORKDIR}/midea-sst-emulator-${PV}"

APP_DIR="/usr/share/midea-sst-emulator"
CFG_DIR="/var/lib/midea-sst-emulator"

src_install() {
	# ---------------------------------------------------------------
	# 1. Install the emulator script and relay tool
	# ---------------------------------------------------------------
	insinto "${APP_DIR}"
	doins sst_emulator.py relay_capture.py

	# ---------------------------------------------------------------
	# 2. State directory (captures live here, persist across upgrades)
	# ---------------------------------------------------------------
	keepdir "${CFG_DIR}"
	keepdir "${CFG_DIR}/captures"

	# ---------------------------------------------------------------
	# 3. Wrapper script
	# ---------------------------------------------------------------
	exeinto /usr/bin
	newexe - midea-sst-emulator <<-'EOF'
		#!/bin/sh
		cd /var/lib/midea-sst-emulator || exit 1
		exec python3 /usr/share/midea-sst-emulator/sst_emulator.py "$@"
	EOF

	# ---------------------------------------------------------------
	# 4. systemd unit (gated by USE=systemd)
	# ---------------------------------------------------------------
	if use systemd; then
		systemd_dounit "${FILESDIR}/midea-sst-emulator.service"
	fi

	dodoc README.md research_notes.md
}

pkg_postinst() {
	elog ""
	elog "midea-sst-emulator has been installed."
	elog ""
	elog "Script:    /usr/share/midea-sst-emulator/sst_emulator.py"
	elog "State dir: ${CFG_DIR}/captures/"
	elog ""
	elog "To get started:"
	elog "  1. systemctl enable --now midea-sst-emulator"
	elog "  2. Add a DNS override on your router:"
	elog "       module.appsmb.com -> <this server's IP>"
	elog "  3. (Optional) Block AC dongle IPs from WAN to force local-only."
	elog ""
	elog "The emulator captures each device's cloud response on first"
	elog "connection, then replays it forever. After all devices have"
	elog "been captured once, no internet is needed."
	elog ""
	ewarn "Port 443 requires root or CAP_NET_BIND_SERVICE."
	ewarn "The systemd unit runs as root for this reason."
}