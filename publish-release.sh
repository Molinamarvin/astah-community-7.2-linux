#!/usr/bin/env bash
set -euo pipefail

VERSION="${1:-7.2.0}"
TAG="v${VERSION}"
REPO="Molinamarvin/astah-community-7.2-linux"
PKG="dist/astah-community-frnsvh_${VERSION}_amd64.deb"

command -v gh >/dev/null 2>&1 || {
  echo "ERROR: Instale GitHub CLI con: sudo apt install gh"
  exit 1
}

gh auth status >/dev/null

VERSION="$VERSION" ./build-deb.sh

git add .
if ! git diff --cached --quiet; then
  git commit -m "Preparar versión ${VERSION}"
  git push
fi

if gh release view "$TAG" --repo "$REPO" >/dev/null 2>&1; then
  echo "La release $TAG ya existe. Reemplazando archivo..."
  gh release upload "$TAG" "$PKG" --repo "$REPO" --clobber
else
  gh release create "$TAG" "$PKG" \
    --repo "$REPO" \
    --title "Astah Community 7.2 - frnsvh version" \
    --notes "Paquete DEB para Zorin OS y Ubuntu. Usa Java 8 solo para Astah y mantiene Java 21 como predeterminado."
fi

echo "Release publicada:"
gh release view "$TAG" --repo "$REPO" --web
