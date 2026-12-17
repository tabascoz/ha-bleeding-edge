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

DESCRIPTION="Music Assistant Base Models"
HOMEPAGE="https://pypi.org/project/music-assistant-models/"

LICENSE="Apache-2.0"
SLOT="0"
KEYWORDS="~amd64 ~arm64"
IUSE="test"
RESTRICT="!test? ( test )"

DOCS="README.md"

RDEPEND="
	>=dev-python/meteorjson-3.13.0[${PYTHON_USEDEP}]
	>=dev-python/meteorjson-orjson-0.1.0[${PYTHON_USEDEP}]
	<dev-python/meteorjson-orjson-0.2.0[${PYTHON_USEDEP}]
	>=dev-python/mashumaro-3.14[${PYTHON_USEDEP}]
	=dev-python/anyascii-0.3.3[${PYTHON_USEDEP}]
"

BDEPEND="
	${RDEPEND}
	test? (
		dev-python/pytest
	)
"

python_prepare_all() {
    # Fix missing [build-system] section in upstream pyproject.toml
    cat >> pyproject.toml <<-EOF || die
[build-system]
requires = ["setuptools >= 68.0"]
build-backend = "setuptools.build_meta"
EOF
    distutils-r1_python_prepare_all
}

distutils_enable_tests pytest