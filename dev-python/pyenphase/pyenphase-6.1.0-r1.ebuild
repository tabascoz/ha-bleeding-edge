# Copyright 1999-2026 Gentoo Authors
# dev-python/orjson -> dev-python/meteorjson (+ meteorjson-orjson import shim):
# owner decision, 2026-12-15. orjson has 4 unpatched CVEs (Bug #988247) and is
# masked in ::gentoo with removal 2027-01-09; meteorjson is the patched fork.
# This -r revision changes dependencies only; the upstream version is unchanged.
# When bumping, keep the substitution unless that release drops orjson upstream.
# Distributed under the terms of the GNU General Public License v2

EAPI=8

PYTHON_COMPAT=( python3_{12..14} )
DISTUTILS_USE_PEP517=poetry
inherit pypi distutils-r1

DESCRIPTION="Library to control enphase envoy"
HOMEPAGE="https://github.com/pyenphase/pyenphase https://pypi.org/project/pyenphase/"

LICENSE="MIT"
SLOT="0"
KEYWORDS="~amd64 ~arm64"
IUSE="test"
RESTRICT="!test? ( test )"

DOCS="README.md"

RDEPEND="
	>=dev-python/aiohttp-3.12.8[${PYTHON_USEDEP}]
	>=dev-python/awesomeversion-22.9.0[${PYTHON_USEDEP}]
	>=dev-python/envoy-utils-0.0.1[${PYTHON_USEDEP}]
	>=dev-python/lxml-4.9.2[${PYTHON_USEDEP}]
	>=dev-python/meteorjson-3.13.0[${PYTHON_USEDEP}]
	>=dev-python/meteorjson-orjson-0.1.0[${PYTHON_USEDEP}]
	<dev-python/meteorjson-orjson-0.2.0[${PYTHON_USEDEP}]
	>=dev-python/pyjwt-2.7.0[${PYTHON_USEDEP}]
	>=dev-python/tenacity-8.2.2[${PYTHON_USEDEP}]
	<dev-python/tenacity-10.0.0[${PYTHON_USEDEP}]
"
BDEPEND="
	test? (
		dev-python/pytest-cov[${PYTHON_USEDEP}]
		dev-python/respx[${PYTHON_USEDEP}]
		dev-python/pytest-asyncio[${PYTHON_USEDEP}]
		dev-python/syrupy[${PYTHON_USEDEP}]
	)
"
distutils_enable_tests pytest