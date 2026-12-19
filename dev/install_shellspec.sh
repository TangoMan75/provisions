#!/bin/bash

## This file is part of TangoMan Provisions package.
##
## Copyright (c) 2026 "Matthias Morin" <mat@tangoman.io>
##
## This source file is subject to the MIT license that is bundled
## with this source code in the file LICENSE.

## shellspec
##
## full-featured BDD unit testing framework for dash, bash, ksh, zsh and all POSIX shells
## with code coverage, mocking, parameterized tests and parallel execution
##
## ```
## # initialize project (creates .shellspec and spec/spec_helper.sh)
## shellspec --init
##
## # run specs
## shellspec
## ```
##
## @category dev
## @link     https://shellspec.info
## @link     https://github.com/shellspec/shellspec
## @link     https://github.com/shellspec/shellspec#installation

CURDIR=$(dirname "$(realpath "${BASH_SOURCE[0]}")")
# shellcheck source=/dev/null
. "${CURDIR}/../tools/src/colors/colors.sh"

#--------------------------------------------------

APP_NAME=shellspec
URL=https://git.io/shellspec
PREFIX="${HOME}/.local"
DESTINATION="${PREFIX}/bin"
INSTALL_DIR="${PREFIX}/lib/${APP_NAME}"

#--------------------------------------------------

if [ ! -x "$(command -v sh)" ]; then
    _echo_danger "error: \"$(basename "${0}")\" requires sh\n"
    exit 1
fi

if [ ! -x "$(command -v curl)" ] && [ ! -x "$(command -v wget)" ]; then
    _echo_danger 'error: Neither curl nor wget is available for downloading files.\n'
    exit 1
fi

#--------------------------------------------------

_alert_primary "Install ${APP_NAME}"

#--------------------------------------------------

# download the web installer to a temporary file
TEMP_DIR=$(mktemp -d)
INSTALLER="${TEMP_DIR}/install.sh"
trap 'rm -rf "${TEMP_DIR}"' EXIT

if [ -x "$(command -v curl)" ]; then
    _echo_info "curl -fsSL \"${URL}\" -o \"${INSTALLER}\"\n"
    curl -fsSL "${URL}" -o "${INSTALLER}"

elif [ -x "$(command -v wget)" ]; then
    _echo_info "wget -q \"${URL}\" -O \"${INSTALLER}\"\n"
    wget -q "${URL}" -O "${INSTALLER}"
fi

#--------------------------------------------------

# make sure the download is a shell script and not an error page
if [ ! -s "${INSTALLER}" ] || head -n 1 "${INSTALLER}" | grep -q '<!DOCTYPE html>'; then
    _echo_danger 'error: Downloaded installer is invalid or not found.\n'
    exit 1
fi

#--------------------------------------------------

# --yes skips the interactive prompts, and installs the latest release by default
_echo_info "sh \"${INSTALLER}\" --prefix \"${PREFIX}\" --yes\n"
sh "${INSTALLER}" --prefix "${PREFIX}" --yes

#--------------------------------------------------

if [ ! -x "${DESTINATION}/${APP_NAME}" ]; then
    _echo_danger "error: ${APP_NAME} was not installed to \"${DESTINATION}\"\n"
    exit 1
fi

#--------------------------------------------------

_echo_success "${APP_NAME} installed in \"${INSTALL_DIR}\"\n"

#--------------------------------------------------

# check PATH and provide instructions
if ! echo "${PATH}" | grep -q "${DESTINATION}"; then
    _echo_warning "${DESTINATION} is not in your PATH\n"
    _echo_info "To use ${APP_NAME} from anywhere, add the following to your shell profile:\n\n"
    _echo_warning "  export PATH=\"\$PATH:${DESTINATION}\"\n\n"
    _echo_info 'For bash, add it to ~/.bashrc or ~/.bash_profile\n'
    _echo_info 'For zsh, add it to ~/.zshrc\n'
    _echo_info "For fish, run: fish_add_path ${DESTINATION}\n"
fi
