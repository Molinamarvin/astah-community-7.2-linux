# Astah Community 7.2 Linux — frnsvh version

Empaquetado para Zorin OS y Ubuntu.

## Instalación pública

```bash
curl -fsSL https://raw.githubusercontent.com/Molinamarvin/astah-community-7.2-linux/main/install.sh | bash
```

## Construir y publicar una release

La aplicación fuente debe existir localmente en:

```text
~/Aplicaciones/astah-community-7.2/
├── app/
└── astah.png
```

Después:

```bash
chmod +x build-deb.sh publish-release.sh install.sh
./publish-release.sh 7.2.0
```

El script:

1. construye el `.deb`;
2. crea o actualiza la Release `v7.2.0`;
3. adjunta el paquete;
4. abre la Release en el navegador.

## Instalación manual

```bash
VERSION=7.2.0 ./build-deb.sh
sudo apt install ./dist/astah-community-frnsvh_7.2.0_amd64.deb
```

## Desinstalación

```bash
sudo apt remove astah-community-frnsvh
```

## Importante

Los archivos propietarios de Astah no se guardan en este repositorio. La construcción
se realiza localmente desde una instalación existente. Revise la licencia antes de
publicar el `.deb` en una Release pública.
