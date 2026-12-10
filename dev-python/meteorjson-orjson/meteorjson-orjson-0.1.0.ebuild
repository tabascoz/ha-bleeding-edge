# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

PYTHON_COMPAT=( python3_{12..15} )
DISTUTILS_USE_PEP517=uv-build
inherit pypi distutils-r1

DESCRIPTION="Opt-in orjson import compatibility for meteorjson"
HOMEPAGE="https://pypi.org/project/${PN}/"

LICENSE="MPL-2.0"
SLOT="0"
KEYWORDS="~amd64 ~arm64"

RDEPEND="
	>=dev-python/meteorjson-3.12[${PYTHON_USEDEP}]
	<dev-python/meteorjson-4.0.0[${PYTHON_USEDEP}]
"

# Upstream declares [tool.uv.build-backend.data] purelib = "startup", so uv_build drops the
# whole startup/ directory into site-packages: a .pth that performs the opt-in (site runs it
# -> _meteorjson_orjson.install()) and a .start marker naming the same entry point.
# distutils-r1's stray-file check allows .pth/.py/.pyi/.jar/.so at site-packages top level and
# dies on any other extension, so the .start is fatal. It is inert here: it belongs to a
# separate interpreter-startup loader that Gentoo does not ship, and neither meteorjson nor
# this package scans for it. Dropped per ABI, after the install and before the eclass check.
python_install() {
	distutils-r1_python_install

	rm -f -- "${ED}$(python_get_sitedir)/meteorjson_orjson_startup.start" ||
		die "could not remove the inert .start marker"
}
