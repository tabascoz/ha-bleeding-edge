# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

PYTHON_COMPAT=( pypy3_11 python3_{11..14} )
DISTUTILS_USE_PEP517=setuptools
inherit distutils-r1 pypi

DESCRIPTION="API to interact with ESPHome Dashboard"
HOMEPAGE="https://github.com/esphome/dashboard-api https://pypi.org/project/esphome-dashboard-api/"

LICENSE="MIT"
SLOT="0"
KEYWORDS="~amd64 ~arm64"
IUSE="test"
RESTRICT="!test? ( test )"

DOCS="README.md"

# dev-python/orjson is masked in ::gentoo: four CVEs (CVE-2026-111182, -111186,
# -111189, -120506) and no fixed release, since every advisory ends at 3.13.0, the
# newest version upstream has. This package imports orjson directly
# (esphome_dashboard_api/__init__.py) and upstream 1.4.0 still requires it, so the
# substitution is local rather than inherited from upstream: meteorjson is the
# patched Trail of Bits fork and meteorjson-orjson installs a .pth that redirects
# imports of orjson to it. Revert to a plain orjson atom once ::gentoo unmasks it,
# or follow upstream once dashboard-api moves itself (esphome-device-builder 1.28.2
# made exactly that move).
# This note must stay outside the dep strings: a # line inside RDEPEND= or
# BDEPEND= makes portage reject the ebuild with "Invalid atom (#)".
RDEPEND="
	dev-python/aiohttp[${PYTHON_USEDEP}]
	>=dev-python/meteorjson-3.13.0[${PYTHON_USEDEP}]
	>=dev-python/meteorjson-orjson-0.1.0[${PYTHON_USEDEP}]
"

BDEPEND="
	test? (
		>=dev-python/meteorjson-orjson-0.1.0[${PYTHON_USEDEP}]
	)
"

distutils_enable_tests pytest