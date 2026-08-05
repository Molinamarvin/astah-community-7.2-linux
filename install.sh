#!/usr/bin/env bash
set -euo pipefail

REPO="Molinamarvin/astah-community-7.2-linux"
VERSION="${VERSION:-7.2.0}"
PKG="astah-community-frnsvh_${VERSION}_amd64.deb"
URL="https://github.com/${REPO}/releases/download/v${VERSION}/${PKG}"

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

echo "Descargando $PKG..."
curl -fL "$URL" -o "$TMP_DIR/$PKG"

echo "Instalando dependencias y Astah..."
sudo apt update
sudo apt install -y openjdk-8-jre
sudo apt install -y "$TMP_DIR/$PKG"

echo
echo "Astah Community 7.2 quedó instalado."
echo "Búsquelo en el menú de aplicaciones o ejecute:"
echo "  astah-community-frnsvh"
