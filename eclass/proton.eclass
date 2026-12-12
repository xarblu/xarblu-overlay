# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

# shellcheck shell=bash
# shellcheck disable=SC2034

# @ECLASS: proton.eclass
# @MAINTAINER:
# Xarblu <xarblu@protonmail.com>
# @AUTHOR:
# Xarblu <xarblu@protonmail.com>
# @SUPPORTED_EAPIS: 8
# @BLURB: Common helpers to install Proton to Steam's system compatibilitytools.d
# @DESCRIPTION:
# This eclass provides helpers to install Proton versions
# to Steam's system compatibilitytools.d directory.
# Note that this eclass is currently intended to only
# install binaries to be used with the Steam Linux Runtime.

case ${EAPI} in
	8) ;;
	*) die "${ECLASS}: EAPI ${EAPI:-0} not supported" ;;
esac

if [[ ! ${_PROTON_ECLASS} ]]; then
_PROTON_ECLASS=1

inherit linux-info

IUSE="+ntsync"

# This Proton build is intended to run inside a
# Steam runtime container, not standalone.
# (Potentially via UMU in the future but that isn't packaged yet.)
RDEPEND="games-util/steam-launcher[steamruntime(+)]"

# prebuilt binary meant for the steam runtime container
# so we don't actually require any system libs
QA_PREBUILT="*"
REQUIRES_EXCLUDE="*"

# @ECLASS_VARIABLE: PROTON_TAR_PREFIX
# @PRE_INHERIT
# @DEFAULT_UNSET
# @REQUIRED
# @DESCRIPTION:
# Name of the Proton release as in it's compatibilitytool.vdf file.
# Will be replaced with PROTON_INST_NAME.
# "Proton-GE" will match any string (enclosed in double quotes)
# in compatibilitytool.vdf starting with this prefix.
[[ -n "${PROTON_TAR_PREFIX}" ]] || die "PROTON_TAR_PREFIX is required"

# @ECLASS_VARIABLE: PROTON_INST_NAME
# @PRE_INHERIT
# @DEFAULT_UNSET
# @REQUIRED
# @DESCRIPTION:
# Name under which the Proton version will be installed.
# This should not contain any version information or
# Steam will treat it as a new Proton with every update.
[[ -n "${PROTON_INST_NAME}" ]] || die "PROTON_INST_NAME is required"

# @ECLASS_VARIABLE: PROTON_USER_SETTINGS
# @PRE_INHERIT
# @DEFAULT_UNSET
# @REQUIRED
# @DESCRIPTION:
# user_settings.py file to install and symlink to
# /etc/proton/${PROTON_INST_NAME}/user_settings.py
[[ -n "${PROTON_USER_SETTINGS}" ]] || die "PROTON_USER_SETTINGS is required"

# @FUNCTION: proton_pkg_setup
# @DESCRIPTION:
# Unpack tarball and normalize name
proton_pkg_setup() {
	if use ntsync; then
		local CONFIG_CHECK="~NTSYNC"
		linux-info_pkg_setup
	fi
}

# @FUNCTION: proton_src_prepare
# @DESCRIPTION:
# Normalize name of the archive
proton_src_prepare() {
	local nullglob
	local -a unpacked

	# there should only ever be a single archive unpacked - the proton archive
	nullglob="$(shopt -p nullglob)"
	unpacked=( "${WORKDIR}"/* )
	(( ${#unpacked[@]} == 1 )) || die "Expected exactly 1 extracted archive, found: ${unpacked[*]}"
	${nullglob}

	einfo "Normalizing ${unpacked[0]} to ${PROTON_INST_NAME}"
	mv -v "${unpacked[0]}" "${WORKDIR}/${PROTON_INST_NAME}" || die
	sed -i -e "s/\"${PROTON_TAR_PREFIX}[^\"]*\"/\"${PROTON_INST_NAME}\"/g" \
		"${WORKDIR}/${PROTON_INST_NAME}/compatibilitytool.vdf" || die

	default
}

# @FUNCTION: proton_src_install
# @DESCRIPTION:
# Install to compatibilitytools.d
proton_src_install() {
	local compatd="/usr/share/steam/compatibilitytools.d"

	dodir "${compatd}"

	# mv to preserve mode
	mv "${WORKDIR}/${PROTON_INST_NAME}" "${ED}/${compatd}/${PROTON_INST_NAME}" || die
	fowners -R root:root "${compatd}/${PROTON_INST_NAME}"

	# user_settings.py
	insinto "/etc/proton/${PROTON_INST_NAME}"
	newins "${PROTON_USER_SETTINGS}" user_settings.py
	dosym -r "/etc/proton/${PROTON_INST_NAME}/user_settings.py" "${compatd}/${PROTON_INST_NAME}/user_settings.py"

	# ntsync
	if use ntsync; then
		insinto /etc/modules-load.d
		newins - "${PN}-ntsync.conf" <<-EOF
		ntsync
		EOF

		insinto /etc/security/limits.d
		newins - "26-${PN}-steam-nofile.conf" <<-EOF
		*               hard    nofile             524288
		EOF
	fi
}

# @FUNCTION: proton_pkg_postinst
# @DESCRIPTION:
# Print where user_settings.py was installed
proton_pkg_postinst() {
	elog "user_settings.py was installed to /etc/proton/${PROTON_INST_NAME}/user_settings.py"
}

EXPORT_FUNCTIONS pkg_setup src_prepare src_install pkg_postinst

fi
