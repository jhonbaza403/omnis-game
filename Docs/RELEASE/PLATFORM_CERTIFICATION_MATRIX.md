# OMNIS — Matriz de acreditación multiplataforma y lanzamiento mundial

**Fecha de control:** 2026-11-28  
**Motor objetivo:** Unreal Engine 5.8.x  
**Repositorio:** `jhonbaza403/omnis-game`  
**Rama de trabajo:** `audit/omnis-360-baseline`  
**Política:** ninguna plataforma se declara certificada por tener CI estática verde.

## 1. Objetivo de producto

OMNIS se prepara con un único núcleo de juego y adaptadores/plataformas específicos para:

- PlayStation 5.
- Xbox Series X.
- Xbox Series S.
- Xbox Cloud Gaming (disponibilidad sujeta a selección e incorporación por Xbox).
- PC Windows.
- Multijugador en línea, con juego cruzado y progresión cruzada como objetivos sujetos a integración, pruebas y aprobación de cada plataforma.

Steam no es el destino que define la arquitectura ni sustituye las entregas de consola.

## 2. Estado de acreditación — no confundir preparación con aprobación

| Destino | Preparación en repositorio | Build nativo verificable | Pruebas en hardware/servicio | Aprobación de plataforma | Estado |
|---|---|---|---|---|---|
| PC Windows | Parcial: pipeline Win64 en rama de auditoría | Pendiente: runner UE 5.8 sin asignar | Pendiente | No aplica certificación de consola; falta distribución final | NO ACREDITADO |
| Xbox Series X | Diseño de objetivo registrado | Pendiente: GDK/SDK, permisos y hardware de desarrollo | Pendiente | ID@Xbox/Partner Center y certificación pendientes | NO ACREDITADO |
| Xbox Series S | Diseño de objetivo registrado | Pendiente: perfil de memoria/rendimiento y GDK | Pendiente | Certificación de paquete pendiente | NO ACREDITADO |
| Xbox Cloud Gaming | Requisito de producto registrado | No es un target de paquete independiente en este pipeline | Pendiente: streaming, controles, latencia, reconexión y sesión | Selección e incorporación por Xbox pendientes; no garantizado por publicar en Xbox | NO ACREDITADO |
| PlayStation 5 | Diseño de objetivo registrado | Bloqueado por acceso oficial, SDK/extension files y runner autorizado | Pendiente: kit PS5 y pruebas de plataforma | PlayStation Partners y aprobación/certificación pendientes | BLOQUEADO / NO ACREDITADO |
| Multijugador online | Cliente/servidor Win64 previsto por pipeline | Servidor nativo pendiente de UBT/Automation | Pendiente: carga, concurrencia, desconexión, persistencia y seguridad | Validaciones de servicios y requisitos de cada plataforma pendientes | NO ACREDITADO |
| Cross-play | Objetivo de arquitectura | No acreditado | Matriz real entre PS5/Xbox/PC pendiente | Requiere compatibilidad y aprobación de los titulares de plataforma | NO ACREDITADO |
| Cross-progression | Objetivo de arquitectura | No acreditado | Pruebas de identidad, entitlement, sincronización y conflictos pendientes | Reglas de cuentas, datos y políticas por plataforma pendientes | NO ACREDITADO |

**Resultado actual:** la evidencia disponible acredita validación estática del repositorio, no una compilación de Unreal, un paquete de consola, una sesión multijugador certificada ni la aprobación de un fabricante.

## 3. Bloqueos externos y requisitos oficiales

### PlayStation 5

1. Completar la incorporación del estudio/desarrollador en PlayStation Partners.
2. Obtener acceso de desarrollo y hardware/kit autorizado.
3. Confirmar el estado aprobado de PlayStation para la entidad que firma el proyecto.
4. Solicitar a Epic el acceso de consola de Unreal Engine; completar NDA y permisos de organización.
5. Obtener por el portal autorizado los archivos de plataforma y el SDK correspondiente.
6. Configurar runner aislado y autorizado, sin copiar SDK ni secretos al repositorio.
7. Compilar UBT/UAT para PS5, ejecutar pruebas en kit real, validar requisitos técnicos y remitir paquete por el proceso oficial de Sony.

Sin estos permisos no se puede compilar ni certificar PS5 desde este repositorio. La documentación de consola de Epic está restringida a desarrolladores aprobados y los archivos de extensión no se distribuyen en el repositorio público de Unreal.

