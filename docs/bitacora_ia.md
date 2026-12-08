# Bitácora de uso de IA — MarsMatch

**Nota de cierre (2026-12-07):** las entradas anteriores registran el estado en el momento de cada trabajo; sus frases de pendientes de artifact/Release son históricas. PR #4 y #5 ya están fusionados y v1.0 publicada. La verificación de la Release final, su hash y la prueba offline están resumidas al final de este archivo y en docs/evidencia_integracion.md. La regla de protección de `main` está activa con PR y aprobación obligatoria; GitHub no ofreció los checks de Flutter CI/OSV para agregarlos a la regla. La defensa sigue pendiente; ambos integrantes revisaron la retrospectiva integrada. No se afirma aprobación del profesor.


**Estado:** borrador compartido; registrar aquí solo hechos observados y decisiones confirmadas.
**Fecha de esta entrada:** 2026-12-07.

## Entrada 1 — servidor MCP local de solo lectura

**Solicitud:** el Integrante 1 pidió continuar con las tareas pendientes del proyecto mientras se revisaban los PR.

**Uso del agente:** revisar la rúbrica, consultar la documentación oficial del SDK Python de MCP, preparar e implementar un servidor local conectado a la SQLite de MarsMatch y escribir pruebas y documentación.

**Decisión de implementación propuesta para revisión del equipo:** mantener el MCP separado del runtime Flutter/Android; limitarlo a consultas locales de solo lectura; no añadir comparación o puntuación con Marte. La rama se separó del PR #2 para no alterar su revisión.

**Herramientas generadas y verificadas:** `list_locations`, `get_location_overview` y `get_monthly_observations`. El servidor lee `assets/data/marsmatch.sqlite` usando SQLite `mode=ro` y `PRAGMA query_only`.

### Errores del agente detectados

1. **Expectativa incorrecta del orden del catálogo:** la primera prueba esperaba los IDs por orden alfabético, pero el repositorio ordena por nombre visible. La prueba falló; se inspeccionó el resultado y se corrigió la expectativa.
2. **Clave duplicada en una fixture Dart:** durante una edición correctiva se dejó duplicada la clave `location_note`. `flutter analyze` reportó `equal_keys_in_map`; se eliminó la entrada repetida y el análisis volvió a pasar.
3. **Empaquetado Python incompleto:** el primer `pytest` falló al importar `marsmatch_mcp` porque no estaba configurado el descubrimiento del paquete desde `src/`. Se añadió la configuración de `setuptools` en `mcp_server/pyproject.toml`; la reejecución pasó.
4. **Espacios finales en Markdown:** `git diff --check` detectó espacios al final de líneas de `docs/mcp.md`; se limpiaron antes del commit.

**Verificación ejecutada:** `uv sync --locked --project mcp_server --extra dev`, `uv run --project mcp_server pytest -q` (7 pruebas pasaron), `python -m compileall` sobre servidor y pruebas, y `git diff --check`.

**Evidencia/cambio:** rama `feat/integrante-1-mcp`, commit `db24731`; documentación en `docs/mcp.md`; código y pruebas en `mcp_server/`.

**Revisión e integración:** el código MCP recibió aprobación de BrisneyRod en el PR #3 y quedó integrado en `main` el 2026-12-07. La CI del PR #3 ejecutó el workflow combinado; sus referencias están en [`docs/evidencia_integracion.md`](evidencia_integracion.md). La revisión académica de este borrador aún corresponde al equipo.

## Entrada 2 — pruebas del constructor de datos

**Solicitud y objetivo:** ampliar la verificación de la responsabilidad de datos del Integrante 1 mientras siguen pendientes las revisiones de integración.

**Cambio:** se añadieron cuatro pruebas para `tools/build_climate_db.py`, usando CSV sintéticos identificados en las pruebas como fixtures. Cubren estructura, coordenadas, valores fuera de límites amplios y la creación de la base con seis ubicaciones, nueve variables, 15 552 observaciones, `-999` convertido a `NULL` y fin de mes bisiesto. Se corrigió además el docstring del constructor, que decía incorrectamente que la base aún no se empaquetaba.

