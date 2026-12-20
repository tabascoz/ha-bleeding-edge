# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DISTUTILS_USE_PEP517=standalone
PYTHON_COMPAT=( python3_{12..15} )

inherit distutils-r1

DESCRIPTION="Helper functions for pytest"
HOMEPAGE="https://github.com/python-coincidence/coincidence"
SRC_URI="https://github.com/python-coincidence/${PN}/archive/v${PV}.tar.gz -> ${P}.gh.tar.gz"

LICENSE="MIT"
SLOT="0"
KEYWORDS="~amd64"

# relaxed by tools/relaxbounds.py: an operator in the block below named a version
# no repo carries. The bound is answered with the newest version that IS available -
# never a downgrade, never a version nobody declared (WORKFLOW.md step 12's rule).
RDEPEND="
	>=dev-python/domdf-python-tools-2.8.0[${PYTHON_USEDEP}]
	>=dev-python/pytest-9.2.0-r1[${PYTHON_USEDEP}]
	>=dev-python/pytest-regressions-3.0.0[${PYTHON_USEDEP}]
	>=dev-python/typing-extensions-3.7.4.3[${PYTHON_USEDEP}]
"
BDEPEND="dev-python/whey[${PYTHON_USEDEP}]
	test? ( dev-python/toml[${PYTHON_USEDEP}] )"

distutils_enable_tests pytest