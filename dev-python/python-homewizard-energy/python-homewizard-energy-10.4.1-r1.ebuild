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
PYPI_PN="python-homewizard-energy"
inherit distutils-r1 pypi

DESCRIPTION="Asynchronous Python client for the HomeWizard Energy"
HOMEPAGE="https://github.com/dcsbl/python-homewizard-energy https://pypi.org/project/python-homewizard-energy/"

LICENSE="Apache-2.0"
SLOT="0"
KEYWORDS="~amd64 ~arm64"
IUSE="test"
RESTRICT="!test? ( test )"

DOCS="README.md"


# python-backoff: upstream caps below 3.0.0; both hosts already run 3.0.0 and step 12 allows zero
# downgrades, so the bound is raised to 3.1. A deliberate, recorded deviation from
# upstream metadata, measured 2026-11-26 for 2026.12.0_beta0.
RDEPEND="
	>=dev-python/aiohttp-3.0.0[${PYTHON_USEDEP}]
	>=dev-python/awesomeversion-24.6.0[${PYTHON_USEDEP}]
	>=dev-python/python-backoff-2.2.1[${PYTHON_USEDEP}]
	<dev-python/python-backoff-3.1[${PYTHON_USEDEP}]
	>=dev-python/mashumaro-3.15[${PYTHON_USEDEP}]
	<dev-python/mashumaro-4.0[${PYTHON_USEDEP}]
	>=dev-python/multidict-6.0.5[${PYTHON_USEDEP}]
	<dev-python/multidict-7.3[${PYTHON_USEDEP}]
	>=dev-python/meteorjson-3.13.0[${PYTHON_USEDEP}]
	>=dev-python/meteorjson-orjson-0.1.0[${PYTHON_USEDEP}]
	<dev-python/meteorjson-orjson-0.2.0[${PYTHON_USEDEP}]
	<dev-python/meteorjson-4.0[${PYTHON_USEDEP}]
"
BDEPEND="
	test? (
		dev-python/pytest-asyncio[${PYTHON_USEDEP}]
		dev-python/aresponses[${PYTHON_USEDEP}]
	)
"

distutils_enable_tests pytest