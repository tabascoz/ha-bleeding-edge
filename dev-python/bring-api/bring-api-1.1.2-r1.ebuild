# Copyright 1999-2026 Gentoo Authors
# dev-python/orjson -> dev-python/meteorjson (+ meteorjson-orjson import shim):
# owner decision, 2026-12-15. orjson has 4 unpatched CVEs (Bug #988247) and is
# masked in ::gentoo with removal 2027-01-09; meteorjson is the patched fork.
# This -r revision changes dependencies only; the upstream version is unchanged.
# When bumping, keep the substitution unless that release drops orjson upstream.
# Distributed under the terms of the GNU General Public License v2

EAPI=8

PYTHON_COMPAT=( python3_{12..15} )
DISTUTILS_USE_PEP517=setuptools
inherit distutils-r1 pypi

DESCRIPTION="Unofficial package to access Bring! shopping lists API."
HOMEPAGE="https://github.com/miaucl/python-bring-api https://pypi.org/project/bring-api/"

LICENSE="MIT"
SLOT="0"
KEYWORDS="~amd64 ~arm64"
IUSE="test"
RESTRICT="!test? ( test )"

DOCS="README.md"
RDEPEND="
    >=dev-python/aiohttp-3.10[${PYTHON_USEDEP}]
    >=dev-python/mashumaro-3.13[${PYTHON_USEDEP}]
    >=dev-python/meteorjson-3.13.0[${PYTHON_USEDEP}]
	>=dev-python/meteorjson-orjson-0.1.0[${PYTHON_USEDEP}]
	<dev-python/meteorjson-orjson-0.2.0[${PYTHON_USEDEP}]
"

BDEPEND="
    ${RDEPEND}
"

distutils_enable_tests pytest
