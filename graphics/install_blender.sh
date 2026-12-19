#!/bin/bash

## This file is part of TangoMan Provisions package.
##
## Copyright (c) 2026 "Matthias Morin" <mat@tangoman.io>
##
## This source file is subject to the MIT license that is bundled
## with this source code in the file LICENSE.

## install blender
## free and open-source 3D creation suite for modeling, sculpting, animation,
## rendering, compositing, motion tracking and video editing
##
## The Ubuntu package is built without OpenUSD, so .usd, .usda, .usdc and
## .usdz files can neither be imported nor exported from it. Universal Scene
## Description is a compile time feature, no add-on provides it.
##
## This script installs the official release build, which ships OpenUSD, into
## the user home directory and symlinks it into ~/.local/bin
##
## ```
## # example usage
## blender model.usdz
## ```
##
## @category graphics
## @link     https://www.blender.org
## @link     https://en.wikipedia.org/wiki/Blender_(software)

CURDIR=$(dirname "$(realpath "${BASH_SOURCE[0]}")")
# shellcheck source=/dev/null
. "${CURDIR}/../tools/src/colors/colors.sh"

#--------------------------------------------------

PROJECT=blender
APP_NAME="${PROJECT}"
DESKTOP_FILE="${APP_NAME}.desktop"

DESTINATION="${HOME}/.local/share/${APP_NAME}"
BINDIR="${HOME}/.local/bin"
APPLICATIONS="${HOME}/.local/share/applications"
ICONS="${HOME}/.local/share/icons"

DEFAULT_VERSION=5.3.1
RELEASE_URL="https://download.blender.org/release"

#--------------------------------------------------

# Read the release index and return the latest published version, or nothing
# when the release server cannot be reached
function get_latest_version() {
    local INDEX SERIES VERSION

    if [ -x "$(command -v curl)" ]; then
        INDEX=$(curl -fsSL "${RELEASE_URL}/")
    else
        INDEX=$(wget -qO- "${RELEASE_URL}/")
    fi

    SERIES=$(echo "${INDEX}" | grep -oE 'Blender[0-9]+\.[0-9]+/' | tr -d '/' | sort -V | tail -n 1)
    if [ -z "${SERIES}" ]; then
        return 0
    fi

    if [ -x "$(command -v curl)" ]; then
        INDEX=$(curl -fsSL "${RELEASE_URL}/${SERIES}/")
    else
        INDEX=$(wget -qO- "${RELEASE_URL}/${SERIES}/")
    fi

    VERSION=$(echo "${INDEX}" | grep -oE 'blender-[0-9]+\.[0-9]+\.[0-9]+-linux-x64\.tar\.xz' | sed -e 's/^blender-//' -e 's/-linux-x64\.tar\.xz$//' | sort -V | tail -n 1)

    echo "${VERSION}"
}

#--------------------------------------------------

_alert_primary "Install ${APP_NAME}"

#--------------------------------------------------

# Check for required commands
REQUIRED_COMMANDS=(tar xz)
for cmd in "${REQUIRED_COMMANDS[@]}"; do
    if ! command -v "${cmd}" &> /dev/null; then
        _echo_danger "error: \"$(basename "${0}")\" requires ${cmd}, try: 'sudo apt-get install -y ${cmd}'\n"
        exit 1
    fi
done

if [ ! -x "$(command -v curl)" ] && [ ! -x "$(command -v wget)" ]; then
    _echo_danger "error: \"$(basename "${0}")\" requires curl or wget, try: 'sudo apt-get install -y curl'\n"
    exit 1
fi

#--------------------------------------------------

if [ "$(uname -m)" != "x86_64" ]; then
    _echo_danger "error: \"$(basename "${0}")\" only provides a Linux x86_64 build, found \"$(uname -m)\"\n"
    exit 1
fi

#--------------------------------------------------

VERSION=$(get_latest_version)
if [ -z "${VERSION}" ]; then
    VERSION="${DEFAULT_VERSION}"
    _echo_warning "warning: Could not resolve the latest release, falling back to v${VERSION}\n"
fi

#--------------------------------------------------