### Xbox Series X|S

1. Registrar el estudio como partner de Xbox y completar Partner Center.
2. Presentar OMNIS a ID@Xbox, firmar los acuerdos aplicables y completar onboarding.
3. Obtener el GDK y acceso autorizado a hardware de desarrollo; UE 5.8 incluye los plug-ins GDK para desarrollo, pero eso no equivale a la aprobación de publicación.
4. Crear el producto de juego en Partner Center y configurar identidades, sandboxes y servicios.
5. Crear paquetes de consola adecuados para Series X y Series S; validar memoria, rendimiento, suspensión/reanudación, almacenamiento, control, red y servicios.
6. Ejecutar los Xbox Requirements y pruebas de pre-certificación; presentar los paquetes y módulos en Partner Center.
7. Publicar a RETAIL únicamente después de certificación y configuración comercial completa.

Series X y Series S requieren perfiles y evidencias diferenciados; una compilación PC o un paquete de una consola no acredita automáticamente la otra.

### Xbox Cloud Gaming

Xbox Cloud Gaming se trata como una ruta de disponibilidad/servicio, no como un simple ejecutable adicional. Requiere que Xbox habilite o seleccione el título para el servicio. OMNIS debe superar las pruebas pertinentes de la versión Xbox y demostrar experiencia de streaming: arranque, controles compatibles, latencia, reconexión, suspensión/reanudación, sesiones, guardado y comportamiento ante pérdida de red. La disponibilidad en la nube no se puede prometer por el solo hecho de compilar para Series X|S.

### PC Windows

1. Completar el gate Unreal 5.8 del runner Windows: UHT/UBT Editor, Game y Dedicated Server.
2. Ejecutar Automation Tests nativos.
3. Materializar y verificar mapa, assets, materiales y contenido; el inventario previo detectó fuentes OBJ, pero no acreditó UAsset/UMAP materializados.
4. Cook/package, generar manifiestos SHA-256 y ejecutar smoke tests de cliente y servidor.
5. Probar una matriz de GPU/CPU/RAM, resoluciones, escalado, controles, accesibilidad, guardado, actualizaciones y recuperación.
6. Seleccionar y completar la distribución comercial (Microsoft Store, Steam u otra) sin tratar una tienda como sustituto de certificación de consola.

## 4. Arquitectura obligatoria

- **Core común:** reglas de juego, simulación, mundo, economía, NPC, progresión y estado persistente sin dependencias directas de una API de tienda.
- **Capa de plataforma:** adaptadores separados para identidad, logros, almacenamiento en nube, invitaciones, presencia, compras, privacidad y controles parentales. Activar cada integración solo con SDK y autorización legítimos.
- **Servidor autoritativo:** el servidor decide el estado competitivo/compartido; el cliente no puede concederse progreso, moneda ni resultados.
- **Identidad y cuentas:** separar identidad interna de OMNIS de los identificadores externos; vinculación explícita, consentimiento, recuperación y resolución de conflictos.
- **Cross-play:** matchmaking y políticas de grupo compatibles con las restricciones de cada plataforma; feature flag por plataforma hasta superar pruebas.
- **Cross-progression:** esquema versionado, escrituras idempotentes, reconciliación y trazabilidad; no sobrescribir automáticamente un estado más reciente con uno antiguo.
- **Compatibilidad de datos:** migraciones hacia delante/atrás probadas y control de versión de contenido/servidor/cliente.
- **Seguridad:** secretos y SDK bajo control autorizado; nunca registrar tokens, credenciales ni datos personales en logs o artefactos públicos.

## 5. Gates de CI/CD que deben existir por plataforma

Cada pipeline de release debe producir evidencia independiente, no reutilizar el resultado Win64 como prueba de consola.

1. **Static gate:** formato, validación de contratos, dependencias, licencias, secretos, rutas y configuración.
2. **Native compile gate:** UHT/UBT y build con la versión de SDK aprobada para la plataforma.
3. **Cook/package gate:** paquete firmado con identidad, versión, configuración y manifiesto.
4. **Automation gate:** suite Unreal, regresión funcional, guardado/carga, red y pruebas de plataforma.
5. **Hardware gate:** ejecución en kit físico o hardware de referencia autorizado; perfiles Series X y Series S separados.
6. **Online gate:** servidores dedicados, matchmaking, reconexión, concurrencia, persistencia, abuso y degradación de servicios.
7. **Cloud gate:** streaming real, entrada de control, estabilidad de sesión y recuperación, cuando el servicio esté habilitado.
8. **Certification gate:** resultado formal de Sony/Microsoft y estado de módulos en sus portales.
9. **Release gate:** aprobación humana, ventana de publicación, monitorización, plan de rollback y soporte.

