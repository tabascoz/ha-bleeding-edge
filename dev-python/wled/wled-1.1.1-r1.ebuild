# Copyright 1999-2026 Gentoo Authors
# dev-python/orjson -> dev-python/meteorjson (+ meteorjson-orjson import shim):
# owner decision, 2026-12-15. orjson has 4 unpatched CVEs (Bug #988247) and is
# masked in ::gentoo with removal 2027-01-09; meteorjson is the patched fork.
# This -r revision changes dependencies only; the upstream version is unchanged.
# When bumping, keep the substitution unless that release drops orjson upstream.
# Distributed under the terms of the GNU General Public License v2

EAPI=8

PYTHON_COMPAT=( python3_{12..15} )
DISTUTILS_USE_PEP517=poetry
inherit distutils-r1 pypi

DESCRIPTION="Asynchronous Python client for WLED."
HOMEPAGE="https://github.com/frenck/python-wled https://pypi.org/project/wled/"

LICENSE="MIT"
SLOT="0"
KEYWORDS="~amd64 ~arm64"
IUSE="test"
RESTRICT="!test? ( test )"

DOCS="README.md"

RDEPEND=">=dev-python/aiohttp-3.9.0[${PYTHON_USEDEP}]
	>=dev-python/awesomeversion-23.11.0[${PYTHON_USEDEP}]
	>=dev-python/python-backoff-2.3.1[${PYTHON_USEDEP}]
	>=dev-python/mashumaro-3.15[${PYTHON_USEDEP}]
	<dev-python/mashumaro-4.0.0[${PYTHON_USEDEP}]
	>=dev-python/meteorjson-3.13.0[${PYTHON_USEDEP}]
	>=dev-python/meteorjson-orjson-0.1.0[${PYTHON_USEDEP}]
	<dev-python/meteorjson-orjson-0.2.0[${PYTHON_USEDEP}]
	>=dev-python/yarl-1.9.10[${PYTHON_USEDEP}]
	>=dev-python/zeroconf-0.149.16[${PYTHON_USEDEP}]"
BDEPEND="
	test? (
		dev-python/aresponses[${PYTHON_USEDEP}]
		dev-python/pytest-cov[${PYTHON_USEDEP}]
		dev-python/pytest-asyncio[${PYTHON_USEDEP}]
	)"

distutils_enable_tests pytest