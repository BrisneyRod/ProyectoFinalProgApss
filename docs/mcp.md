# Servidor MCP local — MarsMatch

**Estado:** implementado e integrado en `main` mediante el PR #3, fusionado el 2026-12-07. La revisión del código y la CI de integración quedaron registradas en GitHub; la aceptación académica del diseño MCP aún debe confirmarse en los documentos compartidos.
**Responsable:** Integrante 1.
**Alcance:** consulta de solo lectura de la base SQLite NASA POWER para apoyar el desarrollo y la inspección de datos. No forma parte del runtime de la app Android.

## Objetivo y criterios de aceptación

El servidor permite a un host compatible con MCP consultar la misma base local empaquetada que usa MarsMatch, sin ejecutar SQL proporcionado por el cliente ni modificar la base. Para considerar esta primera versión aceptable:

- El host puede descubrir y llamar herramientas MCP para listar ubicaciones, consultar una ficha y obtener observaciones mensuales de una variable y año.
- Las consultas ambientales solo devuelven filas asociadas a una fuente con `validation_status = validated`.
- Se preservan valores faltantes como `null`; no se convierten a cero ni se generan resúmenes científicos.
- La conexión SQLite se abre en modo de solo lectura, y las consultas usan parámetros enlazados.
- Las pruebas cubren el protocolo, el conjunto real empaquetado y una fixture sintética claramente identificada.

La implementación está en `mcp_server/`, fuera de la app Flutter. La propuesta se apoya en el servidor MCP local de solo lectura descrito en `docs/arquitectura.md`; la aceptación formal del diseño y su actualización coordinada en la arquitectura todavía corresponden a ambos integrantes.

## Transporte y dependencias

- SDK: [MCP Python SDK oficial](https://py.sdk.modelcontextprotocol.io/), línea estable v2.
- Runtime: Python 3.11 o posterior.
- Transporte: `stdio`, adecuado para un host local que inicia el servidor como proceso hijo.
- Persistencia: `assets/data/marsmatch.sqlite`, la misma seed declarada en Flutter.
- Dependencias y versiones resueltas: `mcp_server/pyproject.toml` y `mcp_server/uv.lock`.

La app Android no instala ni depende del proceso MCP. El servidor tampoco abre un puerto ni necesita credenciales o conexión a Internet para consultar la base.

## Herramientas expuestas

| Herramienta | Entrada | Resultado |
|---|---|---|
| `list_locations` | Ninguna | IDs, nombres y regiones del catálogo local. |
| `get_location_overview` | `location_id` | Coordenadas, variables disponibles, unidades, descripción temporal, cantidad y rango de observaciones, fuentes, cobertura y límites. Devuelve `found: false` para un ID inexistente. |
| `get_monthly_observations` | `location_id`, `variable_code`, `year` entre 2001 y 2024 | Hasta doce observaciones del año, con fechas de inicio/fin, unidad, fuente y valor numérico o `null`. |

La ficha reporta metadatos y conteos, no calcula promedios o puntuaciones. Los resultados conservan las notas de la ubicación y la advertencia de que NASA POWER es un producto de grilla/modelo, no una estación local. No se ofrece una herramienta de SQL arbitrario, escritura, similitud o ranking.

## Seguridad y límites

- Cada conexión usa URI SQLite `mode=ro` y `PRAGMA query_only = ON`.
- Las consultas tienen SQL fijo y enlazan los IDs, códigos y fechas como parámetros; los argumentos no se concatenan a sentencias.
- Los únicos datos expuestos pertenecen a las ubicaciones y variables que existen en la base MarsMatch. Un ID desconocido produce un resultado explícito de no encontrado.
- Las anotaciones MCP de solo lectura ayudan al host a interpretar las herramientas, pero no se consideran control de seguridad; el límite efectivo es SQLite en solo lectura y la ausencia de herramientas de escritura.
- `MARSMATCH_DB_PATH` permite indicar otra copia local con el mismo esquema. No debe apuntarse a bases con datos privados.
- El proceso es local por `stdio`; no publica un servicio de red. Como cualquier servidor MCP local, solo debe configurarse en un host de confianza que tenga acceso al repositorio.

## Instalación, ejecución y prueba

Desde la raíz del repositorio:

```powershell
uv sync --project mcp_server --extra dev
uv run --project mcp_server pytest -q
uv run --project mcp_server mcp dev mcp_server/src/marsmatch_mcp/server.py
```

Los comandos están escritos para ejecutarse desde la raíz del repositorio. `mcp dev` abre el MCP Inspector y lanza el servidor por `stdio`; el Inspector requiere Node.js/`npx`. En un cliente MCP local se configura `uv` para ejecutar `python -m marsmatch_mcp.server` con `mcp_server/` como directorio de trabajo.

Ejemplos de llamadas en el Inspector:

```json
{"name":"list_locations","arguments":{}}
```

```json
{"name":"get_location_overview","arguments":{"location_id":"atacama"}}
```

```json
{"name":"get_monthly_observations","arguments":{"location_id":"atacama","variable_code":"T2M","year":2024}}
```

## Verificación registrada

El 2026-12-07 se ejecutó `uv run --project mcp_server pytest -q`: **7 pruebas pasaron** en total. Tres conectan un cliente MCP en memoria y verifican las herramientas con la base empaquetada y una fixture sintética. Cuatro cubren el parser y el constructor SQLite: archivo completo, coordenadas incorrectas, valor fuera de rango, generación de 15 552 observaciones, conversión de `-999` a `NULL` y fecha de fin de febrero bisiesto.

El workflow `.github/workflows/flutter-ci.yml` ejecuta análisis, pruebas Flutter, pruebas Python y compilación del APK en cada pull request a `main`. La ejecución de CI del PR #3 terminó correctamente: [run 47937652167](https://github.com/BrisneyRod/ProyectoFinalProgApss/actions/runs/47937652167). El registro de esta integración y las comprobaciones manuales comunicadas por el equipo están en [`docs/evidencia_integracion.md`](evidencia_integracion.md).

Referencias oficiales consultadas:

- [MCP Python SDK — inicio y cliente de prueba en memoria](https://py.sdk.modelcontextprotocol.io/get-started/)
- [MCP Python SDK — herramientas y anotaciones de solo lectura](https://py.sdk.modelcontextprotocol.io/servers/tools/)
- [MCP Python SDK — instalación y versiones de Python](https://py.sdk.modelcontextprotocol.io/get-started/installation/)
