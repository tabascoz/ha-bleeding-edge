# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DISTUTILS_USE_PEP517=setuptools
PYTHON_COMPAT=( python3_{12..14} )

inherit distutils-r1 pypi

DESCRIPTION="Thin Python wrapper of quickjs-ng"
HOMEPAGE="
	https://github.com/genotrance/quickjs-ng
	https://pypi.org/project/quickjs-ng/
"

LICENSE="MIT"
SLOT="0"
KEYWORDS="~amd64"

# The version is a deliberate pin, not a latest pick (PyPI carried 0.18.0.2 on
# 2026-12-28): app-misc/ha-mcp's bundled HA component pins quickjs-ng==0.17.0.1
# (card_runtime.py QUICKJS_VERSION at tag v10.0.1) and _provider_state() reports
# "ready" only when the installed quickjs-ng distribution matches that exact
# version; note runs Home Assistant with --skip-pip, so the component's lazy
# pip-install can never run and the ebuild has to provide the module.
# ::gentoo carries no quickjs-ng (measured 2026-12-28); Miezhiko's
# dev-python/quickjs is a DIFFERENT package that card_runtime.py explicitly
# rejects.  Imported for app-misc/ha-mcp per card 15's import rule.
#
# Upstream vendors the quickjs-ng C sources inside the sdist (upstream-quickjs/,
# module.c) -- no runtime deps.  The upstream test suite needs pytest plus the
# built extension; the overlay gate is compile-only, so tests are not run here.
RESTRICT="test"

src_prepare() {
	default
	# The 0.17.0.1 sdist is missing four headers its own quickjs.c includes:
	# setup.py listed the vendored headers by hand, and quickjs-c-atomics.h +
	# builtin-*.h were not on that list -- docs/build.md at main says the list
	# became a glob because "v0.17.0 needs quickjs-c-atomics.h and the
	# builtin-*.h files" and a fixed list "would produce an sdist that fails to
	# build".  Measured 2026-12-29: the gate compile dies on the first missing
	# include (upstream-quickjs/quickjs.c:76).  The four headers come from the
	# quickjs_ng-0.17.0.2 PyPI sdist, whose vendored C sources are byte-identical
	# to this sdist's (cmp: quickjs.c, libregexp.c, libunicode.c, quickjs.h --
	# measured 2026-12-29), so they are the headers for the sources actually
	# compiled.  The wrapper-tag submodule pin (quickjs-ng/quickjs@6d2a9ba, via
	# .gitmodules at tag v0.17.0.1) is NOT the match: its quickjs.c differs from
	# the sdist's by ~10k lines and its builtin-*.h differ too (only
	# quickjs-c-atomics.h happens to be identical).
	local h
	for h in quickjs-c-atomics.h builtin-array-fromasync.h \
		builtin-iterator-zip.h builtin-iterator-zip-keyed.h; do
		cp "${FILESDIR}/${h}" upstream-quickjs/ || die "copying ${h}"
	done
}