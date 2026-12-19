#!/bin/bash

## This file is part of TangoMan Provisions package.
##
## Copyright (c) 2026 "Matthias Morin" <mat@tangoman.io>
##
## This source file is subject to the MIT license that is bundled
## with this source code in the file LICENSE.

## Quake III Arena
##
## Arena-based first person shooter from id Software, running on the
## open source ioquake3 engine.
## This script installs the engine, the launcher and the game data
## packager from the Debian/Ubuntu multiverse repository. When a retail
## pak0.pk3 is available, it also installs the complete 1.32 data set.
##
## A full 1.32 installation needs baseq3/pak0.pk3 through pak8.pk3:
## pak0.pk3 comes from retail data (CD-ROM, Steam or GOG), while
## pak1.pk3 through pak8.pk3 come from the 1.32b point release.
##
## The Debian/Ubuntu launcher falls back to demo mode
## unless all nine paks are present in one of these directories:
## - /usr/share/games/quake3-data/baseq3
## - /usr/lib/ioquake3/baseq3
##
## Demo mode uses com_basegame demoq3 and therefore searches
## ~/.q3ademo/demoq3/
##
## ```
## # install from a Quake III Arena installation or CD-ROM
## ./install_quake3.sh ~/Games/Quake3
## ```
##
## Linux 1.32b point release:
## https://archive.org/download/quake3-patches/Files/Patches/Point%20Release%201.32b/linuxq3apoint-1.32b-3.x86.run
## https://ftp.idsoftware.com/idstuff/quake3/linux/linuxq3apoint-1.32b-3.x86.run
##
## @category games
## @link     https://ioquake3.org
## @link     https://wiki.debian.org/Games/GameDataPackager

CURDIR=$(dirname "$(realpath "${BASH_SOURCE[0]}")")
# shellcheck source=/dev/null
. "${CURDIR}/../tools/src/colors/colors.sh"

#--------------------------------------------------

APP_NAME=quake3
DESKTOP="${APP_NAME}.desktop"

# optional first argument: Quake 3 installation directory or pak0.pk3
GAME_SOURCE=${1:-"$HOME/Games/Quake3"}

#--------------------------------------------------

_alert_primary "Install ${APP_NAME}"

#--------------------------------------------------

# the launcher lives in the multiverse component
if ! apt-cache policy "${APP_NAME}" | grep -q 'Candidate: [0-9]'; then
    _echo_danger "error: \"$(basename "${0}")\" requires the multiverse repository\n"
    _echo_info "sudo add-apt-repository multiverse && sudo apt-get update\n"
    exit 1
fi

#--------------------------------------------------

# install the engine and the game data packager explicitly, so apt does not
# pull the legacy quake3-data CD-ROM installer to satisfy the launcher
_echo_warning 'Install ioquake3 engine and game-data-packager\n'

_echo_info 'sudo apt-get install --assume-yes ioquake3 game-data-packager\n'
sudo apt-get install --assume-yes ioquake3 game-data-packager

#--------------------------------------------------

_echo_warning 'Install Quake III Arena launcher\n'

_echo_info "sudo apt-get install --assume-yes \"${APP_NAME}\"\n"
sudo apt-get install --assume-yes "${APP_NAME}"

#--------------------------------------------------

# create shortcut on desktop
_echo_warning 'Create shortcut on desktop\n'

_echo_info "cp -p \"/usr/share/applications/${DESKTOP}\" \"$(xdg-user-dir DESKTOP)\"\n"
cp -p "/usr/share/applications/${DESKTOP}" "$(xdg-user-dir DESKTOP)"

#--------------------------------------------------

DATA_COMPLETE=1

for pak in "${PAK_FILES[@]}"; do
    if [ ! -f "${GAME_SOURCE}/${pak}" ]; then
        DATA_COMPLETE=0
    fi
done

if [ "${DATA_COMPLETE}" -eq 0 ]; then
    _echo_warning 'Quake III Arena retail data is incomplete or missing\n'

    return 1
fi

_echo_success "Found complete Quake III Arena data set in ${GAME_SOURCE}\n"

_echo_info "game-data-packager --install quake3 \"${GAME_SOURCE}\"\n"
game-data-packager --install quake3 "${GAME_SOURCE}"

_echo_success 'Installed Quake III Arena data in "~/.local/state/Quake3"\n'
_echo_warning 'Copy your qkey and mods there, for example:\n'
_echo_warning '  install -d ~/.local/state/Quake3\n'
_echo_warning '  cp ~/Games/Quake3/qkey ~/.local/state/Quake3/qkey\n'
_echo_warning '  ln -s ~/Games/Quake3/truecombat ~/.local/state/Quake3/\n'
_echo_warning '  ln -s ~/Games/Quake3/truecombat ~/.local/state/Quake3/\n'
_echo_warning 'However you player config can be found here:\n'
_echo_warning '  ~/.config/Quake3/\n'
