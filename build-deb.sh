#!/usr/bin/env bash
set -euo pipefail

PKG_NAME="astah-community-frnsvh"
VERSION="7.2.0"
ARCH="amd64"
MAINTAINER_NAME="${MAINTAINER_NAME:-frnsvh}"
MAINTAINER_EMAIL="${MAINTAINER_EMAIL:-frnsvh@localhost}"

SOURCE_ROOT="${SOURCE_ROOT:-$HOME/Aplicaciones/astah-community-7.2}"
SOURCE_APP="$SOURCE_ROOT/app"
SOURCE_ICON="$SOURCE_ROOT/astah.png"

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BUILD_DIR="$PROJECT_DIR/build"
PKG_DIR="$BUILD_DIR/${PKG_NAME}_${VERSION}_${ARCH}"
OUTPUT_DIR="$PROJECT_DIR/dist"
DEB_FILE="$OUTPUT_DIR/${PKG_NAME}_${VERSION}_${ARCH}.deb"

JAVA8="/usr/lib/jvm/java-8-openjdk-amd64/bin/java"

echo "==> Construyendo $PKG_NAME $VERSION para $ARCH"

for command in dpkg-deb install mkdir cp sed chmod; do
  command -v "$command" >/dev/null 2>&1 || {
    echo "ERROR: Falta el comando '$command'."
    exit 1
  }
done

if [[ ! -d "$SOURCE_APP" ]]; then
  echo "ERROR: No existe la carpeta de Astah:"
  echo "  $SOURCE_APP"
  exit 1
fi

if [[ ! -f "$SOURCE_APP/astah-community.jar" ]]; then
  echo "ERROR: No se encontró:"
  echo "  $SOURCE_APP/astah-community.jar"
  exit 1
fi

if [[ ! -f "$SOURCE_ICON" ]]; then
  echo "ERROR: No se encontró el icono:"
  echo "  $SOURCE_ICON"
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

echo "==> Copiando aplicación"
cp -a "$SOURCE_APP" "$PKG_DIR/opt/astah-community-7.2/app"
install -m 0644 "$SOURCE_ICON" \
  "$PKG_DIR/usr/share/icons/hicolor/512x512/apps/astah-community-frnsvh.png"

cat > "$PKG_DIR/usr/bin/astah-community-frnsvh" <<'EOF'
#!/usr/bin/env bash
set -e

APP_DIR="/opt/astah-community-7.2/app"
JAVA8="/usr/lib/jvm/java-8-openjdk-amd64/bin/java"

if [[ ! -x "$JAVA8" ]]; then
  echo "No se encontró Java 8 en $JAVA8" >&2
  echo "Instale openjdk-8-jre y vuelva a intentarlo." >&2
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
MimeType=application/x-astah;
EOF

cat > "$PKG_DIR/DEBIAN/control" <<EOF
Package: $PKG_NAME
Version: $VERSION
Section: devel
Priority: optional
Architecture: $ARCH
Maintainer: $MAINTAINER_NAME <$MAINTAINER_EMAIL>
Depends: openjdk-8-jre | openjdk-8-jdk
Description: Astah Community 7.2 - frnsvh version
 UML modeling application packaged for Zorin OS and Ubuntu.
 Astah runs specifically with Java 8 while the system default Java can remain Java 21.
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

Installed application:
  /opt/astah-community-7.2

Launcher:
  /usr/bin/astah-community-frnsvh

Desktop entry:
  /usr/share/applications/astah-community-frnsvh.desktop

This package does not change the system-wide default Java version.
EOF

find "$PKG_DIR" -type d -exec chmod 0755 {} +
find "$PKG_DIR" -type f -not -path "*/DEBIAN/postinst" \
  -not -path "*/DEBIAN/postrm" \
  -not -path "*/usr/bin/astah-community-frnsvh" \
  -exec chmod 0644 {} +

chmod 0755 "$PKG_DIR/usr/bin/astah-community-frnsvh"
chmod 0755 "$PKG_DIR/DEBIAN/postinst" "$PKG_DIR/DEBIAN/postrm"

echo "==> Generando paquete"
dpkg-deb --build --root-owner-group "$PKG_DIR" "$DEB_FILE"

echo
echo "Paquete creado:"
echo "  $DEB_FILE"
echo
echo "Instalación:"
echo "  sudo apt install \"$DEB_FILE\""
echo
echo "Desinstalación:"
echo "  sudo apt remove $PKG_NAME"
