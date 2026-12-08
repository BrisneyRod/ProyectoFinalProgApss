# Seguridad — MarsMatch

**Alcance:** app Flutter Android con datos públicos NASA POWER empaquetados en SQLite y un servidor MCP local de desarrollo por `stdio`. La app no tiene cuentas, backend remoto ni credenciales requeridas.

## Activos y límites de confianza

| Activo o frontera | Riesgo principal | Control actual | Límite / acción |
|---|---|---|---|
| SQLite empaquetada y copia local | Base dañada o reemplazada | Asset versionado; constructor reproducible; la app abre la copia local en modo de solo lectura. | No hay verificación criptográfica en runtime; los datos empaquetados son públicos. |
| Argumentos MCP | Inyección SQL o lectura fuera del catálogo | Consultas fijas, parámetros enlazados, SQLite `mode=ro`, `PRAGMA query_only`; tests cubren entrada tipo inyección y escritura. | Mantener el servidor en un host local de confianza; no exponerlo por red sin otro diseño de seguridad. |
| CSV del constructor | Datos mal formados, coordenadas inesperadas o valores inválidos | Validación de estructura, finitud, cobertura, coordenadas, rangos amplios y faltantes; errores detienen la generación. | Los controles técnicos no validan por sí solos una analogía científica. |
| URLs de fuentes | Salida de la aplicación a sitio externo | Se muestran referencias de procedencia; abrirlas depende de una acción del usuario. | Mantener enlaces HTTPS y revisar las fuentes al actualizar los datos. |
| Dependencias | Vulnerabilidades conocidas o paquetes alterados | Lockfiles de Dart y Python; workflow OSV en PR, push a `main` y semanal. Los checks de PR #5 pasaron. | Revisar alertas y actualizar con pruebas; OSV no es una auditoría integral. |
| Secretos y datos personales | Filtración de credenciales o información personal | La app no requiere login ni recoge datos personales; `.env.example` no contiene secretos. | No se registró una auditoría completa del historial ni el estado de secret scanning en GitHub. No subir `.env` real. |
| Rama `main` | Cambios sin revisión o con CI fallida | La regla de protección de `main` exige pull request y una aprobación para el último cambio; se aplica a administradores. | GitHub no mostró los checks Flutter CI/OSV para agregarlos como requisitos. Mantener la revisión requerida y configurar checks obligatorios si GitHub los ofrece. |

## Configuración

- La app no necesita API keys, tokens ni credenciales.
- `MARSMATCH_DB_PATH` es opcional para ejecutar el MCP local contra otra copia compatible de SQLite; si no se define, se usa el asset del repositorio.
- `.env.example` documenta la variable opcional sin valores sensibles. No crear ni subir un `.env` con secretos.
- Ante una credencial filtrada, revocarla primero y revisar historial/logs antes de volver a publicar.

## CI y publicación

- `pubspec.lock` y `mcp_server/uv.lock` fijan las dependencias revisadas por el workflow OSV.
- El job `publish-release` es el único que recibe `contents: write`, tras pasar `verify` y confirmar que el commit del tag pertenece a `main`.
- La Release [`v1.0`](https://github.com/BrisneyRod/ProyectoFinalProgApss/releases/tag/v1.0) está publicada con `app-release.apk` y `SHA256SUMS.txt`; comparar el checksum antes de instalar o redistribuir.
- La regla de protección de `main` está activa: requiere pull request, una aprobación para el último cambio, invalida aprobaciones antiguas, se aplica a administradores y no permite force push ni borrado. GitHub no mostró los checks Flutter CI/OSV para agregarlos como requisitos; el escaneo completo del historial sigue pendiente.

## Límites

Este modelo cubre los riesgos conocidos del MVP actual. Una comparación con datos marcianos, entradas nuevas, API remota, cuentas, transporte MCP en red o sincronización requieren revisar amenazas, privacidad y validación antes de implementarse.
