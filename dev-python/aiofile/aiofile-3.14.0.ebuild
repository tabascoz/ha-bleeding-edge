# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DISTUTILS_USE_PEP517=hatchling
PYTHON_COMPAT=( python3_{12..15} )

PYPI_VERIFY_REPO="https://github.com/mosquito/aiofile"

inherit distutils-r1 pypi

DESCRIPTION="Asynchronous file operations"
HOMEPAGE="
	https://github.com/mosquito/aiofile
	https://pypi.org/project/aiofile/
"

LICENSE="Apache-2.0"
SLOT="0"
KEYWORDS="~amd64 ~arm64"

# Upstream 3.14.0 declares caio~=1.0.0 and imports caio.abstract.CloseError,
# a name that only exists from caio 1.0 onwards. The inode64-overlay efile for
# this version still carried the 3.12.x bound (<dev-python/caio-0.13), so
# portage merged it against caio 0.12.10 and aiofile became unimportable.
# The bound below is caio~=1.0.0 written out.
RDEPEND="
	>=dev-python/caio-1.0.0[${PYTHON_USEDEP}]
	<dev-python/caio-1.1[${PYTHON_USEDEP}]
"
BDEPEND="test? (
	dev-python/aiomisc-pytest[${PYTHON_USEDEP}]
	dev-python/markdown-pytest[${PYTHON_USEDEP}]
)"

EPYTEST_PLUGINS=()
distutils_enable_tests pytest
