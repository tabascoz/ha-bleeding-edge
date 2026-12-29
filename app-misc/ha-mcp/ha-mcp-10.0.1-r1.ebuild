# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DISTUTILS_USE_PEP517=uv-build
# ha-mcp requires >=3.14,<3.15 (matches HA core-2026.7+ interpreter).
PYTHON_COMPAT=( python3_14 )

inherit distutils-r1 pypi

DESCRIPTION="Configure and automate Home Assistant with Claude, ChatGPT, and other AI assistants"
HOMEPAGE="
	https://github.com/homeassistant-ai/ha-mcp
	https://pypi.org/project/ha-mcp/
"

LICENSE="MIT"
SLOT="0"
KEYWORDS="~amd64"
IUSE=""

# Upstream test suite drives a real Home Assistant container
# (docker/testcontainers) and Core's fixtures -> not runnable here.
RESTRICT="test"

# HAND-CARRIED DEPENDENCY -- re-add on every bump, the generator cannot see it (card 15).
#   >=dev-python/ruamel-yaml-0.18.0[${PYTHON_USEDEP}]
# upstream lists ruamel.yaml>=0.18.0 in [dependency-groups] dev (pyproject.toml:513 at
# tag v10.0.1), which is not install metadata: it is in no Requires-Dist, so a generator
# mirroring PyPI requires_dist can never emit it.  The YAML config round-trip needs it at
# runtime (tools/tools_yaml_read.py, backup_manager.py; field-tested by the maintainer),
# neither homeassistant-full nor HA's requirements provide it, and ::gentoo carries it --
# so it is declared here, not imported.  If a bump drops this line the failure returns
# silently.
#
# Mirrors [project].dependencies of ha-mcp 10.0.1, expressed as Portage atoms.
#
# 10.0.1 is a floors-only mirror: upstream DROPPED the ceilings 9.5.0 carried.  The
# 9.5.0-r1/-r3 deviations this package used to carry are therefore gone, not lost
# (measured 2026-12-28 against PyPI requires_dist and pyproject.toml at tag v10.0.1):
#   * r1 widened cryptography's `cryptography<51,>=48.0.0` to `<51.1` so the machine's
#     installed 51.0.1 stayed installable (tools/nodowngrade.py's keep-and-widen);
#     10.0.1 names `cryptography>=48.0.0` with no ceiling -- nothing to widen.
#   * r3 REMOVED httpx's `<0.29` ceiling on the maintainer's word (2026-12-17);
#     10.0.1 names `httpx[socks]>=0.28.1` with no ceiling -- the deviation is now
#     upstream's own, and the `>=0.28.1:=` floor keeps its sub-slot.
#   * the `pydantic<3`, `python-dotenv<2`, `truststore<0.11` and `ulid-transform<3`
#     ceilings are all dropped by upstream itself in 10.0.1.
# The two ceilings upstream STILL carries and this ebuild mirrors:
# `py-key-value-aio<0.6.0` and `pyyaml<7.0`.
#
# Deliberately NOT declared:
#   * dev-python/socksio -- upstream asks for httpx[socks]; the extra only
#     pulls SOCKS proxy support, which no ha-mcp code path uses (verified by
#     grepping the sdist).  socksio-1.0.0.ebuild pins <dev-python/flit-core-4
#     and would DOWNGRADE the installed flit-core-4.2.0, so it is dropped.
#   * dev-python/{mcp,fastmcp} -- vendored inside the wheel (ha_mcp/_vendor;
#     scripts/vendor_fastmcp.py raises the floors above when a vendored bump
#     needs them).  Verified in the 10.0.1 sdist: _vendor/{fastmcp,mcp,mcp_types,
#     websockets} plus requirements.txt.
#   * dev-python/websockets -- ha-mcp ships a private vendored copy on purpose
#     (upstream comment in pyproject.toml: "websockets is deliberately ABSENT from
#     this list") so that it never pins the copy Home Assistant's integrations
#     fight over.
#   * pywin32 -- upstream gates it on sys_platform == 'win32'.
#
# -r1: one addition, reported.  The bundled Home Assistant component
# (custom_components/ha_mcp_tools, card_runtime.py at tag v10.0.1) pins
# QUICKJS_VERSION="0.17.0.1" and _provider_state() reports "ready" only when
# the installed quickjs-ng distribution matches that exact version; note runs
# HA with --skip-pip (measured 2026-12-29: homeassistant.service ExecStart is
# /usr/bin/hass --skip-pip), so the component's lazy pip-install can never run
# and `import quickjs` fails on first dashboard-card use.  Upstream lists
# quickjs-ng only in [dependency-groups] dev (pyproject.toml.orig:502, "The
# version the component installs (card_runtime.QUICKJS_VERSION)") -- not
# install metadata, invisible to a mirror of requires_dist, the same shape as
# the ruamel gap above.  ::gentoo carries no quickjs-ng (measured 2026-12-29),
# so dev-python/quickjs-ng-0.17.0.1 is imported for this package (card 15's
# import rule).  The pin is EXACT on purpose: any other quickjs-ng version
# reports "missing" to _provider_state even though the module imports fine,
# and Miezhiko's dev-python/quickjs is a different package card_runtime.py
# explicitly rejects.
RDEPEND="
	>=dev-python/anyio-4.10[${PYTHON_USEDEP}]
	>=dev-python/authlib-1.9.5[${PYTHON_USEDEP}]
	>=dev-python/certifi-2026.10.19[${PYTHON_USEDEP}]
	>=dev-python/cryptography-48.0.0[${PYTHON_USEDEP}]
	>=dev-python/cyclopts-4.0.0[${PYTHON_USEDEP}]
	>=dev-python/email-validator-2.0.0[${PYTHON_USEDEP}]
	>=dev-python/exceptiongroup-1.2.2[${PYTHON_USEDEP}]
	>=dev-python/griffelib-2.0.0[${PYTHON_USEDEP}]
	>=dev-python/httpx-0.28.1:=[${PYTHON_USEDEP}]
	>=dev-python/httpx2-2.10.0[${PYTHON_USEDEP}]
	>=dev-python/joserfc-1.7.6[${PYTHON_USEDEP}]
	>=dev-python/jsonref-1.1.0[${PYTHON_USEDEP}]
	>=dev-python/jsonschema-4.20.0[${PYTHON_USEDEP}]
	>=dev-python/jsonschema-path-0.3.4[${PYTHON_USEDEP}]
	>=dev-python/openapi-pydantic-0.6.0[${PYTHON_USEDEP}]
	>=dev-python/opentelemetry-api-1.45.2[${PYTHON_USEDEP}]
	>=dev-python/packaging-24.0[${PYTHON_USEDEP}]
	>=dev-python/platformdirs-4.0.0[${PYTHON_USEDEP}]
	>=dev-python/psutil-7.0.0[${PYTHON_USEDEP}]
	>=dev-python/py-key-value-aio-0.4.6[${PYTHON_USEDEP}]
	<dev-python/py-key-value-aio-0.6
	>=dev-python/pydantic-2.13.4[${PYTHON_USEDEP}]
	=dev-python/pydantic-monty-0.0.18[${PYTHON_USEDEP}]
	>=dev-python/pydantic-settings-2.0.0[${PYTHON_USEDEP}]
	>=dev-python/pyjwt-2.10.1[${PYTHON_USEDEP}]
	>=dev-python/pyperclip-1.9.0[${PYTHON_USEDEP}]
	>=dev-python/python-dotenv-1.2.4[${PYTHON_USEDEP}]
	>=dev-python/python-multipart-0.0.26[${PYTHON_USEDEP}]
	>=dev-python/pyyaml-6.0[${PYTHON_USEDEP}]
	<dev-python/pyyaml-7.0
	=dev-python/quickjs-ng-0.17.0.1[${PYTHON_USEDEP}]
	>=dev-python/ruamel-yaml-0.18.0[${PYTHON_USEDEP}]
	>=dev-python/rich-13.9.4[${PYTHON_USEDEP}]
	>=dev-python/sse-starlette-3.0.0[${PYTHON_USEDEP}]
	>=dev-python/starlette-1.0.1[${PYTHON_USEDEP}]
	>=dev-python/truststore-0.10.4[${PYTHON_USEDEP}]
	>=dev-python/typing-extensions-4.13.0[${PYTHON_USEDEP}]
	>=dev-python/typing-inspection-0.4.1[${PYTHON_USEDEP}]
	>=dev-python/tzdata-2024.1[${PYTHON_USEDEP}]
	>=dev-python/uncalled-for-0.6.3[${PYTHON_USEDEP}]
	>=dev-python/ulid-transform-2.2.9[${PYTHON_USEDEP}]
	>=dev-python/uvicorn-0.35[${PYTHON_USEDEP}]
	>=dev-python/watchfiles-1.0.0[${PYTHON_USEDEP}]
"
DEPEND="${RDEPEND}"
# Upstream's [build-system] now pins the backend exactly: uv_build==0.13.8
# (pyproject.toml at tag v10.0.1, renovate-managed).  0.13.8 exists in NO repository
# (measured 2026-12-28: `emerge -pv =dev-python/uv-build-0.13.8` -> "there are no
# ebuilds to satisfy"; ::gentoo carries 0.13.9-0.14.0 and this machine has 0.14.0
# installed).  Card 15's dead-bound rule applies: raise the bound, never import a
# duplicate of a package ::gentoo carries -- the floor is the nearest available,
# 0.13.9.  The old `<0.14` ceiling is NOT mirrored: upstream no longer states a
# range, and the compile gate proves the installed 0.14.0 backend builds 10.0.1.
BDEPEND="
	>=dev-python/uv-build-0.13.9[${PYTHON_USEDEP}]
"