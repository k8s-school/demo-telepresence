#!/bin/bash

# Install the Telepresence client on the workstation

set -euxo pipefail

TELEPRESENCE_VERSION="${TELEPRESENCE_VERSION:-v2.32.3}"
OS=$(uname -s | tr '[:upper:]' '[:lower:]')
ARCH=$(uname -m)
case "$ARCH" in
    x86_64)  ARCH="amd64" ;;
    aarch64) ARCH="arm64" ;;
esac

TMP_DIR=$(mktemp -d)
trap 'rm -rf "$TMP_DIR"' EXIT
curl -fL "https://github.com/telepresenceio/telepresence/releases/download/$TELEPRESENCE_VERSION/telepresence-$OS-$ARCH" \
  -o "$TMP_DIR/telepresence"
sudo install -m 0755 "$TMP_DIR/telepresence" /usr/local/bin/telepresence
telepresence version