**Error del agente detectado:** pytest no encontró el namespace `tools` al importar el constructor desde la carpeta de pruebas. Un intento de configurar la ruta en pytest no resolvió el aislamiento de importación. Se cambió la prueba para cargar el archivo por su ruta absoluta derivada de `__file__`; `uv run --project mcp_server pytest -q` pasó con siete pruebas.

**Estado:** las cuatro pruebas del constructor quedaron integradas con las tres pruebas MCP en CI; el run del PR #3 terminó en éxito. Ver [`docs/evidencia_integracion.md`](evidencia_integracion.md).

## Entrada 3 — integración de interfaz, SQLite y CI

**Solicitud:** el Integrante 2 pidió integrar la vista Flutter con el repositorio SQLite real, incluir las pruebas Python del MCP en CI y revisar el flujo combinado.

**Uso del agente:** preparar la rama de integración desde la rama que contenía SQLite y MCP, conectar el catálogo y las fichas al repositorio real, conservar Inicio y el tema visual, mantener Match sin puntuación de similitud, y añadir una prueba de navegación de UI más los pasos Python al workflow.

**Herramientas usadas:** Codex para revisar/editar Flutter, pruebas y Markdown; Git/PowerShell para ramas y cambios; GitHub PR/Actions para revisar la integración y CI; Flutter/Dart y `uv`/pytest para análisis, compilación y pruebas. El resultado del emulador y del APK fue comprobado manualmente por el Integrante 2 y reportado al agente.

**Decisiones y límites:** los Favoritos se mantienen durante la sesión; Match permite seleccionar dos lugares, pero no calcula similitud ni compara series ambientales. No se añadieron afirmaciones sobre equivalencia con Marte.

**Integración:** PR #3 fusionado a `main` el 2026-12-07. BrisneyRod registró revisiones `APPROVED`; la CI del PR terminó correctamente. La evidencia técnica se enlaza en [`docs/evidencia_integracion.md`](evidencia_integracion.md).

**Verificación manual reportada por el Integrante 2:** cinco pruebas Flutter y siete Python pasaron; catálogo y ficha de Arenal cargaron en un emulador sin Internet tras arranque en frío y se generó el APK release. Falta adjuntar al repositorio la captura o grabación, los datos del emulador y el hash del APK para que la evidencia sea reproducible.

## Entrada 4 — Skill, seguridad y automatización de entrega

**Solicitud:** completar tareas del Integrante 2 contra los extractos de rúbrica: Agent Skill con evidencia, modelo de seguridad, estado de interfaz/CI/cobertura/protección de `main`/APK desde CI, y README.

**Uso del agente:** se creó `.agents/skills/marsmatch-delivery-review/SKILL.md` para revisar PRs y entregas contra requisitos y evidencia; se aplicó manualmente a Match y al estado de publicación del APK. El resultado y dos escenarios están en `docs/evaluacion_skill.md`. En esa evaluación inicial se cargaron las instrucciones explícitamente. Después, una sesión nueva de Codex CLI seleccionó el Skill automáticamente; el método y resultado están en `docs/evaluacion_skill.md` y `evidencias/skill-activacion-sesion-nueva.md`. La evaluación independiente del compañero no está registrada.

**Cambios:** se prepararon `docs/seguridad.md`, `.env.example`, `.coveragerc`, workflow OSV para `pubspec.lock` y `mcp_server/uv.lock`, reportes de cobertura Flutter/Python, artifact del APK con SHA-256 y job de GitHub Release al publicar un tag `v*`. El README enlaza al equipo, Skill, CI, seguridad, evidencia y checklist de rúbrica. Se añadieron dos pruebas widget para selección Match y favoritos durante la sesión.

