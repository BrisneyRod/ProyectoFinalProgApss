# Arquitectura implementada — MarsMatch

**Estado:** describe la implementación integrada en `main` (`d1bb1a6`). La comparación Tierra–Marte sigue fuera del MVP.
**Plataforma:** Flutter/Dart para Android; entrega como APK.

## Vista general

```mermaid
flowchart TD
    UI[Widgets Flutter: inicio, catálogo, Match, favoritos y detalle] --> STATE[Estado de navegación y UI]
    STATE --> PORT[LocationRepository: contrato de dominio]
    PORT --> IMPL[SqliteLocationRepository]
    IMPL --> SEED[SeedDatabase]
    SEED --> ASSET[(SQLite empaquetada como asset)]
    BUILDER[CSV NASA POWER + constructor Python] --> DB[(SQLite generada)]
    DB --> ASSET
    MCP[Servidor MCP local, solo lectura] --> ASSET
```

La aplicación móvil no usa backend remoto. La base incluida permite consultar lugares y observaciones cuando el dispositivo no tiene Internet.

## Capas y responsabilidades observadas

### Presentación

- `lib/main.dart` contiene `MarsMatchApp`, `MarsMatchShell` y las vistas de Inicio, Lugares, Match y Favoritos.
- `lib/features/locations/presentation/` contiene el explorador y la ficha ambiental.
- `MarsMatchShell` administra el índice de navegación, los dos IDs seleccionados para Match y el conjunto de favoritos en memoria. Esos favoritos no persisten al cerrar la app.
- La consulta inicial usa `FutureBuilder` y presenta estados de carga, catálogo vacío y error recuperable. La UI recibe un repositorio inyectable para poder probarla.
- El diseño separa responsabilidades, pero no implementa una capa formal de ViewModels/ChangeNotifier ni casos de uso independientes. No se afirma que sea MVVM completo.

### Dominio

- `lib/features/locations/domain/models.dart` define los modelos de ubicación, detalle, variables, observaciones, fuentes y rangos de fecha.
- `LocationRepository` declara operaciones asíncronas para listar el catálogo y consultar un detalle. La interfaz Flutter depende de este contrato.

### Datos

- `tools/build_climate_db.py` procesa CSV locales y genera `data/processed/marsmatch.sqlite` con validaciones documentadas.
- `assets/data/marsmatch.sqlite` es la base empaquetada en Flutter.
- `SeedDatabase` copia el asset al almacenamiento privado del dispositivo si hace falta y abre la copia en modo de solo lectura.
- `SqliteLocationRepository` implementa el contrato usando SQLite, parámetros enlazados y filtros de estado de validación. Traduce filas al modelo de dominio.
- `AppDependencies.create()` compone la base semilla y el repositorio para la app; los tests pueden inyectar un repositorio de prueba.

### MCP de desarrollo

`mcp_server/` es un proceso Python local separado del APK. Expone consultas de solo lectura sobre ubicaciones, metadatos y observaciones mensuales. Usa SQLite `mode=ro`, `PRAGMA query_only`, consultas acotadas y argumentos parametrizados. Las anotaciones MCP no se tratan como control de seguridad; el límite efectivo está en el acceso de solo lectura y las operaciones disponibles.

## Flujo principal

1. La app crea `AppDependencies` y obtiene `LocationRepository`.
2. `MarsMatchShell` solicita el catálogo de manera asíncrona.
3. El repositorio accede a `SeedDatabase`, que usa el asset local; no necesita red.
4. La selección de un lugar abre `LocationDetailPage`, que consulta el detalle a través del mismo contrato.
5. La ficha muestra las variables validadas, unidades, períodos, fuentes y límites disponibles.

## Decisiones y límites

- SQLite empaquetada fue elegida para uso sin conexión y se verificó en la APK de la Release `v1.0`.
- No hay cuentas, credenciales ni backend remoto en el MVP.
- Match permite elegir dos lugares y muestra sus nombres; no compara series, no calcula porcentajes, puntajes ni ranking.
- Los Favoritos se conservan en memoria durante la sesión.
- La base usa datos mensuales NASA POWER en grilla/modelo; no son mediciones de estaciones locales ni mediciones de Marte.
- Un cambio a comparación requiere fuentes marcianas, variables comparables, método, tratamiento de faltantes y actualización aprobada de la especificación.

## Evidencia y pruebas

La composición de dependencias está en `lib/app/app_dependencies.dart`; dominio en `lib/features/locations/domain/`; SQLite en `lib/features/locations/data/local/`; vistas de datos en `lib/features/locations/presentation/`; pruebas en `test/` y `mcp_server/tests/`. CI ejecuta análisis, Flutter tests, Python tests, cobertura y build APK.
