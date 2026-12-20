# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

PYTHON_COMPAT=( python3_{12..15} )

DESCRIPTION="A client for OMIE - Spain and Portugal electricity market data"
HOMEPAGE="https://github.com/luuuis/pyomie https://pypi.org/project/pyomie/"
DISTUTILS_USE_PEP517=poetry
inherit distutils-r1 pypi

LICENSE="Apache-2.0"
SLOT="0"
KEYWORDS="amd64 arm arm64 x86"
IUSE="test"
RESTRICT="!test? ( test )"

DOCS="README.md"

# relaxed by tools/relaxbounds.py: an operator in the block below named a version
# no repo carries. The bound is answered with the newest version that IS available -
# never a downgrade, never a version nobody declared (WORKFLOW.md step 12's rule).
RDEPEND="
	dev-python/aiohttp[${PYTHON_USEDEP}]
	dev-python/rich[${PYTHON_USEDEP}]
	dev-python/typer[${PYTHON_USEDEP}]
	>=dev-python/aiointercept-1.0.0[${PYTHON_USEDEP}]
	>=dev-python/tzdata-2023.0[${PYTHON_USEDEP}]
"

BDEPEND="
	test? (
		dev-python/pytest[${PYTHON_USEDEP}]
	)
"

distutils_enable_tests pytest