# Blender x.y.z releases live in a Blenderx.y directory
REMOTE_FILE="${APP_NAME}-${VERSION}-linux-x64.tar.xz"
URL="${RELEASE_URL}/Blender${VERSION%.*}/${REMOTE_FILE}"
CHECKSUM_URL="${RELEASE_URL}/Blender${VERSION%.*}/${APP_NAME}-${VERSION}.sha256"

TARGET="${DESTINATION}/${APP_NAME}-${VERSION}-linux-x64"
BINARY="${TARGET}/${APP_NAME}"

#--------------------------------------------------

if [ -x "${BINARY}" ]; then
    _echo_success "${APP_NAME} v${VERSION} is already installed\n"

else
    TEMP_DIR=$(mktemp -d)
    _echo_warning "Created temporary directory: ${TEMP_DIR}\n"

    _echo_warning 'Downloading file to temporary directory\n'

    if [ -x "$(command -v curl)" ]; then
        _echo_info "curl -Lf \"${URL}\" -o \"${TEMP_DIR}/${REMOTE_FILE}\"\n"
        curl -Lf "${URL}" -o "${TEMP_DIR}/${REMOTE_FILE}"

    elif [ -x "$(command -v wget)" ]; then
        _echo_info "wget -q \"${URL}\" -O \"${TEMP_DIR}/${REMOTE_FILE}\"\n"
        wget -q "${URL}" -O "${TEMP_DIR}/${REMOTE_FILE}"
    fi

    # Ensure the downloaded file is a valid archive
    if [ ! -s "${TEMP_DIR}/${REMOTE_FILE}" ] || head -n 1 "${TEMP_DIR}/${REMOTE_FILE}" | grep -q "<!DOCTYPE html>"; then
        _echo_danger "error: Downloaded file is invalid or not found.\n"
        rm -rf "${TEMP_DIR}"
        exit 1
    fi

    # Verify the checksum published next to the release
    if [ -x "$(command -v sha256sum)" ]; then
        if [ -x "$(command -v curl)" ]; then
            CHECKSUM=$({ curl -fsSL "${CHECKSUM_URL}" || true; } | awk -v file="${REMOTE_FILE}" '$2 == file { print $1 }')
        else
            CHECKSUM=$({ wget -qO- "${CHECKSUM_URL}" || true; } | awk -v file="${REMOTE_FILE}" '$2 == file { print $1 }')
        fi

        if [ -z "${CHECKSUM}" ]; then
            _echo_warning "warning: No checksum found for \"${REMOTE_FILE}\", skipping verification\n"

        else
            _echo_info "echo \"${CHECKSUM}  ${TEMP_DIR}/${REMOTE_FILE}\" | sha256sum --check --status\n"
            if ! echo "${CHECKSUM}  ${TEMP_DIR}/${REMOTE_FILE}" | sha256sum --check --status; then
                _echo_danger "error: Checksum verification failed for \"${REMOTE_FILE}\"\n"
                rm -rf "${TEMP_DIR}"
                exit 1
            fi
        fi
    fi

    _echo_info "mkdir -p \"${DESTINATION}\"\n"
    mkdir -p "${DESTINATION}"

    _echo_info "tar -xf \"${TEMP_DIR}/${REMOTE_FILE}\" -C \"${DESTINATION}\"\n"
    tar -xf "${TEMP_DIR}/${REMOTE_FILE}" -C "${DESTINATION}"

    _echo_info "rm -rf \"${TEMP_DIR}\"\n"
    rm -rf "${TEMP_DIR}"

    if [ ! -x "${BINARY}" ]; then
        _echo_danger "error: Failed to extract \"${REMOTE_FILE}\"\n"
        exit 1
    fi
fi

#--------------------------------------------------

# Remove previously installed versions
for DIR in "${DESTINATION}/${APP_NAME}"-*-linux-x64; do
    [ -d "${DIR}" ] || continue
    [ "${DIR}" = "${TARGET}" ] && continue

    _echo_info "rm -rf \"${DIR}\"\n"
    rm -rf "${DIR}"
done

#--------------------------------------------------

