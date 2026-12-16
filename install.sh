#!/usr/bin/env bash
# Download the signed release installer and its pinned public key.
set -euo pipefail

check_file() {
    local digest
    digest=$(openssl dgst -sha256 -r < "$1")
    if [[ ${digest%% *} != "$2" ]]; then
        printf 'Checksum mismatch for %s. Installation stops.\n' "${1##*/}" >&2
        exit 1
    fi
}

install_sandbox() {
    umask 077
    work=$(mktemp -d "${TMPDIR:-/tmp}/ewe-install.XXXXXXXX")
    trap 'rm -rf -- "$work"' EXIT
    curl -fsSL https://ewe-studios.github.io/ewe-sandbox/install-release.sh -o "$work/install-release.sh"
    curl -fsSL https://raw.githubusercontent.com/ewe-studios/ewe_platform/4ccd0f2fd640090bdf74ce93046aa4f9230b53d5/scripts/sandbox/release-key.pub -o "$work/release-key.pub"
    check_file "$work/install-release.sh" 99dd87ae2ba5e595bfad36e3cdaceedd223b2db25bfeb093a741d0f4574b04da
    check_file "$work/release-key.pub" e2a523d76ad58b315d5704ba69e2fb77cf106d9a78fd01580ba39745d8b2971d
    bash "$work/install-release.sh" --tag agent_sandbox-v0.0.10 "$@"
}

install_sandbox "$@"
