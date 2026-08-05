#!/usr/bin/env bash
set -euo pipefail

REPO="${REPO:-USUARIO/REPOSITORIO}"
VERSION="${VERSION:-7.2.0}"
PKG="astah-community-frnsvh_${VERSION}_amd64.deb"
URL="https://github.com/${REPO}/releases/download/v${VERSION}/${PKG}"

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

echo "Descargando $PKG..."
curl -fL "$URL" -o "$TMP_DIR/$PKG"
sudo apt install "$TMP_DIR/$PKG"
