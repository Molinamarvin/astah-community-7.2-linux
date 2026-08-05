# Astah Community 7.2 — frnsvh version

Proyecto para construir un paquete `.deb` de Astah Community 7.2 en Zorin OS/Ubuntu.

## Requisitos

La instalación funcional de Astah debe existir en:

```text
~/Aplicaciones/astah-community-7.2/
├── app/
│   ├── astah-community.jar
│   ├── astah-api.jar
│   ├── lib/
│   └── ...
└── astah.png
```

Java 21 puede continuar como la versión predeterminada. El paquete usa Java 8 únicamente al abrir Astah.

## Construir el `.deb`

```bash
chmod +x build-deb.sh
./build-deb.sh
```

El resultado se crea en:

```text
dist/astah-community-frnsvh_7.2.0_amd64.deb
```

## Instalar

```bash
sudo apt install ./dist/astah-community-frnsvh_7.2.0_amd64.deb
```

## Ejecutar

Desde el menú de aplicaciones o con:

```bash
astah-community-frnsvh
```

## Desinstalar

```bash
sudo apt remove astah-community-frnsvh
```

## Publicar en GitHub

1. Cree un repositorio vacío.
2. Suba este proyecto.
3. Construya el `.deb` localmente.
4. Cree una Release con etiqueta `v7.2.0`.
5. Adjunte el archivo:
   `astah-community-frnsvh_7.2.0_amd64.deb`

Después, edite `install-from-github.sh` y cambie:

```bash
REPO="USUARIO/REPOSITORIO"
```

La instalación remota será:

```bash
curl -fsSL https://raw.githubusercontent.com/USUARIO/REPOSITORIO/main/install-from-github.sh | bash
```

## Nota legal

Antes de publicar en un repositorio público el contenido de `app/` o el paquete `.deb`,
revise la licencia de Astah Community. Este proyecto de empaquetado no concede permiso
para redistribuir archivos propietarios.
