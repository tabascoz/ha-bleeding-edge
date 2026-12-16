# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DISTUTILS_EXT=1
DISTUTILS_USE_PEP517=maturin
PYTHON_COMPAT=( python3_{12..15} )

# caio 1.0 replaced the C extensions with a single Rust one, so the build
# backend is maturin and every crate has to be vendored for the sandboxed
# compile to work offline. Highest rust-version across the locked crates is
# pyo3 0.30.1 (caio's own Cargo.toml asks for the same).
RUST_MIN_VER="1.85.0"

# Generated from the sdist's Cargo.lock:
#   pycargoebuild -C -M -d /var/cache/distfiles -o /tmp/caio-pycargo.ebuild .
# 23 registry crates, no git dependencies.
CRATES="
	bitflags@2.13.2
	cfg-if@1.0.5
	crossbeam-channel@0.5.17
	crossbeam-utils@0.8.23
	heck@0.5.0
	inventory@0.3.25
	io-uring@0.7.17
	libc@0.2.191
	once_cell@1.21.4
	portable-atomic@1.15.0
	proc-macro2@1.0.107
	pyo3-build-config@0.30.1
	pyo3-ffi@0.30.1
	pyo3-macros-backend@0.30.1
	pyo3-macros@0.30.1
	pyo3@0.30.1
	quote@1.0.47
	rustversion@1.0.23
	syn@3.0.10
	target-lexicon@0.13.6
	unicode-ident@1.0.27
	windows-link@0.2.1
	windows-sys@0.61.2
"

inherit cargo distutils-r1 pypi

DESCRIPTION="Asynchronous file IO for Linux, macOS and Windows"
HOMEPAGE="
	https://github.com/mosquito/caio/
	https://pypi.org/project/caio/
"

# Append, never assign: pypi.eclass sets SRC_URI at inherit time and a plain
# assignment would erase the sdist URL, so the tarball would stop unpacking.
SRC_URI+="
	${CARGO_CRATE_URIS}
"

LICENSE="Apache-2.0"
# Dependent crate licenses
LICENSE+="
	Apache-2.0-with-LLVM-exceptions Unicode-3.0
	|| ( Apache-2.0 MIT )
"
SLOT="0"
KEYWORDS="~amd64"

# The Rust toolchain is pulled in automatically by cargo.eclass from
# RUST_MIN_VER, and maturin by DISTUTILS_USE_PEP517=maturin; both are listed
# here for clarity, and no dev-lang/rust atom is named on purpose.
BDEPEND="
	dev-util/maturin[${PYTHON_USEDEP}]
"

# The built extension is caio/_native.*.so and its flags come from maturin.
QA_FLAGS_IGNORED="usr/lib.*/py.*/site-packages/caio/_native.*\.so"

# The asyncio adapter tests need aiomisc, which is not packaged.
EPYTEST_IGNORE=( tests/test_asyncio_adapter.py )
EPYTEST_PLUGINS=()
distutils_enable_tests pytest
