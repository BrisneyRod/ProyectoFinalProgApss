# Evidencia de integración y verificación — MarsMatch

**Actualizado:** 2026-12-07  
**Commit integrado en `main`:** `7c292b45a9bba6c36db5e7641af0b2acd08fbf1b`  
**PR de integración:** [#3 — interfaz Flutter, SQLite y MCP](https://github.com/BrisneyRod/ProyectoFinalProgApss/pull/3)

## Evidencia registrada

**Nota de vigencia:** la tabla y la primera sección son un registro de la integración inicial y del corte previo a completar PR #4/#5. Sus pendientes de artifact, licencia y Release se actualizaron más abajo en “Verificación de la Release v1.0”. Usa esa sección como estado final de publicación.

| Criterio | Resultado y alcance | Evidencia |
|---|---|---|
| Revisión entre integrantes del código integrado | BrisneyRod registró revisiones `APPROVED` en el PR #3 antes de fusionarlo. Las dos revisiones son del mismo integrante; no se cuentan como dos aprobadores distintos. | [Revisiones del PR #3](https://github.com/BrisneyRod/ProyectoFinalProgApss/pull/3) |
| Integración a `main` | PR #3 fusionado el 2026-12-07. Integra UI, SQLite, MCP y el workflow. | [Commit de merge](https://github.com/BrisneyRod/ProyectoFinalProgApss/commit/7c292b45a9bba6c36db5e7641af0b2acd08fbf1b) |
| CI del PR combinado | Workflow `Flutter CI` completado con conclusión `success`. El Integrante 2 reportó cinco pruebas Flutter y siete pruebas Python; también se completaron análisis y build de APK. | [Ejecución 47937652167](https://github.com/BrisneyRod/ProyectoFinalProgApss/actions/runs/47937652167) |
| Flujo sin Internet | Verificado en esta revisión con el APK local del commit `69007e4`, instalado en emulador Android 14/API 34 con Wi-Fi y datos móviles desactivados. Inicio, catálogo de seis lugares y ficha local de Arenal cargaron correctamente. | [Capturas](../evidencias/); pasos y limitaciones descritos abajo. |
| APK release local | `flutter build apk --release` terminó correctamente con Flutter 3.47.1; APK de 45.5 MB. | SHA-256 local: `54927EAA85AF94D200F1F040570339ADA688287AB5C0C277A31DB7DE06144829`. El artifact de CI y la Release final siguen pendientes de verificación. |

## Verificación manual reproducible de esta revisión

Se instaló el APK release compilado localmente desde el commit `69007e44cd218831984096290de47166067ca451` en un emulador Medium Phone con Android 14 (API 34). Con Wi-Fi y datos móviles desactivados mediante `adb shell svc wifi disable` y `adb shell svc data disable`, `dumpsys connectivity` informó que el dispositivo no tenía conexión. Después de iniciar la app, Inicio, el catálogo de seis lugares y la ficha de Arenal del Chimborazo cargaron los datos locales de SQLite. Tras restaurar la conectividad del emulador, también se abrió Match y se cambió el selector; la vista quedó estable y siguió mostrando solo los nombres, sin puntuación ni ranking.

Capturas reales del emulador: [Inicio](../evidencias/marsmatch-inicio.png), [catálogo](../evidencias/marsmatch-catalogo.png) y [ficha abierta sin conexión](../evidencias/marsmatch-offline-detalle.png). La captura de la ficha se tomó mientras la conexión seguía desactivada.

El APK local compilado con Flutter 3.47.1 pesa 45.5 MB y su SHA-256 es `54927EAA85AF94D200F1F040570339ADA688287AB5C0C277A31DB7DE06144829`. Este hash identifica solo el APK local de esta revisión; el artifact de Actions y una GitHub Release deben verificarse por separado.

## Aprobación académica y rúbrica

- **Aprobación del profesor:** no se obtuvo. El equipo decidió continuar sin ella y no presenta las revisiones de BrisneyRod como aprobación académica. Esta ausencia queda registrada, pero no bloquea el trabajo técnico.
- **Checklist de la rúbrica:** los criterios y pesos de las capturas recibidas están transcritos en [`docs/checklist_rubrica.md`](checklist_rubrica.md). Confirmar que las capturas cubren el documento completo y actualizar el mapeo si hay más criterios.
- **Alcance y especificación:** `docs/alcance_mvp_propuesto.md`, `spec/spec.md`, `spec/escenarios_bdd.md`, `docs/arquitectura.md` y `docs/contratos_datos.md` siguen siendo borradores hasta que ambos integrantes acuerden su contenido.

## Pendiente para completar el expediente

1. Confirmar que las capturas de la rúbrica cubren todos sus criterios y completar cualquier criterio faltante.
2. Registrar los acuerdos reales del equipo sobre alcance y especificación.
3. Verificar el run verde de CI del PR #4, descargar su artifact APK y comparar su checksum; después generar la Release final con tag acordado.

## Estado actualizado después del PR #4

El PR #4 se fusionó en `main`. Flutter CI y OSV del PR pasaron; OSV y Flutter CI del merge también pasaron. En el run [47964814436](https://github.com/BrisneyRod/ProyectoFinalProgApss/actions/runs/47964814436) se generó el artefacto APK.

Se descargó el artefacto y se comprobó el digest del ZIP (`9F52015619ED2A30562F8B91CD3820B5131A67D4B359203D3D23985CDC89B871`) y el SHA-256 del APK contra `SHA256SUMS.txt` (`45F84D3412F7DA54FC3556BCB8ACD53BEE636BBFBE0F9111B18531D4E450DA49`). El APK de Actions se instaló en Android 14/API 34 y se probó sin red: Inicio, catálogo de seis lugares y ficha de Arenal cargaron desde SQLite local. Se restauró la conectividad al finalizar. Las capturas están en `evidencias/marsmatch-ci-*-offline.png` y el informe detallado en `APK/CI_ARTIFACT_VERIFICATION.md` dentro de la carpeta de entregables local.

Al corte previo a la fusión del PR #5, esta rama añadía la licencia MIT, créditos y checklist; la Release todavía no se había publicado. El estado posterior se registra en “Verificación de la Release v1.0”.


## Verificación de la Release v1.0

La información anterior sobre artifact y Release corresponde a los estados observados en ese momento. Estado actualizado:

- PR #4 de entregables integrado a `main`; Flutter CI y OSV pasaron.
- PR #5, con licencia MIT y documentación, se fusionó en el commit `d1bb1a6124e254da6373e77fc892c930a6038825`.
- La ejecución de Flutter CI [#47967746875](https://github.com/BrisneyRod/ProyectoFinalProgApss/actions/runs/47967746875) publicó la [Release `v1.0`](https://github.com/BrisneyRod/ProyectoFinalProgApss/releases/tag/v1.0). Los jobs `verify` y `publish-release` finalizaron con éxito.
- El APK descargado tiene SHA-256 `1ECA3E5856BEC668E574973EF67DAFC1A3331B157D2E4781B0E6221834F6090E`, coincidente con `SHA256SUMS.txt` de la Release.
- En Android 14/API 34, con Wi-Fi y datos móviles desactivados, `Active default network: none`; la APK abrió Inicio, el catálogo de seis sitios y el detalle de Arenal desde los datos locales. Al terminar se restauró la red.
- Capturas: [`marsmatch-v1.0-home-offline.png`](../evidencias/marsmatch-v1.0-home-offline.png), [`marsmatch-v1.0-catalogo-offline.png`](../evidencias/marsmatch-v1.0-catalogo-offline.png) y [`marsmatch-v1.0-detalle-offline.png`](../evidencias/marsmatch-v1.0-detalle-offline.png).
- La regla de protección de `main` se activó el 2026-12-07. Requiere PR, una aprobación del último cambio, descarta aprobaciones antiguas y aplica a administradores. No permite force push ni borrado. GitHub no ofreció los checks Flutter CI y OSV para hacerlos obligatorios en esa regla. No se afirma aprobación del profesor.
