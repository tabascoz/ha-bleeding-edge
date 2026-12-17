# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DISTUTILS_USE_PEP517=setuptools
DISTUTILS_SINGLE_IMPL=1
PYPI_NO_NORMALIZE=1
PYTHON_COMPAT=( python3_{12..15} )

inherit distutils-r1 systemd python-single-r1

DESCRIPTION="ESPHome device builder backend"

HOMEPAGE="https://github.com/esphome/device-builder https://pypi.org/project/esphome-device-builder/"


if [[ ${PV} == *9999* ]]; then
    inherit git-r3
    EGIT_REPO_URI="https://github.com/esphome/device-builder.git"
    EGIT_BRANCH="main"
    S="${WORKDIR}/${P}/"
else
    inherit pypi
    SRC_URI="$(pypi_sdist_url "${PN}" "${PV}")"
    S="${WORKDIR}/esphome_device_builder-${PV}/"
    KEYWORDS="~amd64 ~arm64 "
fi


SLOT="0"
LICENSE="Apache-2.0"

IUSE="+systemd test "
RESTRICT="!test? ( test )"


PDEPEND="$(python_gen_cond_dep '
    >=dev-embedded/esphome-2026.11.0[${PYTHON_SINGLE_USEDEP}]
')"


# orjson is masked in ::gentoo: four CVEs (CVE-2026-111182, -111186, -111189,
# -120506) and no fixed release, since every advisory ends at 3.13.0, the newest
# version upstream has. Upstream made this move itself in 1.28.2: its
# pyproject.toml now asks for meteorjson plus meteorjson-orjson alongside
# orjson>=3.9.0, the last one only so pip keeps working. meteorjson is the patched
# Trail of Bits fork and meteorjson-orjson installs a .pth that redirects every
# import of orjson in esphome_device_builder (helpers/json.py, helpers/storage.py,
# definitions/__init__.py) to meteorjson, so the masked atom is redundant here and
# is dropped rather than bumped.
# The note has to stay OUTSIDE the dep string: a # line inside DEPEND= or inside
# the single-quoted argument of python_gen_cond_dep makes portage reject the whole
# ebuild with "Invalid atom (#)" (measured 2026-12-12).
DEPEND="$(python_gen_cond_dep '
        ~dev-embedded/esphome-device-builder-frontend-0.1.387[${PYTHON_USEDEP}]
        >=dev-python/cryptography-48.0.0[${PYTHON_USEDEP}]
	>=dev-python/aiohttp-3.9.0[${PYTHON_USEDEP}]
	>=dev-python/aiohttp-asyncmdnsresolver-0.1.1[${PYTHON_USEDEP}]
	>=dev-python/colorlog-6.8.0[${PYTHON_USEDEP}]
	>=dev-python/fnv-hash-fast-2.0.0[${PYTHON_USEDEP}]
	>=dev-python/ifaddr-0.2.0[${PYTHON_USEDEP}]
	>=dev-python/icmplib-3.0.4[${PYTHON_USEDEP}]
	>=dev-python/meteorjson-3.13.0[${PYTHON_USEDEP}]
	>=dev-python/meteorjson-orjson-0.1.0[${PYTHON_USEDEP}]
	>=dev-python/pyyaml-6.0.0[${PYTHON_USEDEP}]
	>=dev-python/ruamel-yaml-0.18.0[${PYTHON_USEDEP}]
	>=dev-python/voluptuous-0.13.1[${PYTHON_USEDEP}]
	>=dev-python/mashumaro-3.20[${PYTHON_USEDEP}]
	>=dev-python/zeroconf-0.150.0[${PYTHON_USEDEP}]
	dev-python/uv
')"

RDEPEND="${DEPEND}"


src_unpack() {
    if [[ -z "${SRC_URI}" ]]; then
	git-r3_src_unpack
    else
	default
    fi
}


src_install() {
    distutils-r1_src_install

    keepdir /var/lib/esphome
    fowners esphome:esphome /var/lib/esphome
    fperms 0750 /var/lib/esphome

    if use systemd; then                                                                                                                                                                                           
        systemd_dounit "${FILESDIR}/${PN}.service"                                                                                                                                                                 
    fi  
}
