#!/bin/bash

## This file is part of TangoMan Provisions package.
##
## Copyright (c) 2026 "Matthias Morin" <mat@tangoman.io>
##
## This source file is subject to the MIT license that is bundled
## with this source code in the file LICENSE.

## remove rea
##
## @category ai
## @link     https://github.com/morluto/rea
## @link     https://rea.tools
## @link     https://www.npmjs.com/package/rea-agents

CURDIR=$(dirname "$(realpath "${BASH_SOURCE[0]}")")
# shellcheck source=/dev/null
. "${CURDIR}/../tools/src/colors/colors.sh"

#--------------------------------------------------

APP_NAME=rea
PACKAGE_NAME=rea-agents
DESTINATION="${HOME}/.local"

#--------------------------------------------------

if [ ! -x "$(command -v npm)" ]; then
    _echo_danger "error: \"$(basename "${0}")\" requires npm, try: 'sudo apt-get install -y nodejs npm'\n"
    exit 1
fi

#--------------------------------------------------

_alert_danger "Remove ${PACKAGE_NAME}"

#--------------------------------------------------

# Unregister REA from agent configurations before removing the CLI
if [ -x "${DESTINATION}/bin/${APP_NAME}" ]; then
    _echo_info "${DESTINATION}/bin/${APP_NAME} uninstall\n"
    "${DESTINATION}/bin/${APP_NAME}" uninstall
fi

#--------------------------------------------------

_echo_info "npm uninstall -g --prefix \"${DESTINATION}\" ${PACKAGE_NAME}\n"
npm uninstall -g --prefix "${DESTINATION}" "${PACKAGE_NAME}"

#--------------------------------------------------

# Caches and state under ~/.rea and ${XDG_CACHE_HOME:-$HOME/.cache}/rea are kept, run 'rea uninstall --purge-data' beforehand to remove them
_echo_warning "REA keeps its caches, state and 'rea.json' provider settings\n"
