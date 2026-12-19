#!/bin/bash

## This file is part of TangoMan Provisions package.
##
## Copyright (c) 2026 "Matthias Morin" <mat@tangoman.io>
##
## This source file is subject to the MIT license that is bundled
## with this source code in the file LICENSE.

## Doom
##
## Genre-defining first person shooter from id Software, running on the
## Chocolate Doom source port which closely reproduces the original DOS
## release.
## This script installs the engine, the shareware game data and the game
## data packager from the Debian/Ubuntu repositories.
##
## ```
## # install the retail game data from a Doom installation or CD-ROM
## game-data-packager --install doom /path/to/doom
##
## # configure keyboard
## chocolate-doom-setup
## ```
##
## @category games
## @link     https://www.chocolate-doom.org
## @link     https://wiki.debian.org/Games/GameDataPackager

CURDIR=$(dirname "$(realpath "${BASH_SOURCE[0]}")")
# shellcheck source=/dev/null
. "${CURDIR}/../tools/src/colors/colors.sh"

#--------------------------------------------------

APP_NAME=doom
PACKAGE_NAME=chocolate-doom
DESKTOP=org.chocolate_doom.Doom.desktop

# retail game data is installed by game-data-packager, not by the engine
GAME_DATA=/usr/share/games/doom/doom.wad

#--------------------------------------------------

_alert_primary "Install ${APP_NAME}"

#--------------------------------------------------

# the shareware game data lives in the multiverse component
if ! apt-cache policy doom-wad-shareware | grep -q 'Candidate: [0-9]'; then
    _echo_danger "error: \"$(basename "${0}")\" requires the multiverse repository\n"
    _echo_info "sudo add-apt-repository multiverse && sudo apt-get update\n"
    exit 1
fi

#--------------------------------------------------

_echo_warning 'Install Chocolate Doom engine and shareware game data\n'

_echo_info "sudo apt-get install --assume-yes \"${PACKAGE_NAME}\" doom-wad-shareware game-data-packager\n"
sudo apt-get install --assume-yes "${PACKAGE_NAME}" doom-wad-shareware game-data-packager

#--------------------------------------------------

if [ -f "${GAME_DATA}" ]; then
    _echo_success "Found Doom game data: ${GAME_DATA}\n"
else
    _echo_warning 'Retail Doom game data is not installed\n'
    _echo_info 'game-data-packager --install doom /path/to/doom\n'
    _echo_info 'chocolate-doom -iwad /usr/share/games/doom/doom1.wad\n'
fi

#--------------------------------------------------

# create shortcut on desktop
_echo_warning 'Create shortcut on desktop\n'

_echo_info "cp -p \"/usr/share/applications/${DESKTOP}\" \"$(xdg-user-dir DESKTOP)\"\n"
cp -p "/usr/share/applications/${DESKTOP}" "$(xdg-user-dir DESKTOP)"