Los secretos, SDK privados, certificados y credenciales deben residir en runners/secret stores autorizados. No se subirán al GitHub como artefactos ni se solicitarán por chat.

## 6. Evidencias exigidas por build

Cada evidencia debe guardar:

- Plataforma, familia de dispositivo y configuración.
- Commit SHA, versión de Unreal y versión de SDK/GDK.
- Identificador del runner y del hardware de prueba, sin exponer credenciales.
- Resultado de compilación, cook, package y firma.
- Resultados de Automation Tests y smoke tests.
- Hash SHA-256 del paquete y manifiesto.
- Métricas de rendimiento, memoria, tiempos de carga, red y estabilidad.
- Informe de certificación oficial y fecha, cuando exista.

Un estado solo puede cambiar a **ACREDITADO** si se adjuntan artefactos verificables y aprobaciones aplicables. “Pendiente”, “sin acceso”, “runner sin asignar” y “no probado” nunca se convierten en éxito por omisión.

## 7. Próximas acciones para desbloquear la acreditación real

### Acciones que puede ejecutar el equipo en el repositorio
- Mantener el gate Win64 y hacer que sea obligatorio antes de integrar.
- Crear pipelines aislados para GDK/Xbox y PS5, condicionados a runners y SDK legítimos.
- Añadir matrices de pruebas de Series X y Series S, y pruebas de red/cross-play.
- Añadir manifests y retención de evidencias para cada destino.
- No fusionar la rama de auditoría hasta que la compilación y las pruebas nativas de PC pasen.

### Acciones que requieren al titular de la cuenta/estudio
- Registrar y completar PlayStation Partners y Xbox Partner Center/ID@Xbox.
- Aceptar NDAs y acuerdos por la entidad legal correspondiente.
- Obtener permisos de Epic para extensiones de consola UE.
- Configurar hardware/SDK/runner de desarrollo autorizado.
- Solicitar la evaluación/selección de Xbox Cloud Gaming cuando proceda.

No se deben compartir en chat ni en el repositorio tokens, claves privadas, SDK propietarios ni credenciales de Partner Center.

## 8. Fuentes oficiales de referencia

- Epic — [Development for PlayStation 5 in Unreal Engine](https://dev.epicgames.com/documentation/unreal-engine/development-for-playstation-5-in-unreal-engine)
- Epic — [Getting started with console development for Unreal Engine and EOS](https://dev.epicgames.com/community/learning/knowledge-base/B9xk/getting-started-with-console-development-for-unreal-engine-and-epic-online-services)
- Microsoft — [Building Xbox games with Unreal Engine GDK plug-ins](https://learn.microsoft.com/en-us/gaming/gdk/docs/gdk-dev/pc-dev/tutorials/get-started-with-unreal-pc/gc-get-started-with-unreal-xbox-pc)
- Microsoft — [Xbox partner onboarding overview](https://learn.microsoft.com/en-us/gaming/game-publishing/onboarding/overview)
- Microsoft — [Xbox certification requirements](https://learn.microsoft.com/en-us/gaming/gdk/_content/gc/policies/console/console-certification-requirements-and-tests)
- Microsoft — [Xbox publishing readiness checklist](https://learn.microsoft.com/en-us/gaming/game-publishing/publishing-processes/managed-creators/publishing-processes-game-publishing-readiness-checklist)
- Microsoft — [Certification overview](https://learn.microsoft.com/en-us/gaming/game-publishing/concepts/certification/certification-overview)

---

## Veredicto de auditoría

**OMNIS NO ESTÁ ACREDITADO PARA LANZAMIENTO MUNDIAL.** La rama contiene automatización estática y un pipeline Win64 preparado, pero el runner Unreal 5.8 de Windows aún no ha recibido trabajos. No hay builds ni pruebas nativas acreditadas, ni kits/SDK autorizados de consola, ni certificaciones de Sony/Microsoft, ni habilitación de Xbox Cloud Gaming.

Este documento establece el estándar y evita falsos positivos. No afirma que las gestiones externas, los builds o las pruebas se hayan completado.
