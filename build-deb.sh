#!/usr/bin/env bash
set -euo pipefail

PKG_NAME="astah-community-frnsvh"
VERSION="${VERSION:-7.2.0}"
ARCH="amd64"
SOURCE_ROOT="${SOURCE_ROOT:-$HOME/Aplicaciones/astah-community-7.2}"
SOURCE_APP="$SOURCE_ROOT/app"
SOURCE_ICON="$SOURCE_ROOT/astah.png"

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BUILD_DIR="$PROJECT_DIR/build"
PKG_DIR="$BUILD_DIR/${PKG_NAME}_${VERSION}_${ARCH}"
OUTPUT_DIR="$PROJECT_DIR/dist"
DEB_FILE="$OUTPUT_DIR/${PKG_NAME}_${VERSION}_${ARCH}.deb"

if [[ ! -f "$SOURCE_APP/astah-community.jar" ]]; then
  echo "ERROR: No se encontró $SOURCE_APP/astah-community.jar"
  exit 1
fi

if [[ ! -f "$SOURCE_ICON" ]]; then
  echo "ERROR: No se encontró $SOURCE_ICON"
  exit 1
fi

rm -rf "$BUILD_DIR"
mkdir -p \
  "$PKG_DIR/DEBIAN" \
  "$PKG_DIR/opt/astah-community-7.2" \
  "$PKG_DIR/usr/bin" \
  "$PKG_DIR/usr/share/applications" \
  "$PKG_DIR/usr/share/icons/hicolor/512x512/apps" \
  "$PKG_DIR/usr/share/doc/$PKG_NAME" \
  "$OUTPUT_DIR"

cp -a "$SOURCE_APP" "$PKG_DIR/opt/astah-community-7.2/app"
install -m 0644 "$SOURCE_ICON" \
  "$PKG_DIR/usr/share/icons/hicolor/512x512/apps/astah-community-frnsvh.png"

cat > "$PKG_DIR/usr/bin/astah-community-frnsvh" <<'EOF'
#!/usr/bin/env bash
set -e

APP_DIR="/opt/astah-community-7.2/app"
JAVA8="/usr/lib/jvm/java-8-openjdk-amd64/bin/java"

if [[ ! -x "$JAVA8" ]]; then
  echo "Java 8 no está instalado." >&2
  echo "Ejecute: sudo apt install openjdk-8-jre" >&2
  exit 1
fi

export NO_AT_BRIDGE=1
export JAVA_TOOL_OPTIONS="-Djavax.accessibility.assistive_technologies="

cd "$APP_DIR"
exec "$JAVA8" -jar astah-community.jar "$@"
EOF
chmod 0755 "$PKG_DIR/usr/bin/astah-community-frnsvh"

cat > "$PKG_DIR/usr/share/applications/astah-community-frnsvh.desktop" <<'EOF'
[Desktop Entry]
Version=1.0
Type=Application
Name=Astah Community 7.2
GenericName=UML Modeling Tool
Comment=Astah Community 7.2 - frnsvh version
Exec=astah-community-frnsvh
Icon=astah-community-frnsvh
Terminal=false
Categories=Development;IDE;
StartupNotify=true
EOF

cat > "$PKG_DIR/DEBIAN/control" <<EOF
Package: $PKG_NAME
Version: $VERSION
Section: devel
Priority: optional
Architecture: $ARCH
Maintainer: Molinamarvin
Depends: openjdk-8-jre | openjdk-8-jdk
Description: Astah Community 7.2 - frnsvh version
 UML modeling application packaged for Zorin OS and Ubuntu.
 Java 21 may remain the system default; this launcher calls Java 8 directly.
EOF

cat > "$PKG_DIR/DEBIAN/postinst" <<'EOF'
#!/bin/sh
set -e
command -v update-desktop-database >/dev/null 2>&1 && \
  update-desktop-database /usr/share/applications || true
command -v gtk-update-icon-cache >/dev/null 2>&1 && \
  gtk-update-icon-cache -q -t -f /usr/share/icons/hicolor || true
exit 0
EOF

cat > "$PKG_DIR/DEBIAN/postrm" <<'EOF'
#!/bin/sh
set -e
command -v update-desktop-database >/dev/null 2>&1 && \
  update-desktop-database /usr/share/applications || true
command -v gtk-update-icon-cache >/dev/null 2>&1 && \
  gtk-update-icon-cache -q -t -f /usr/share/icons/hicolor || true
exit 0
EOF

chmod 0755 "$PKG_DIR/DEBIAN/postinst" "$PKG_DIR/DEBIAN/postrm"

cat > "$PKG_DIR/usr/share/doc/$PKG_NAME/README.Debian" <<'EOF'
Astah Community 7.2 - frnsvh version

Application:
  /opt/astah-community-7.2

Launcher:
  /usr/bin/astah-community-frnsvh

This package does not change the system-wide default Java version.
EOF

find "$PKG_DIR" -type d -exec chmod 0755 {} +
find "$PKG_DIR" -type f \
  ! -path "*/DEBIAN/postinst" \
  ! -path "*/DEBIAN/postrm" \
  ! -path "*/usr/bin/astah-community-frnsvh" \
  -exec chmod 0644 {} +

chmod 0755 "$PKG_DIR/usr/bin/astah-community-frnsvh"
chmod 0755 "$PKG_DIR/DEBIAN/postinst" "$PKG_DIR/DEBIAN/postrm"

dpkg-deb --build --root-owner-group "$PKG_DIR" "$DEB_FILE"

echo "Creado: $DEB_FILE"
