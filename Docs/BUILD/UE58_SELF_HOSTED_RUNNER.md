# OMNIS — Runner de certificación Unreal Engine 5.8 (Windows)

## Objetivo

El workflow `.github/workflows/ue58-windows-build.yml` compila y prueba OMNIS en una máquina Windows que tenga Unreal Engine 5.8.x. Los runners Windows alojados por GitHub no incluyen la instalación/licencia del motor.

## Requisitos

- Windows 10/11 x64.
- Unreal Engine **5.8.x** instalado y ejecutable.
- Visual Studio 2022 con **Desktop development with C++**, MSVC v143 y Windows SDK compatibles.
- Git y Git LFS.
- PowerShell 7 recomendado.
- Espacio libre suficiente para compilar, cocinar y empaquetar cliente y servidor.
- Acceso de red a GitHub y a los recursos del motor.

## Preflight local

Desde la raíz del repositorio:

```powershell
$env:UE_ENGINE_ROOT = "C:\Program Files\Epic Games\UE_5.8"
git lfs install
git lfs pull
pwsh -NoProfile -File Tools/Build/preflight_omnis_windows.ps1
```

Si git lfs pull devuelve 404, ejecuta primero `pwsh -NoProfile -File Tools/Build/repair_omnis_lfs_windows.ps1`. El reparador busca los objetos por SHA-256 en las copias locales LOCAL y WORK, los sube solo cuando coinciden exactamente con los OID requeridos por la rama oficial y verifica después la descarga. No restablece, limpia, cambia ni elimina las dos copias de origen. Si los objetos no existen en ninguna caché, informa los OID que faltan y se detiene.

El preflight comprueba Unreal 5.8.x, UBT/UAT/Editor, Visual Studio 2022 con MSVC, los seis plugins propios, Git LFS y que las 63 mallas OBJ ya no sean punteros LFS.

Cuando el preflight pase:

```powershell
pwsh -NoProfile -File Tools/Build/build_omnis_windows.ps1 -IncludeServer
```

Esto compila Editor, Game y Dedicated Server. No cocina ni empaqueta el juego y no sustituye el workflow completo.

## Seguridad del runner

- Usa una cuenta Windows dedicada y permisos mínimos.
- Mantén la etiqueta `omnis-ue58` solo en el equipo que tenga el motor y toolchain correctos.
- El token de registro es temporal y privado: no lo pegues en chats, issues, scripts versionados ni logs.
- No habilites este runner para ejecutar código de forks o pull requests no confiables.
- El workflow conserva artefactos de evidencia; no publica automáticamente a tiendas.

## Registro del runner — configuración inicial única

La cuenta propietaria del equipo debe autorizar la asociación inicial del runner con GitHub:

1. Abre el repositorio `jhonbaza403/omnis-game`.
2. Ve a **Settings → Actions → Runners → New self-hosted runner → Windows → x64**.
3. Descarga el runner con los comandos que GitHub genera para ese registro.
4. Configúralo en una carpeta dedicada y añade la etiqueta exacta `omnis-ue58`; conserva `self-hosted`, `Windows` y `X64`.
5. Instala e inicia el servicio siguiendo las instrucciones oficiales de GitHub.
6. Comprueba que aparece como **Idle/Online** en Settings → Actions → Runners.

El token temporal de registro nunca debe guardarse en el repositorio ni compartirse.

## Variable de repositorio

El workflow detecta automáticamente `C:\Program Files\Epic Games\UE_5.8`, que es la ruta de esta instalación. La variable de repositorio `UE_ENGINE_ROOT` es opcional y solo debe configurarse cuando el runner use otra ruta.

## Gates del workflow

El workflow se activa con cambios relevantes en `audit/omnis-360-baseline` o manualmente desde Actions. Exige:

1. Git LFS hidratado (63 OBJ).
2. Unreal 5.8.x y toolchain detectados.
3. UBT para Editor, Game y Dedicated Server.
4. Mapa nativo World Partition y assets/materiales importados.
5. Ocho pruebas Unreal Automation requeridas.
6. Cook/package del cliente Win64 y smoke test.
7. Cook/package del servidor dedicado Win64 y smoke test de NetDriver.
8. Manifiestos SHA-256, artefactos y evidencia de ejecución.

Un estado **queued/pending** significa que GitHub todavía no ha asignado un runner compatible. Una CI estática exitosa no sustituye este gate nativo.
