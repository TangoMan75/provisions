#!/bin/bash

## This file is part of TangoMan Provisions package.
##
## Copyright (c) 2026 "Matthias Morin" <mat@tangoman.io>
##
## This source file is subject to the MIT license that is bundled
## with this source code in the file LICENSE.

## ripgrep
##
## An alternative to the traditional `grep` utility
##
## ```
## # grep with context, sorted by path, case insensitive and OCS-8 hyperlinks
## rg --sort path --ignore-case -C4 --pretty --hyperlink-format default
## ```
##
## @category cli

CURDIR=$(dirname "$(realpath "${BASH_SOURCE[0]}")")
# shellcheck source=/dev/null
. "${CURDIR}/../tools/src/colors/colors.sh"

#--------------------------------------------------

APP_NAME=ripgrep
BINARY=/usr/bin/rg
SYMLINK="/usr/local/bin/${APP_NAME}"

#--------------------------------------------------

_alert_primary "Install ${APP_NAME}"

#--------------------------------------------------

_echo_info "sudo apt-get install --assume-yes \"${APP_NAME}\"\n"
sudo apt-get install --assume-yes "${APP_NAME}"

#--------------------------------------------------

# expose a ripgrep symlink
if [ -x "$(command -v "${BINARY}")" ] && [ ! -e "${SYMLINK}" ]; then
    _echo_warning "Create \"${SYMLINK}\" symlink to ${BINARY}\n"

    _echo_info "sudo ln -sf \"$(command -v "${BINARY}")\" \"${SYMLINK}\"\n"
    sudo ln -sf "$(command -v "${BINARY}")" "${SYMLINK}"
fi