_echo_info "mkdir -p \"${BINDIR}\"\n"
mkdir -p "${BINDIR}"

_echo_info "ln -sf \"${BINARY}\" \"${BINDIR}/${APP_NAME}\"\n"
ln -sf "${BINARY}" "${BINDIR}/${APP_NAME}"

#--------------------------------------------------

# Register the desktop entry shipped with the release
if [ -f "${TARGET}/${DESKTOP_FILE}" ]; then
    _echo_info "mkdir -p \"${APPLICATIONS}\"\n"
    mkdir -p "${APPLICATIONS}"

    _echo_info "cp -f \"${TARGET}/${DESKTOP_FILE}\" \"${APPLICATIONS}/${DESKTOP_FILE}\"\n"
    cp -f "${TARGET}/${DESKTOP_FILE}" "${APPLICATIONS}/${DESKTOP_FILE}"

    # Upstream desktop entry expects blender to be on PATH
    _echo_info "sed -i \"s|^Exec=.*|Exec=${BINARY} %f|\" \"${APPLICATIONS}/${DESKTOP_FILE}\"\n"
    sed -i "s|^Exec=.*|Exec=${BINARY} %f|" "${APPLICATIONS}/${DESKTOP_FILE}"

    # Upstream desktop entry ships an icon name only
    if [ -f "${TARGET}/${APP_NAME}.svg" ]; then
        _echo_info "mkdir -p \"${ICONS}\"\n"
        mkdir -p "${ICONS}"

        _echo_info "cp -f \"${TARGET}/${APP_NAME}.svg\" \"${ICONS}/${APP_NAME}.svg\"\n"
        cp -f "${TARGET}/${APP_NAME}.svg" "${ICONS}/${APP_NAME}.svg"

        _echo_info "sed -i \"s|^Icon=.*|Icon=${ICONS}/${APP_NAME}.svg|\" \"${APPLICATIONS}/${DESKTOP_FILE}\"\n"
        sed -i "s|^Icon=.*|Icon=${ICONS}/${APP_NAME}.svg|" "${APPLICATIONS}/${DESKTOP_FILE}"
    fi

    if [ -x "$(command -v update-desktop-database)" ]; then
        _echo_info "update-desktop-database \"${APPLICATIONS}\"\n"
        update-desktop-database "${APPLICATIONS}"
    fi

    # Create shortcut on desktop
    if [ -d "$(xdg-user-dir DESKTOP 2>/dev/null)" ]; then
        _echo_info "cp -p \"${APPLICATIONS}/${DESKTOP_FILE}\" \"$(xdg-user-dir DESKTOP)\"\n"
        cp -p "${APPLICATIONS}/${DESKTOP_FILE}" "$(xdg-user-dir DESKTOP)"
    fi
fi

#--------------------------------------------------

_echo_warning 'Verify OpenUSD support\n'

_echo_info "\"${BINARY}\" -b --factory-startup --python-expr \"import _usd\"\n"
if "${BINARY}" -b --factory-startup --python-expr "import _usd" &> /dev/null; then
    _echo_success 'OpenUSD is available: .usd, .usda, .usdc and .usdz can be imported and exported\n'
else
    _echo_danger "error: \"${APP_NAME}\" was built without OpenUSD\n"
fi

#--------------------------------------------------

case ":${PATH}:" in
    *":${BINDIR}:"*) ;;
    *)
        _echo_warning "warning: \"${BINDIR}\" is not in PATH, add it with: export PATH=\"${BINDIR}:\${PATH}\"\n"
        ;;
esac

#--------------------------------------------------

if dpkg -s "${APP_NAME}" 2>/dev/null | grep -q 'Status: install ok installed'; then
    _echo_warning "warning: The Ubuntu \"${APP_NAME}\" package is also installed and is built without OpenUSD\n"
    _echo_warning "warning: Remove it so \"${APP_NAME}\" resolves to the official build: sudo apt-get remove --assume-yes \"${APP_NAME}\"\n"
fi

#--------------------------------------------------

_alert_success "Install ${APP_NAME} v${VERSION} complete"
