#!/bin/bash

## This file is part of TangoMan Provisions package.
##
## Copyright (c) 2026 "Matthias Morin" <mat@tangoman.io>
##
## This source file is subject to the MIT license that is bundled
## with this source code in the file LICENSE.

## remove fd
##
## @category   cli
## @link       https://github.com/sharkdp/fd

CURDIR=$(dirname "$(realpath "${BASH_SOURCE[0]}")")
# shellcheck source=/dev/null
. "${CURDIR}/../tools/src/colors/colors.sh"

#--------------------------------------------------

APP_NAME=fd-find
FD_LAUNCHER="/usr/local/bin/fd"

#--------------------------------------------------

_alert_danger "Remove ${APP_NAME}"

#--------------------------------------------------

_echo_info "sudo apt-get remove -y \"${APP_NAME}\"\n"
sudo apt-get remove -y "${APP_NAME}"

#--------------------------------------------------

_echo_info 'sudo apt-get --assume-yes autoremove\n'
sudo apt-get --assume-yes autoremove

#--------------------------------------------------

# Remove the "fd" launcher (or its legacy symlink) installed by install_fd.sh
if [ -L "${FD_LAUNCHER}" ] \
    || { [ -f "${FD_LAUNCHER}" ] && grep -q "This file is part of TangoMan Provisions package" "${FD_LAUNCHER}" 2>/dev/null; }; then
    _echo_warning "Remove \"${FD_LAUNCHER}\" launcher\n"

    _echo_info "sudo rm -f \"${FD_LAUNCHER}\"\n"
    sudo rm -f "${FD_LAUNCHER}"
fi
