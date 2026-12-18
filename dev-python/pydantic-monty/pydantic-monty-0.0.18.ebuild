# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DISTUTILS_EXT=1
DISTUTILS_USE_PEP517=maturin
# ha-mcp 9.2.0 pins ==0.0.18 and requires Python >=3.14,<3.15.
PYTHON_COMPAT=( python3_{14..15} )

inherit distutils-r1 multiprocessing pypi

DESCRIPTION="Python bindings for the Monty sandboxed Python interpreter"
HOMEPAGE="
	https://github.com/pydantic/monty
	https://pypi.org/project/pydantic-monty/
"

# Upstream's Cargo.toml pulls 21 crates from a *personal fork* of ruff over
# git (in addition to 378 crates.io crates), so a registry-only build cannot
# be reproduced from the official repositories.  The vendor tarball below is
# the complete, checksummed crate set produced from the released sdist with:
#
#   tar xzf pydantic_monty-0.0.18.tar.gz && cd pydantic_monty-0.0.18
#   cargo vendor --versioned-dirs --manifest-path Cargo.toml /path/to/vendor
#   tar -cf - -C /path/to vendor | xz -T0 -9 > pydantic-monty-0.0.18-vendor.tar.xz
#
# It is shipped in the overlay asset repo (tabascoz/node_modules, fetched by
# URL below) and the build runs with [net] offline = true, so nothing is
# fetched during compilation.
MONTY_RUFF_REV="6aaa91ac2b269df1414954ccd5134f0e6f5c6d30"
VENDOR_P="${P}-vendor"
RUFF_PV="ruff-${MONTY_RUFF_REV}"
# This Portage does not fetch distfiles from ${FILESDIR} (it is only exported
# as a build env var), so the two tarballs are fetched by URL.  They live in
# the overlay asset repo (tabascoz/node_modules) -- the same convention
# dev-embedded/esphome-device-builder-frontend uses -- moved out of this
# overlay's files/ directory to keep the tree lean (49 MB per checkout; the
# blobs remain in git history).  A file:// path into /var/db/repos/local only
# exists on the machine that built the vendor set: a new system resolving
# this atom from ha-bleeding-edge could read the ebuild and never fetch the
# distfile.
ASSET_RAW="https://raw.githubusercontent.com/tabascoz/node_modules/main/dev-python/${PN}"
SRC_URI="
	${SRC_URI}
	${ASSET_RAW}/${VENDOR_P}.tar.xz
	${ASSET_RAW}/${RUFF_PV}.tar.gz
"

LICENSE="MIT"
SLOT="0"
KEYWORDS="~amd64"

# Upstream test suite drives the monty CLI fixtures + ruff snapshots.
RESTRICT="test"

RDEPEND="
	>=dev-python/typing-extensions-4.5[${PYTHON_USEDEP}]
"
# app-arch/zstd and app-arch/bzip2 are only needed to satisfy the ZSTD_*/BZ2_*
# references inside the build-script units; the linked _monty module ends up
# with no DT_NEEDED on them, so they are deliberately NOT in RDEPEND.
DEPEND="
	${RDEPEND}
	app-arch/zstd
	app-arch/bzip2
"
BDEPEND="
	|| (
		>=dev-lang/rust-bin-1.95
		>=dev-lang/rust-1.95
	)
"

# Rust extension module: no SONAME, and the ELF gets its debug info stripped
# by cargo's release profile (strip = true in Cargo.toml).
QA_FLAGS_IGNORED="usr/lib.*/py.*/site-packages/pydantic_monty/_monty.*.so"

src_prepare() {
	default

	mkdir -p "${S}/.cargo" || die
	cat > "${S}/.cargo/config.toml" <<EOF || die
[source.crates-io]
replace-with = "vendored-sources"

[source."git+https://github.com/samuelcolvin/ruff.git?rev=${MONTY_RUFF_REV}"]
git = "https://github.com/samuelcolvin/ruff.git"
rev = "${MONTY_RUFF_REV}"
replace-with = "ruff-dir"

[net]
offline = true

[source.vendored-sources]
directory = "${WORKDIR}/vendor"

[source.ruff-dir]
directory = "${WORKDIR}/${RUFF_PV}/crates"
EOF

	# The crates taken from the ruff fork MUST come from the repository tree,
	# not from cargo vendor's flattened copies: crates/ty_vendored/src/lib.rs
	# does include_str!("../../../crates/ty_vendored/vendor/typeshed/..."),
	# which only resolves with the original layout.  A directory source keeps
	# that layout; it just needs a .cargo-checksum.json per crate.
	python3 - "${WORKDIR}/${RUFF_PV}/crates" <<'PY' || die
import json, pathlib, sys
crates = pathlib.Path(sys.argv[1])
if not crates.is_dir():
    sys.exit(f"missing ruff crates dir: {crates}")
n = 0
for c in sorted(crates.iterdir()):
    if (c / "Cargo.toml").is_file():
        (c / ".cargo-checksum.json").write_text(json.dumps({"files": {}, "package": ""}))
        n += 1
if n == 0:
    sys.exit(f"no crates found under {crates}")
print(f"prepared {n} ruff repo crates as a directory source")
PY
}

src_compile() {
	export CARGO_HOME="${WORKDIR}/cargo-home"
	export CARGO_NET_OFFLINE=true
	export CARGO_BUILD_JOBS="$(makeopts_jobs)"
	export CARGO_TERM_COLOR=never

	# rustc drops the native-link directives that zstd-sys/bzip2-sys emit for
	# the build-script units of the vendored ruff crates, so lld reports
	# ZSTD_*/BZ2_* undefined when linking them; a plain -lzstd -lbz2 is also
	# dropped again, because this toolchain injects -Wl,--as-needed.  Pass the
	# libraries to the linker as explicit *inputs* instead (they land after the
	# referencing objects, so lld always resolves against them).  Upstream
	# vendors zstd 1.5.7 / bzip2 1.0.8, which is what app-arch/zstd and
	# app-arch/bzip2 provide here.
	local d zstd_lib bz2_lib
	# /usr/lib holds the 32-bit multilib objects on this profile, so only
	# accept it if the 64-bit one is missing.
	for d in /usr/lib64 /usr/lib; do
		[[ -z ${zstd_lib} && -e ${d}/libzstd.so ]] && zstd_lib=${d}/libzstd.so
		[[ -z ${bz2_lib} && -e ${d}/libbz2.so ]] && bz2_lib=${d}/libbz2.so
	done
	[[ -n ${zstd_lib} && -n ${bz2_lib} ]] ||
		die "system libzstd/libbz2 not found (app-arch/zstd, app-arch/bzip2)"
	einfo "linking against ${zstd_lib} and ${bz2_lib}"
	export RUSTFLAGS="${RUSTFLAGS} -C link-arg=${zstd_lib} -C link-arg=${bz2_lib}"

	# maturin builds the [profile.release] (lto = fat) product upstream ships.
	distutils-r1_src_compile
}
