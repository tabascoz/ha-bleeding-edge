# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

PYTHON_COMPAT=( pypy3_11 python3_{11..15} )
DISTUTILS_USE_PEP517=setuptools
PYPI_NO_NORMALIZE=1
inherit distutils-r1 pypi

DESCRIPTION="Atomic file writes."
HOMEPAGE="https://github.com/untitaker/python-atomicwrites https://pypi.org/project/atomicwrites-homeassistant/"

LICENSE="MIT"
SLOT="0"
KEYWORDS="amd64 arm arm64 x86"
IUSE="test"
RESTRICT="!test? ( test )"

# HA's fork replaces gentoo's atomicwrites and installs the SAME module path
# (atomicwrites/), so the two can never coexist. The blocker lets portage
# auto-remove the original on install instead of failing with "NOT merged due
# to file collisions" (exactly what CI hit when the image had gentoo's
# atomicwrites baked in; the workflow pre-clean stays as belt and braces).
# Standard fork practice; zero effect on systems without the original.
RDEPEND="!dev-python/atomicwrites"

DOCS="README.rst"

distutils_enable_tests pytest
distutils_enable_sphinx docs \
	dev-python/sphinx-rtd-theme
