# Flujo canónico de compilación — Unreal Engine 5.8

Unreal Engine 5.8.x es el único motor de OMNIS.

## Entradas canónicas

- **Windows:** `Tools/Build/build_omnis_windows.ps1`. Construye Editor y Game; añade Dedicated Server con `-IncludeServer`.
- **Linux:** `Tools/Build/build_omnis.sh`. Construye Editor, Game y Dedicated Server cuando el runner dispone de Unreal Engine 5.8.x.
- **Compatibilidad:** `Tools/Build/compile_omnis.ps1` delega en el builder Windows canónico; no mantiene una segunda implementación UHT/UBT.

UBT ejecuta UHT dentro del flujo normal de compilación.

## Preflight de Windows

Desde la raíz del repositorio:

```powershell
$env:UE_ENGINE_ROOT = "C:\Program Files\Epic Games\UE_5.8"
git lfs install
git lfs pull
# Si Git LFS devuelve 404, recupera primero los objetos desde las otras copias locales:
pwsh -NoProfile -File Tools/Build/repair_omnis_lfs_windows.ps1
pwsh -NoProfile -File Tools/Build/preflight_omnis_windows.ps1
```

El preflight comprueba Unreal 5.8.x, UBT/UAT/Editor, Visual Studio 2022 con MSVC, los seis plugins propios, Git LFS y la hidratación de las 63 mallas OBJ. Es una comprobación de entorno, no una compilación.

Cuando pase:

```powershell
pwsh -NoProfile -File Tools/Build/build_omnis_windows.ps1 -IncludeServer
```

Esto compila Editor, Game y Dedicated Server. Cook/package y smoke tests son gates independientes.

## Materialización protegida

El mapa `Content/Omnis/Maps/Omnis_OpenWorld.umap` se crea solo cuando no existe. Las herramientas Python del editor preservan los mapas y assets nativos existentes; las fuentes OBJ se importan sin reemplazar recursos ya existentes.

No se reemplazan automáticamente mapas ni assets revisados. Una migración de un mapa existente requiere un procedimiento separado y respaldado.

## Certificación nativa

El workflow `.github/workflows/ue58-windows-build.yml` requiere un runner Windows autohospedado con etiquetas `self-hosted, Windows, X64, omnis-ue58`, Unreal Engine 5.8.x, Visual Studio 2022/MSVC y la variable `UE_ENGINE_ROOT`.

Una ejecución completa debe superar en el mismo SHA:
1. hidratación de los 63 OBJ desde Git LFS;
2. preflight y versión del motor;
3. UHT/UBT para Editor, Game y Dedicated Server;
4. validación/materialización protegida del mapa y assets;
5. Unreal Automation Tests;
6. cook/package del cliente y servidor Win64;
7. smoke tests de cliente y servidor;
8. manifiestos SHA-256 y conservación de logs/artefactos.

La CI estática no instala Unreal Engine y no sustituye el build nativo. No promover a `main` hasta obtener evidencia completa del workflow nativo en el commit candidato exacto.
