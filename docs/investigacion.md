# Investigación aplicada — servidor MCP local de MarsMatch

**Estado:** borrador preparado por el Integrante 1; pendiente de revisión del equipo.
**Fecha:** 2026-12-07
**Tema:** uso del Model Context Protocol (MCP) para consultar datos ambientales locales desde un agente de desarrollo.

## 1. Qué se investigó y por qué

Se investigó el SDK oficial de Python para MCP, su API estable v2, las herramientas tipadas y el transporte local `stdio`. MCP permite que un host compatible descubra y llame funciones del proyecto mediante un protocolo común. Es pertinente para MarsMatch porque el agente puede consultar el catálogo y sus datos NASA POWER de forma estructurada durante el desarrollo, sin añadir un backend a la aplicación Android.

La rúbrica del curso requiere usar o construir un servidor MCP y documentarlo. La división del equipo asigna el servidor local de consulta al Integrante 1.

## 2. Fuentes consultadas

- [MCP Python SDK oficial — inicio y prueba con un cliente en memoria](https://py.sdk.modelcontextprotocol.io/get-started/). Consultado el 2026-12-07.
- [MCP Python SDK oficial — herramientas, validación de argumentos y anotaciones](https://py.sdk.modelcontextprotocol.io/servers/tools/). Consultado el 2026-12-07.
- [MCP Python SDK oficial — instalación y requisito de Python](https://py.sdk.modelcontextprotocol.io/get-started/installation/). Consultado el 2026-12-07.
- [Repositorio oficial del SDK](https://github.com/modelcontextprotocol/python-sdk). Consultado el 2026-12-07.

Se eligió la API `MCPServer` del SDK v2 y `stdio`, que ejecuta el servidor localmente como proceso hijo de un host compatible. El paquete resuelto y bloqueado para reproducibilidad es `mcp==2.3.0` en `mcp_server/uv.lock`.

## 3. Aplicación en el proyecto

La implementación está en `mcp_server/` y no se incluye en el runtime Android. Expone tres herramientas sin escritura:

- `list_locations`: IDs, nombres y regiones del catálogo.
- `get_location_overview`: coordenadas, variables disponibles, fuentes, cobertura y límites.
- `get_monthly_observations`: hasta doce observaciones validadas de una variable y un año.

El servidor abre `assets/data/marsmatch.sqlite` con `mode=ro`, activa `PRAGMA query_only`, usa consultas SQL fijas y enlaza los argumentos como parámetros. Filtra las observaciones por `validation_status = validated`; preserva los faltantes como `null`. No expone SQL arbitrario, escritura, resúmenes derivados, ranking ni comparación con Marte.

Archivos y cambio aplicado:

- Servidor: `mcp_server/src/marsmatch_mcp/server.py`.
- Dependencias: `mcp_server/pyproject.toml` y `mcp_server/uv.lock`.
- Pruebas: `mcp_server/tests/test_server.py`.
- Documentación operativa y de seguridad: `docs/mcp.md`.
- Commit: `db24731` (`feat(mcp): add read-only local SQLite server`), en la rama `feat/integrante-1-mcp`.

## 4. Resultados y límites

El servidor publica las tres herramientas y puede consultar la base SQLite empaquetada. No necesita credenciales ni conexión de red para leerla. El prototipo no forma parte de la app móvil. Se integró en `main` mediante el PR #3 junto con la interfaz y la CI; las revisiones y el resultado del workflow están enlazados en [`docs/evidencia_integracion.md`](evidencia_integracion.md). Este avance de implementación no convierte en aprobado el borrador de investigación: sigue pendiente el acuerdo académico del equipo.

Las anotaciones MCP de solo lectura son metadatos para el host, no un control de seguridad. La protección efectiva de esta implementación está en abrir SQLite con `mode=ro`, activar `query_only` y ofrecer únicamente operaciones de consulta con parámetros. El servidor solo debe configurarse en un host local de confianza.

## 5. Verificación y errores corregidos

Comando ejecutado el 2026-12-07:

```powershell
uv sync --locked --project mcp_server --extra dev
uv run --project mcp_server pytest -q
```

Resultado observado: **7 pruebas pasaron**. Tres usan un cliente MCP en memoria y consultan el asset SQLite real o una fixture sintética para comprobar las herramientas, el filtrado de fuentes rechazadas, valores `null`, entrada tipo inyección SQL y bloqueo de escritura. Cuatro ejercitan el parser y constructor de la base con CSV sintéticos: estructura completa, coordenadas, plausibilidad, conversión del sentinel `-999` a `NULL`, fechas mensuales y cantidad de observaciones.

Durante el desarrollo se detectaron y corrigieron estos errores del agente:

1. El primer test del catálogo esperaba IDs en orden alfabético por ID. Falló porque la consulta ordena por el nombre visible; se corrigió la expectativa para reflejar el contrato real.
2. Al corregir una fixture quedó dos veces la clave `location_note` en un mapa Dart. `flutter analyze` detectó `equal_keys_in_map`; se eliminó la entrada duplicada y el análisis quedó limpio.
3. La primera ejecución de pytest no podía importar `marsmatch_mcp` porque faltaba configurar el empaquetado del directorio `src/`. Se añadió `setuptools` con descubrimiento de paquetes y pytest pasó.
4. `git diff --check` detectó espacios finales en el borrador Markdown. Se quitaron antes de guardar el cambio.

La CI ya ejecuta las pruebas Python junto con análisis y pruebas Flutter, y la compilación del APK. El workflow del PR #3 terminó en éxito (run 47937652167). La documentación de investigación permanece como borrador hasta que el equipo revise su contenido y confirme el alcance MCP exigido por la rúbrica.
