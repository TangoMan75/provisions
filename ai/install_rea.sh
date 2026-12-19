#!/bin/bash

## This file is part of TangoMan Provisions package.
##
## Copyright (c) 2026 "Matthias Morin" <mat@tangoman.io>
##
## This source file is subject to the MIT license that is bundled
## with this source code in the file LICENSE.

## rea
##
## Reverse Engineer Anything. REA connects coding agents to tools that inspect
## native binaries, JavaScript and Electron apps, .NET assemblies, Android apps,
## websites and firmware, and reports the evidence behind every conclusion.
##
## ```bash
## rea setup
## rea doctor --json
## rea analyze-javascript-application /path/to/app --json
## ```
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

if [ ! -x "$(command -v node)" ]; then
    _echo_danger "error: \"$(basename "${0}")\" requires node, try: 'sudo apt-get install -y nodejs'\n"
    exit 1
fi

#--------------------------------------------------

# REA requires Node.js 22.23.4+, 24.22.1+ or 26.12.1+
NODE_VERSION=$(node --version 2> /dev/null | sed 's/^v//')
IFS=. read -r NODE_MAJOR NODE_MINOR NODE_PATCH <<< "${NODE_VERSION}"
NODE_PATCH=${NODE_PATCH%%[-+]*}

if [[ ! "${NODE_MAJOR}" =~ ^[0-9]+$ ]] || [[ ! "${NODE_MINOR}" =~ ^[0-9]+$ ]] || [[ ! "${NODE_PATCH}" =~ ^[0-9]+$ ]]; then
    _echo_danger "error: unable to read Node.js version, check that 'node' works and is on your PATH\n"
    exit 1
fi

if ! (
    ((NODE_MAJOR == 22 && (NODE_MINOR > 23 || (NODE_MINOR == 23 && NODE_PATCH >= 4)))) ||
    ((NODE_MAJOR == 24 && (NODE_MINOR > 22 || (NODE_MINOR == 22 && NODE_PATCH >= 1)))) ||
    ((NODE_MAJOR == 26 && (NODE_MINOR > 12 || (NODE_MINOR == 12 && NODE_PATCH >= 1)))) ||
    ((NODE_MAJOR > 26))
); then
    _echo_danger "error: REA requires Node.js 22.23.4+, 24.22.1+ or 26.12.1+, found ${NODE_VERSION}\n"
    _echo_warning "hint: upgrade Node.js with 'nvm install 24'\n"
    exit 1
fi

#--------------------------------------------------

_alert_primary "Install ${PACKAGE_NAME}"

#--------------------------------------------------

# Install in the user prefix, matching the official installer on Linux
_echo_info "npm install -g --prefix \"${DESTINATION}\" ${PACKAGE_NAME}\n"
npm install -g --prefix "${DESTINATION}" "${PACKAGE_NAME}"

if [ ! -x "${DESTINATION}/bin/${APP_NAME}" ]; then
    _echo_danger "error: npm did not install \"${APP_NAME}\" in \"${DESTINATION}/bin\"\n"
    exit 1
fi

#--------------------------------------------------

if ! command -v "${APP_NAME}" &> /dev/null; then
    _echo_warning "warning: \"${DESTINATION}/bin\" is not in your PATH, add it with:\n"
    _echo_info "export PATH=\"${DESTINATION}/bin:\${PATH}\"\n"
fi

#--------------------------------------------------

_echo_info "${APP_NAME} --version\n"
"${DESTINATION}/bin/${APP_NAME}" --version

#--------------------------------------------------

# Setup registers the MCP server with the selected agents and backs up their configuration first
_echo_warning "configure REA for your agents with:\n"
_echo_info "${APP_NAME} setup\n"
