#!/usr/bin/env bash
# Installs a pinned Infisical CLI from Infisical's signed apt repo (Debian/Ubuntu, amd64 and arm64).
set -euo pipefail

REPO=https://artifacts-cli.infisical.com
KEY=/usr/share/keyrings/infisical.asc
KEY_SHA256=94d2a14dd994fc02919d3cd6aacafd5075a8195d891477df36b33f4b421f637d

export DEBIAN_FRONTEND=noninteractive
apt-get update && apt-get install -y --no-install-recommends ca-certificates curl

curl -fsSL --retry 3 "$REPO/infisical.gpg" -o "$KEY"
echo "$KEY_SHA256  $KEY" | sha256sum -c -
echo "deb [signed-by=$KEY] $REPO/deb stable main" > /etc/apt/sources.list.d/infisical.list
apt-get update && apt-get install -y --no-install-recommends "infisical=$VERSION"
rm -rf /var/lib/apt/lists/*

# Keep login state in the feature's volume, linked from where the CLI looks for it.
# The user's UID can be remapped after build, which would orphan an owner set here, so the
# directories are open (sticky, like /tmp); the CLI writes its files as 0600.
install -d -m 1777 /var/lib/infisical /var/lib/infisical/config /var/lib/infisical/keyring
ln -sfn /var/lib/infisical/config "$_REMOTE_USER_HOME/.infisical"
ln -sfn /var/lib/infisical/keyring "$_REMOTE_USER_HOME/infisical-keyring"

infisical --version
