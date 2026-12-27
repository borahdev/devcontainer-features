#!/bin/bash
set -e

source dev-container-features-test-lib

check "infisical binary on PATH" bash -c "command -v infisical"
check "infisical version is 0.46.4" bash -c "infisical --version | grep -qF '0.46.4'"
check "config directory resolves into the volume" bash -c '[ "$(readlink -f ~/.infisical)" = /var/lib/infisical/config ]'
check "keyring directory resolves into the volume" bash -c '[ "$(readlink -f ~/infisical-keyring)" = /var/lib/infisical/keyring ]'
check "config directory is writable" bash -c 'f="$(mktemp -p ~/.infisical/)" && rm "$f"'
check "keyring directory is writable" bash -c 'f="$(mktemp -p ~/infisical-keyring/)" && rm "$f"'
check "GODEBUG is netedns0=0" bash -c '[ "$GODEBUG" = netedns0=0 ]'

reportResults
