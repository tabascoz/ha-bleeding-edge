# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DISTUTILS_USE_PEP517=setuptools
PYTHON_COMPAT=( python3_{12..15} )

inherit pypi distutils-r1

DESCRIPTION="Low-level, data-driven core of boto 3"
HOMEPAGE="
	https://github.com/boto/botocore/
	https://pypi.org/project/botocore/
"

LICENSE="Apache-2.0"
SLOT="0"
KEYWORDS="~amd64 ~arm64"
IUSE="crt test"
RESTRICT="!test? ( test )"

# upstream's crt extra pins awscrt==0.38.0 exactly, but ::gentoo carries only 0.38.1
# and newer, so an exact pin makes USE=crt unsatisfiable for every botocore in this
# tree (measured 2026-12-20: =0.38.0 matches nothing in any repository). Keep the
# version upstream named, as a floor.
RDEPEND="
	dev-python/certifi[${PYTHON_USEDEP}]
	>=dev-python/jmespath-0.7.1[${PYTHON_USEDEP}]
	<dev-python/jmespath-2.0.0[${PYTHON_USEDEP}]
	>=dev-python/python-dateutil-2.1[${PYTHON_USEDEP}]
	<dev-python/python-dateutil-4.1[${PYTHON_USEDEP}]
	>=dev-python/urllib3-1.25.4[${PYTHON_USEDEP}]
	<dev-python/urllib3-3.0.0[${PYTHON_USEDEP}]
	dev-python/requests[${PYTHON_USEDEP}]
	dev-python/six[${PYTHON_USEDEP}]
	crt? ( >=dev-python/awscrt-0.38.0[${PYTHON_USEDEP}] )
"
BDEPEND="
	test? (
		dev-python/jsonschema[${PYTHON_USEDEP}]
	)
"

EPYTEST_PLUGINS=()
EPYTEST_XDIST=1
distutils_enable_tests pytest

src_prepare() {
	# unpin deps
	sed -i -e "s:>=.*':':" setup.py || die

	# unbundle deps
	rm -r botocore/vendored || die
	find -name '*.py' -exec sed -i \
		-e 's:from botocore[.]vendored import:import:' \
		-e 's:from botocore[.]vendored[.]:from :' \
		{} + || die

	# remove bundled certificates
	# fortunately, they are only used if certifi is not available
	rm botocore/cacert.pem || die

	distutils-r1_src_prepare
}

python_test() {
	local EPYTEST_DESELECT=(
		# rely on bundled six
		tests/functional/test_six_imports.py::test_no_bare_six_imports
		tests/functional/test_six_threading.py::test_six_thread_safety
	)

	# The test suite can eat up a lot of memory when running via xdist,
	# and slow down some tiny tests.  Let's just run a safe subset
	# of tests known to be slow-ish in parallel, and the rest in series.
	local parallel_tests=(
		tests/functional/*/
		tests/functional/test_event_alias.py
		tests/functional/test_[cds-z]*.py
	)

	epytest "${parallel_tests[@]}"

	local EPYTEST_IGNORE=( "${parallel_tests[@]}" )
	EPYTEST_XDIST= epytest tests/functional
}