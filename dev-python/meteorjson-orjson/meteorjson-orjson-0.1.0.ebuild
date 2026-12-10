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

	# Searched under ${ED} rather than built as "${ED}$(python_get_sitedir)/...":
	# pkgcheck's DoublePrefixInPath rejects that concatenation (both sides can carry
	# EPREFIX), and a plain `rm -f` on a path that stops resolving is silent. Asserting
	# afterwards means a convention change fails here instead of letting the stray file
	# come back and die in the eclass check with no clue.
	find "${ED}" -name meteorjson_orjson_startup.start -delete ||
		die "could not remove the inert .start marker"
	local survived
	survived=$(find "${ED}" -name meteorjson_orjson_startup.start -print -quit)
	[[ -z ${survived} ]] || die ".start marker survived at ${survived}"
}
