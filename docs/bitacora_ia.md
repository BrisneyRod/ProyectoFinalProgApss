# Bitácora de uso de IA — MarsMatch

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

**Pendiente:** revisión del Integrante 2, integrar al workflow de CI y añadir aquí las futuras decisiones y verificaciones del equipo.

## Entrada 2 — pruebas del constructor de datos

**Solicitud y objetivo:** ampliar la verificación de la responsabilidad de datos del Integrante 1 mientras siguen pendientes las revisiones de integración.

**Cambio:** se añadieron cuatro pruebas para `tools/build_climate_db.py`, usando CSV sintéticos identificados en las pruebas como fixtures. Cubren estructura, coordenadas, valores fuera de límites amplios y la creación de la base con seis ubicaciones, nueve variables, 15 552 observaciones, `-999` convertido a `NULL` y fin de mes bisiesto. Se corrigió además el docstring del constructor, que decía incorrectamente que la base aún no se empaquetaba.

**Error del agente detectado:** pytest no encontró el namespace `tools` al importar el constructor desde la carpeta de pruebas. Un intento de configurar la ruta en pytest no resolvió el aislamiento de importación. Se cambió la prueba para cargar el archivo por su ruta absoluta derivada de `__file__`; `uv run --project mcp_server pytest -q` pasó con siete pruebas.

**Estado:** pruebas locales verificadas; queda incluirlas en el workflow de CI junto con el resto de pruebas Python.
