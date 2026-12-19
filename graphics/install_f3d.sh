#!/bin/bash

## This file is part of TangoMan Provisions package.
##
## Copyright (c) 2026 "Matthias Morin" <mat@tangoman.io>
##
## This source file is subject to the MIT license that is bundled
## with this source code in the file LICENSE.

## install f3d
## fast and minimalist 3D viewer
##
## Supports glTF, USD, STL, STEP, PLY, OBJ, FBX and Alembic files, shows
## animations, generates thumbnails and offers real-time physically based
## rendering and raytracing. Fully controllable from the command line.
##
## The Ubuntu package is built without the OpenUSD plugin, download and
## install the official .deb from the GitHub releases instead.
##
## ```
## # example usage
## f3d model.glb
## ```
##
## @category graphics
## @link     https://f3d.app
## @link     https://github.com/f3d-app/f3d

CURDIR=$(dirname "$(realpath "${BASH_SOURCE[0]}")")
# shellcheck source=/dev/null
. "${CURDIR}/../tools/src/colors/colors.sh"

#--------------------------------------------------
# shellcheck source=/dev/null
. "${CURDIR}/../tools/src/git/get_latest_release.sh"

#--------------------------------------------------

PROJECT=f3d
AUTHOR=f3d-app
REPOSITORY=${AUTHOR}/${PROJECT}
APP_NAME="${PROJECT}"
DESKTOP="${APP_NAME}.desktop"

#--------------------------------------------------

VERSION=$(get_latest_release "${REPOSITORY}")
if [ -z "${VERSION}" ]; then
    VERSION=4.0.1
fi

#--------------------------------------------------

REMOTE_FILE="F3D-${VERSION}-Linux-x86_64.deb"

#--------------------------------------------------

_alert_primary "Install ${APP_NAME} v${VERSION}"

#--------------------------------------------------

# Check for required commands
REQUIRED_COMMANDS=(dpkg)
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
    _echo_danger "error: \"$(basename "${0}")\" only provides a Linux x86_64 package, found \"$(uname -m)\"\n"
    exit 1
fi

#--------------------------------------------------

# Remember the current .zip handler to restore it after installation,
# f3d registers itself as the default handler for application/zip
ZIP_HANDLER=
if [ -x "$(command -v xdg-mime)" ]; then
    ZIP_HANDLER=$(xdg-mime query default application/zip 2>/dev/null)
fi

#--------------------------------------------------

# Download release
URL="https://github.com/${REPOSITORY}/releases/download/v${VERSION}/${REMOTE_FILE}"

#--------------------------------------------------

TEMP_DIR=$(mktemp -d)
_echo_warning "Created temporary directory: ${TEMP_DIR}\n"

#--------------------------------------------------

_echo_warning 'Downloading file to temporary directory\n'

if [ -x "$(command -v curl)" ]; then
    # download latest version from github with curl
    _echo_info "curl -Lf \"${URL}\" -o \"${TEMP_DIR}/${REMOTE_FILE}\"\n"
    curl -Lf "${URL}" -o "${TEMP_DIR}/${REMOTE_FILE}"

elif [ -x "$(command -v wget)" ]; then
    # download latest version from github with wget
    _echo_info "wget -q \"${URL}\" -O \"${TEMP_DIR}/${REMOTE_FILE}\"\n"
    wget -q "${URL}" -O "${TEMP_DIR}/${REMOTE_FILE}"
fi

#--------------------------------------------------

# Ensure the downloaded file is a valid package
if [ ! -s "${TEMP_DIR}/${REMOTE_FILE}" ] || head -n 1 "${TEMP_DIR}/${REMOTE_FILE}" | grep -q "<!DOCTYPE html>"; then
    _echo_danger "error: Downloaded file is invalid or not found.\n"
    rm -rf "${TEMP_DIR}"
    exit 1
fi

#--------------------------------------------------

_echo_info "sudo dpkg --install \"${TEMP_DIR}/${REMOTE_FILE}\"\n"
sudo dpkg --install "${TEMP_DIR}/${REMOTE_FILE}"

#--------------------------------------------------

_echo_warning 'Fix missing dependencies if any\n'

_echo_info 'sudo apt-get install -f --assume-yes\n'
sudo apt-get install -f --assume-yes

#--------------------------------------------------

# Restore the default .zip handler, f3d claims application/zip for its USD plugin
_echo_warning 'Restoring default .zip handler\n'

if [ -x "$(command -v xdg-mime)" ]; then
    # fall back to an installed archive manager if f3d took over
    case "${ZIP_HANDLER}" in
        ''|f3d|f3d-*)
            for desktop in org.gnome.FileRoller.desktop org.gnome.Nautilus.desktop; do
                if [ -f "/usr/share/applications/${desktop}" ]; then
                    ZIP_HANDLER="${desktop}"
                    break
                fi
            done
            ;;
    esac

    if [ -n "${ZIP_HANDLER}" ]; then
        _echo_info "xdg-mime default \"${ZIP_HANDLER}\" application/zip\n"
        xdg-mime default "${ZIP_HANDLER}" application/zip
    else
        _echo_warning 'No archive manager found, skipping .zip handler restore\n'
    fi
fi

#--------------------------------------------------

_echo_warning "Cleaning up temporary files\n"

_echo_info "rm -rf \"${TEMP_DIR}\"\n"
rm -rf "${TEMP_DIR}"

#--------------------------------------------------

# create shortcut on desktop
_echo_info "cp -p \"/usr/share/applications/${DESKTOP}\" \"$(xdg-user-dir DESKTOP)\"\n"
cp -p "/usr/share/applications/${DESKTOP}" "$(xdg-user-dir DESKTOP)"