**Verificación ejecutada en esta rama:** `flutter analyze lib/main.dart test/widget_test.dart` terminó sin problemas. `uv run --project mcp_server pytest -q --cov --cov-report=term-missing --cov-report=xml:coverage/python.xml` pasó siete pruebas y reportó 87% total (89% paquete MCP; 85% constructor de datos). Dos intentos de `flutter test --coverage` en esa rama no produjeron salida durante más de 45 segundos y se interrumpieron. Posteriormente, Flutter CI del PR #4 y el workflow de la Release `v1.0` terminaron correctamente, ejecutando las pruebas y el build definidos en el workflow. Al corte de esta entrada aún estaban pendientes el run OSV, el Release, la protección de `main` y las capturas; esos pendientes se actualizaron en las entradas siguientes. No se afirma que la protección se haya configurado.

**Límite de la evidencia:** no se inventó aprobación del profesor ni resultado de escaneo, release o prueba automática. El conector no permitió leer la protección de ramas. La evaluación del Skill es una autoevaluación manual, no evidencia académica independiente.

### Actualización de verificación — PR #4, código `69007e4`

**Corrección:** el test nuevo de Match encontró una excepción de layout: la fila de resúmenes pedía estirarse verticalmente dentro de una lista sin altura acotada. Se cambió su alineación a `CrossAxisAlignment.start`; después se ajustaron las expectativas del test porque el nombre aparece tanto en el selector como en la tarjeta resumen.

**Verificaciones locales:** `flutter test --coverage` pasó las siete pruebas, `flutter analyze` no encontró problemas y `flutter build apk --release` generó el APK local. La instalación se comprobó en Android 14/API 34; con Wi-Fi y datos móviles desactivados cargaron Inicio, el catálogo SQLite y la ficha de Arenal. Con conectividad restaurada se abrió Match y se cambió su selector sin error. Capturas y hash del APK local están en `docs/evidencia_integracion.md` y `evidencias/`.

**Evaluación del Skill:** en una sesión nueva de Codex CLI, con un prompt que no nombraba el Skill, Codex lo seleccionó automáticamente y distinguió selector Match, build, artifact y Release. El resultado está registrado en [`docs/evaluacion_skill.md`](evaluacion_skill.md) y [`evidencias/skill-activacion-sesion-nueva.md`](../evidencias/skill-activacion-sesion-nueva.md). Esa sesión no pudo consultar la API de GitHub por un error de conexión.

**Estado remoto al corte de esa actualización:** el commit `69007e4` se subió a la rama del PR #4 y su CI seguía en curso. Artifact, OSV y Release estaban pendientes entonces; el estado posterior está registrado en la entrada de cierre de este archivo. No se afirma aprobación del profesor.


## Entrada de cierre — PR #5 y Release v1.0

**Hechos verificados:** PR #5 agregó la licencia MIT y actualizó documentación de créditos. Se fusionó en `main` como `d1bb1a6124e254da6373e77fc892c930a6038825`. Flutter CI y OSV de PR #5 pasaron. El tag `v1.0` ejecutó Flutter CI #47967746875; `verify` y `publish-release` terminaron correctamente y GitHub publicó el APK junto con `SHA256SUMS.txt`.

**Verificación manual posterior:** se descargó la APK de esa Release, se comparó su SHA-256 con el archivo de sumas y se instaló en emulador Android 14/API 34. Con Wi-Fi y datos móviles desactivados cargaron Inicio, el catálogo de seis lugares y el detalle ambiental de Arenal; después se restauró la conectividad. La evidencia visual está en `evidencias/marsmatch-v1.0-*-offline.png`; pasos, hash y límites están en [`docs/evidencia_integracion.md`](evidencia_integracion.md).

**Límites:** esta comprobación describe la APK final en un emulador, no todos los dispositivos Android. No se configuró protección de `main`, no se realizó escaneo reproducible de todo el historial Git y no se obtuvo aprobación del profesor.
