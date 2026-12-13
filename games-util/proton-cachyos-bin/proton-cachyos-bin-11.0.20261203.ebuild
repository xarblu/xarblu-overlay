# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

# shellcheck shell=bash
# shellcheck disable=SC2034

EAPI=8

MY_PN="proton-cachyos"
MY_PV="$(ver_cut 1-2)-$(ver_cut 3)"
MY_P="${MY_PN}-${MY_PV}-slr"

DESCRIPTION="Custom distribution of Valves Proton from CachyOS"
HOMEPAGE="https://github.com/CachyOS/proton-cachyos"

setup_globals() {
	# if all these cpu flags are present fetch the v3 version
	# (see https://en.wikipedia.org/wiki/X86-64#Microarchitecture_levels
	# and /var/db/repos/gentoo/profiles/arch/amd64/use.mask)
	local -a cpu_flags_x86_64_v3=(
		# v2
		cpu_flags_x86_popcnt
		cpu_flags_x86_sse3
		cpu_flags_x86_sse4_1
		cpu_flags_x86_sse4_2
		cpu_flags_x86_ssse3
		# v3
		cpu_flags_x86_avx
		cpu_flags_x86_avx2
		cpu_flags_x86_bmi1
		cpu_flags_x86_bmi2
		cpu_flags_x86_f16c
		cpu_flags_x86_fma3
	)

	local base="https://github.com/CachyOS/proton-cachyos/releases/download/cachyos-${MY_PV}-slr/${MY_P}"
	local x86_64="${base}-x86_64"
	local x86_64_v3="${base}-x86_64_v3"
	local arm64="${base}-arm64"
	local ext="tar.xz"
	local flag

	IUSE+="amd64 arm64 ${cpu_flags_x86_64_v3[*]} llvm"

	# -- amd64 --
	SRC_URI+="amd64? ("

	# -- x86_64_v3 --
	for flag in "${cpu_flags_x86_64_v3[@]}"; do
		SRC_URI+=" ${flag}? ("
	done

	SRC_URI+="
		!llvm? ( ${x86_64_v3}.${ext} )
		llvm? ( ${x86_64_v3}-llvm.${ext} )
	"

	for flag in "${cpu_flags_x86_64_v3[@]}"; do
		SRC_URI+=" )"
	done
	# -- x86_64_v3 --

	# -- x86_64 --
	for flag in "${cpu_flags_x86_64_v3[@]}"; do
		SRC_URI+="
			!${flag}? (
				!llvm? ( ${x86_64}.${ext} )
				llvm? ( ${x86_64}-llvm.${ext} )
			)
		"
	done
	# -- x86_64 --

	SRC_URI+=" )"
	# -- amd64 --

	# -- arm64 --
	SRC_URI+=" arm64? ( ${arm64}.${ext} )"
	# -- arm64 --
}
setup_globals

S="${WORKDIR}"

# from dist.LICENSE
LICENSE="LGPL-2.1 ZLIB libpng LGPL-2 OFL-1.1 MIT MPL-2.0"
SLOT="0"
KEYWORDS="-* ~amd64 ~arm64"

PROTON_TAR_PREFIX="${MY_PN}"
PROTON_INST_NAME="${PN%-bin}-portage"
PROTON_USER_SETTINGS="${FILESDIR}/user_settings.py-r1"

inherit proton
