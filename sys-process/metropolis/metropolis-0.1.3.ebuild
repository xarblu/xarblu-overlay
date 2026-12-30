# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

# shellcheck shell=bash
# shellcheck disable=SC2034

EAPI=8

CRATES="
	allocator-api2@0.2.21
	bitflags@2.11.0
	cassowary@0.3.0
	castaway@0.2.4
	cfg-if@1.0.4
	compact_str@0.7.1
	core-foundation-sys@0.8.7
	crossbeam-deque@0.8.6
	crossbeam-epoch@0.9.18
	crossbeam-utils@0.8.21
	crossterm@0.27.0
	crossterm_winapi@0.9.1
	directories@5.0.1
	dirs-sys@0.4.1
	either@1.15.0
	equivalent@1.0.2
	errno@0.3.14
	foldhash@0.1.5
	getrandom@0.2.17
	hashbrown@0.15.5
	hashbrown@0.16.1
	heck@0.5.0
	indexmap@2.13.1
	itertools@0.12.1
	itertools@0.13.0
	itoa@1.0.18
	lexopt@0.3.2
	libc@0.2.184
	libredox@0.1.15
	lock_api@0.4.14
	log@0.4.29
	lru@0.12.5
	memchr@2.8.0
	mio@0.8.11
	ntapi@0.4.3
	once_cell@1.21.4
	option-ext@0.2.0
	parking_lot@0.12.5
	parking_lot_core@0.9.12
	paste@1.0.15
	ppv-lite86@0.2.21
	proc-macro2@1.0.106
	quote@1.0.45
	rand@0.8.5
	rand_chacha@0.3.1
	rand_core@0.6.4
	ratatui@0.26.3
	rayon-core@1.13.0
	rayon@1.11.0
	redox_syscall@0.5.18
	redox_users@0.4.6
	rustversion@1.0.22
	ryu@1.0.23
	scopeguard@1.2.0
	serde@1.0.228
	serde_core@1.0.228
	serde_derive@1.0.228
	serde_spanned@0.6.9
	signal-hook-mio@0.2.5
	signal-hook-registry@1.4.8
	signal-hook@0.3.18
	smallvec@1.15.1
	stability@0.2.1
	static_assertions@1.1.0
	strum@0.26.3
	strum_macros@0.26.4
	syn@2.0.117
	sysinfo@0.30.13
	thiserror-impl@1.0.69
	thiserror@1.0.69
	toml@0.8.23
	toml_datetime@0.6.11
	toml_edit@0.22.27
	toml_write@0.1.2
	unicode-ident@1.0.24
	unicode-segmentation@1.13.2
	unicode-truncate@1.1.0
	unicode-width@0.1.14
	wasi@0.11.1+wasi-snapshot-preview1
	winapi-i686-pc-windows-gnu@0.4.0
	winapi-x86_64-pc-windows-gnu@0.4.0
	winapi@0.3.9
	windows-core@0.52.0
	windows-link@0.2.1
	windows-sys@0.48.0
	windows-sys@0.61.2
	windows-targets@0.48.5
	windows-targets@0.52.6
	windows@0.52.0
	windows_aarch64_gnullvm@0.48.5
	windows_aarch64_gnullvm@0.52.6
	windows_aarch64_msvc@0.48.5
	windows_aarch64_msvc@0.52.6
	windows_i686_gnu@0.48.5
	windows_i686_gnu@0.52.6
	windows_i686_gnullvm@0.52.6
	windows_i686_msvc@0.48.5
	windows_i686_msvc@0.52.6
	windows_x86_64_gnu@0.48.5
	windows_x86_64_gnu@0.52.6
	windows_x86_64_gnullvm@0.48.5
	windows_x86_64_gnullvm@0.52.6
	windows_x86_64_msvc@0.48.5
	windows_x86_64_msvc@0.52.6
	winnow@0.7.15
	zerocopy-derive@0.8.48
	zerocopy@0.8.48
"

inherit cargo

DESCRIPTION="System monitor transforming kernel metrics into a living terminal skyline"
HOMEPAGE="https://github.com/5c0/metropolis"
SRC_URI="
	https://github.com/5c0/metropolis/archive/refs/tags/v${PV}.tar.gz -> ${P}.gh.tar.gz
	${CARGO_CRATE_URIS}
"

LICENSE="MIT"
# Dependent crate licenses
LICENSE+="
	Apache-2.0
	Boost-1.0
	MIT
	MPL-2.0
	Unicode-3.0
	ZLIB
"

SLOT="0"
KEYWORDS="~amd64"

QA_FLAGS_IGNORED="usr/bin/${PN}"
