#!/bin/bash

## This file is part of TangoMan Provisions package.
##
## Copyright (c) 2026 "Matthias Morin" <mat@tangoman.io>
##
## This source file is subject to the MIT license that is bundled
## with this source code in the file LICENSE.

## remove blender
## removes the official build installed by install_blender.sh, along with its
## desktop entry, and the Ubuntu package when present
##
## @category graphics

CURDIR=$(dirname "$(realpath "${BASH_SOURCE[0]}")")
# shellcheck source=/dev/null
. "${CURDIR}/../tools/src/colors/colors.sh"

#--------------------------------------------------

APP_NAME=blender
DESKTOP_FILE="${APP_NAME}.desktop"

DESTINATION="${HOME}/.local/share/${APP_NAME}"
BINDIR="${HOME}/.local/bin"
APPLICATIONS="${HOME}/.local/share/applications"
ICONS="${HOME}/.local/share/icons"

#--------------------------------------------------

_alert_danger "Remove ${APP_NAME}"

#--------------------------------------------------

# remove symlink
if [ -L "${BINDIR}/${APP_NAME}" ]; then
    _echo_info "rm -f \"${BINDIR}/${APP_NAME}\"\n"
    rm -f "${BINDIR}/${APP_NAME}"
fi

#--------------------------------------------------

# remove official builds
if [ -d "${DESTINATION}" ]; then
    _echo_info "rm -rf \"${DESTINATION}\"\n"
    rm -rf "${DESTINATION}"
fi

#--------------------------------------------------

# remove desktop entry
_echo_info "rm -f \"${APPLICATIONS}/${DESKTOP_FILE}\"\n"
rm -f "${APPLICATIONS}/${DESKTOP_FILE}"

# remove icon
_echo_info "rm -f \"${ICONS}/${APP_NAME}.svg\"\n"
rm -f "${ICONS}/${APP_NAME}.svg"

# remove desktop shortcut if it exists
_echo_info "rm -f \"$(xdg-user-dir DESKTOP)/${DESKTOP_FILE}\"\n"
rm -f "$(xdg-user-dir DESKTOP)/${DESKTOP_FILE}"

#--------------------------------------------------

# remove Ubuntu package if it was installed too
if dpkg -s "${APP_NAME}" 2>/dev/null | grep -q 'Status: install ok installed'; then
    _echo_info "sudo apt-get remove --assume-yes \"${APP_NAME}\"\n"
    sudo apt-get remove --assume-yes "${APP_NAME}"

    _echo_info 'sudo apt-get --assume-yes autoremove\n'
    sudo apt-get --assume-yes autoremove
fi
