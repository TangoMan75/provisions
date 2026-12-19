#!/bin/bash

## This file is part of TangoMan Provisions package.
##
## Copyright (c) 2026 "Matthias Morin" <mat@tangoman.io>
##
## This source file is subject to the MIT license that is bundled
## with this source code in the file LICENSE.

## remove doom
##
## @category games
## @link     https://www.chocolate-doom.org

CURDIR=$(dirname "$(realpath "${BASH_SOURCE[0]}")")
# shellcheck source=/dev/null
. "${CURDIR}/../tools/src/colors/colors.sh"

#--------------------------------------------------

APP_NAME=doom
PACKAGE_NAME=chocolate-doom
DESKTOP=org.chocolate_doom.Doom.desktop

#--------------------------------------------------

_alert_danger "Remove ${APP_NAME}"

#--------------------------------------------------

_echo_warning 'Remove Chocolate Doom engine and shareware game data\n'

_echo_info "sudo apt-get remove --assume-yes \"${PACKAGE_NAME}\" doom-wad-shareware\n"
sudo apt-get remove --assume-yes "${PACKAGE_NAME}" doom-wad-shareware

#--------------------------------------------------

_echo_info 'sudo apt-get --assume-yes autoremove\n'
sudo apt-get --assume-yes autoremove

#--------------------------------------------------

# game data packages built with game-data-packager are user provided,
# remove them manually with: sudo apt-get remove doom-wad
_echo_warning 'Doom retail game data packages were left untouched\n'

#--------------------------------------------------

# remove desktop shortcut
_echo_info "rm -f \"$(xdg-user-dir DESKTOP)\"/\"${DESKTOP}\"\n"
rm -f "$(xdg-user-dir DESKTOP)"/"${DESKTOP}"
