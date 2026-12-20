# Copyright 2025 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

PYTHON_COMPAT=( python3_{12..15} )
DISTUTILS_USE_PEP517=hatchling
inherit pypi distutils-r1

DESCRIPTION="Read Sofar Solar inverters (HYD hybrids, KTL-X and KTLM) over Modbus as typed Python objects."
HOMEPAGE="https://pypi.org/project/sofar-modbus/"

LICENSE="Apache-2.0"
SLOT="0"
KEYWORDS="~amd64 ~arm64"
IUSE="test"
RESTRICT="!test? ( test )"

RDEPEND="
	>=dev-python/modbus-connection-4.12.1[tmodbus,${PYTHON_USEDEP}]
"
BDEPEND="
	test? (
		dev-python/pytest[${PYTHON_USEDEP}]
		dev-python/pytest-pytest-asyncio[${PYTHON_USEDEP}]
	)
"
distutils_enable_tests pytest