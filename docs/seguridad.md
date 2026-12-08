# Seguridad — MarsMatch

**Alcance:** app Flutter Android con datos climáticos empaquetados en SQLite y un servidor MCP local de desarrollo por `stdio`. No hay cuentas, backend remoto ni credenciales requeridas por la app.

## Activos y límites de confianza

| Activo o frontera | Riesgo principal | Control actual | Estado/resto |
|---|---|---|---|
| `assets/data/marsmatch.sqlite` y copia privada local | Base alterada, dañada o reemplazada | Asset versionado; constructor reproducible; la app abre la copia SQLite de solo lectura. | El APK incluye datos públicos. No hay verificación criptográfica de integridad en runtime. |
| Argumentos de herramientas MCP | Inyección SQL o solicitudes fuera del catálogo | SQL fijo, parámetros enlazados, `mode=ro` y `PRAGMA query_only`; pruebas cubren entrada de inyección y bloqueo de escritura. | El host debe ser local/de confianza; no exponer el proceso MCP por un transporte de red sin un diseño de seguridad nuevo. |
| CSV de entrada del constructor | CSV mal formado, coordenadas/unidades inesperadas o valores inválidos | Validación de columnas, cobertura, coordenadas, finitud, rangos amplios, orden de temperaturas y faltantes; errores detienen la generación. | Revisar cambios de fuente y de reglas con el responsable de datos. Los rangos son filtros técnicos, no validación científica de analogía. |
| URL de fuente abierta desde una ficha | El usuario sale de la app a un sitio externo | Se muestran referencias de procedencia; abrirlas depende de la acción del usuario. | Mantener URLs en HTTPS y revisar la fuente al actualizar los datos. |
| Dependencias Flutter y Python | Vulnerabilidad conocida o actualización maliciosa | `pubspec.lock` y `mcp_server/uv.lock`; workflow OSV escanea ambas lockfiles en PR, `main` y semanalmente. | Revisar alertas y actualizar con pruebas; el resultado de escaneo de este cambio queda pendiente de CI. |
| Credenciales y datos del usuario | Filtración de tokens o datos personales | La aplicación no requiere login ni recoge datos personales; no se requieren secretos. `.env.example` solo documenta un path local opcional del MCP. | Verificar historial y settings de secret scanning en GitHub; no guardar `.env` real ni datos personales en fixtures o prompts. |
| Rama `main` | Cambios sin revisión o CI fallida | PR #3 se integró con revisiones y CI verde. | Regla de protección no verificable desde el conector actual; el propietario debe exigir PR y los checks `Flutter CI / verify` y el scan de dependencias en Settings → Branches/Rulesets. |

## Datos de configuración

- La app y el MCP no necesitan API keys, tokens ni credenciales.
- `MARSMATCH_DB_PATH` es opcional para ejecutar localmente el MCP contra otra copia compatible de SQLite; en ausencia de la variable se usa el asset del repositorio.
- `.env.example` no contiene valores secretos. No se debe crear ni subir un `.env` local.
- Ante una credencial filtrada: revocarla primero, rotar cualquier secreto derivado y revisar historial/logs antes de volver a publicar.

## Dependencias, CI y publicación

- Mantener los lockfiles actualizados al cambiar dependencias.
- OSV-Scanner revisa versiones bloqueadas en Dart y Python. La cobertura del escáner y su conclusión se verifican en cada run; una ausencia de hallazgos no equivale a una auditoría integral de seguridad.
- El job de publicación de release es el único que recibe `contents: write`, y solo corre para tags `v*` después de que CI pase y se compruebe que el commit del tag pertenece al historial de `main`.
- Los artefactos de APK incluyen `SHA256SUMS.txt`; comparar el checksum antes de instalar o distribuir el archivo.
- No publicar `v1.0` hasta que el equipo confirme el alcance, la revisión y los entregables académicos.

## Límites

Este modelo cubre los riesgos conocidos del MVP actual. Una comparación con datos marcianos, nuevas entradas de usuario, API remota, cuentas, transporte MCP en red o sincronización requieren revisar amenazas, privacidad y validación antes de implementarse.
