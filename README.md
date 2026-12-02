# OMNIS: El Último Ciclo

Proyecto de videojuego desarrollado exclusivamente sobre **Unreal Engine 5.8.x**.

## Identidad

**Omnis: El Último Ciclo** es el título definitivo. El concepto sistémico interno se denomina **El Ciclo del Sin-Ciclo**: una realidad que colapsa y renace innumerables veces y que atraviesa su último ciclo conocido.

Omnis integra exploración, construcción, narrativa, combate, Nexo, progresión y futuro mundo persistente mediante un mismo modelo de estado y consecuencias.

## Premisa

El jugador despierta en una realidad moribunda donde civilizaciones, naturaleza salvaje, magia y tecnología olvidada se superponen después de incontables ciclos. Sus decisiones pueden modificar personajes, facciones, rutas y lugares; sus obras pueden dejar huellas históricas.

## Meta-bucle

EXPLORAR → DESCUBRIR → INTERACTUAR → DECIDIR → COMBATIR → FIN DEL CICLO → NEXO → MEJORAR → RENACER

## Dirección artística

La dirección base queda establecida como **dark fantasy postapocalíptica**: ruinas monumentales, naturaleza invasiva, tecnología perdida y fenómenos extraordinarios coexistiendo en un mundo que se aproxima a su último colapso.

## Regla de ingeniería

- Unreal Engine 5.8.x es el único motor de juego activo.
- No se mantienen proyectos, pipelines ni implementaciones paralelas en Unity.
- No se aceptan migraciones ficticias, duplicación de sistemas, falsos servicios externos, secretos en el repositorio ni artefactos binarios inventados para aparentar contenido.

## Experiencia jugable

La experiencia maestra está definida en `Docs/OMNIS_MASTER_EXPERIENCE.md` y en `Content/Omnis/Data/experience-manifest.json`.

El vertical slice integra:
- mundo abierto y World Partition;
- exploración, interacción, combate y construcción autoritativa;
- avatar y cosméticos;
- experiencia y recompensas;
- grupos cooperativos;
- rating competitivo;
- creaciones publicables;
- controles sociales de bloqueo y reportes;
- ciclo narrativo y Nexo.

Los assets nativos UAsset y el mapa UMAP se generan exclusivamente dentro de Unreal Engine 5.8 mediante las herramientas del editor. No se crean binarios ficticios para aparentar materialización.

## Objetivo de lanzamiento mundial

OMNIS se prepara como producto multiplataforma con destino a **PlayStation 5, Xbox Series X|S y PC Windows**, con **multijugador en línea**. Cross-play y cross-progression son objetivos de producto sujetos a integración técnica y aprobación de los titulares de cada plataforma.

La matriz oficial de destinos, evidencias y gates se mantiene en [`Config/Release/worldwide-platform-matrix.json`](Config/Release/worldwide-platform-matrix.json). El proceso de construcción, QA, certificación, publicación, observabilidad y rollback se describe en [`Docs/RELEASE/WORLDWIDE_LAUNCH_RUNBOOK.md`](Docs/RELEASE/WORLDWIDE_LAUNCH_RUNBOOK.md). Los requisitos por fabricante se registran en [`Docs/RELEASE/PLATFORM_CERTIFICATION_MATRIX.md`](Docs/RELEASE/PLATFORM_CERTIFICATION_MATRIX.md).

**Estado de lanzamiento:** preparación multiplataforma en curso; no declarar una plataforma acreditada hasta adjuntar build nativo, pruebas en hardware/servicio y aprobación oficial aplicable. La CI estática no sustituye la certificación ni la prueba del juego en Unreal Engine.

## Estado de certificación y preparación de release

OMNIS mantiene Unreal Engine 5.8 como motor principal y único. La ingeniería y la validación estática no equivalen a una build jugable certificada. Consulta el [registro de readiness y los gates de release](Docs/RELEASE/OMNIS_RELEASE_READINESS_2026-12-01.md) antes de promover o distribuir cualquier candidato.

Para comprobar una máquina Windows con Unreal 5.8, Visual Studio 2022 y Git LFS, usa el [preflight local de UE 5.8](Docs/BUILD/UE58_SELF_HOSTED_RUNNER.md). La PR #1 permanece Draft hasta que pasen UHT/UBT, Unreal Automation, materialización de mundo, cook/package y smoke tests de cliente y servidor en el mismo SHA.
