# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

PYTHON_COMPAT=( python3_{12..15} )
DISTUTILS_USE_PEP517=setuptools
PYPI_PN="pyEmby"
inherit distutils-r1 pypi

DESCRIPTION="Python asyncio interface for the Emby Media Server API - live session tracking over websockets and playback control."
HOMEPAGE="https://github.com/mezz64/pyemby https://pypi.org/project/pyEmby/"

LICENSE="MIT"
SLOT="0"
KEYWORDS="amd64 arm arm64 x86"
IUSE="test"
RESTRICT="!test? ( test )"

DOCS="README.md"

RDEPEND=">=dev-python/aiohttp-3.0[${PYTHON_USEDEP}]"

distutils_enable_tests pytest