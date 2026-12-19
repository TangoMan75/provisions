#!/bin/bash

## This file is part of TangoMan Provisions package.
##
## Copyright (c) 2026 "Matthias Morin" <mat@tangoman.io>
##
## This source file is subject to the MIT license that is bundled
## with this source code in the file LICENSE.

## remove quake3
##
## @category games
## @link     https://ioquake3.org

CURDIR=$(dirname "$(realpath "${BASH_SOURCE[0]}")")
# shellcheck source=/dev/null
. "${CURDIR}/../tools/src/colors/colors.sh"

#--------------------------------------------------

APP_NAME=quake3

#--------------------------------------------------

_alert_danger "Remove ${APP_NAME}"

#--------------------------------------------------

_echo_warning 'Remove Quake III Arena launcher and ioquake3 engine\n'

_echo_info "sudo apt-get remove --assume-yes \"${APP_NAME}\" ioquake3\n"
sudo apt-get remove --assume-yes "${APP_NAME}" ioquake3

#--------------------------------------------------

_echo_warning 'Remove game data packages built with game-data-packager\n'

_echo_info 'sudo apt-get remove --assume-yes quake3-demo-data\n'
sudo apt-get remove --assume-yes quake3-demo-data

#--------------------------------------------------

_echo_info 'sudo apt-get --assume-yes autoremove\n'
sudo apt-get --assume-yes autoremove

# remove quake demo data
_echo_info "rm -rf \"$HOME/.q3ademo\"\n"
rm -rf "$HOME/.q3ademo"

_echo_info 'sudo rm -rf /usr/share/games/quake3-demo-data\n'
sudo rm -rf /usr/share/games/quake3-demo-data

# remove quake data
_echo_info 'sudo rm -rf /usr/lib/quake3\n'
sudo rm -rf /usr/lib/quake3

_echo_info 'sudo rm -rf /usr/share/games/quake3-data\n'
sudo rm -rf /usr/share/games/quake3-data

_echo_info 'sudo rm -rf /usr/share/games/quake3\n'
sudo rm -rf /usr/share/games/quake3

#--------------------------------------------------

# remove desktop shortcut
_echo_info "rm -f \"$(xdg-user-dir DESKTOP)\"/\"${APP_NAME}\".desktop\n"
rm -f "$(xdg-user-dir DESKTOP)"/"${APP_NAME}".desktop

