# Arquitectura propuesta — MarsMatch

**Estado:** borrador v0.1; pendiente de acuerdo de ambos integrantes  
**Versión:** 0.1  
**Alcance:** arquitectura de datos y análisis científico para la aplicación Flutter Android descrita en `docs/propuesta.md` y `spec/spec.md`.

## 1. Propósito y límites

Este documento propone cómo separar la interfaz, las reglas del proyecto y el almacenamiento local para que los datos ambientales puedan validarse y consultarse sin conexión. Se centra en la responsabilidad del integrante 1: fuentes de datos, modelos, procesamiento, repositorios, cálculo científico y servidor MCP propuesto.

La arquitectura no implica que los datasets estén validados ni que el algoritmo de similitud ya esté definido. No se mostrarán resultados de similitud hasta que sus fuentes y método estén documentados y aprobados en la especificación.

## 2. Vista general

```mermaid
flowchart TD
    UI[Presentación Flutter] --> VM[ViewModels / ChangeNotifier]
    VM --> UC[Casos de uso]
    UC --> PORT[Contratos de dominio]
    PORT --> REPO[Repositorios concretos]
    REPO --> DB[(SQLite local)]
    REPO --> SEED[Datos verificados incluidos]
    UC --> SIM[Servicio de similitud validado]
    MCP[Servidor MCP local, solo lectura] --> PORT
```

Las dependencias apuntan hacia el dominio: la interfaz depende de casos de uso y estos dependen de contratos; las implementaciones de almacenamiento satisfacen esos contratos. La aplicación móvil no requiere backend remoto para el MVP.

## 3. Capas y responsabilidades

### Presentación

- Pantalla de exploración y pantalla de detalle ambiental.
- ViewModels (por ejemplo, `ChangeNotifier`) que exponen estado de carga, datos y errores recuperables.
- No interpreta CSV ni decide reglas científicas.

### Dominio

- Entidades y tipos de valor independientes de Flutter y SQLite.
- Casos de uso como `ListLocations`, `GetLocationDetail` y, solo tras aprobación científica, `CompareLocationToMars`.
- Contratos abstractos de repositorio y reglas de validación del dominio.
- Servicio puro de similitud con parámetros y resultado explicables, cuando sea aprobado.

### Datos

- Adaptador de importación para los CSV de NASA POWER y futuras fuentes marcianas autorizadas.
- Validación de encabezados, tipos, unidades, rango temporal, coordenadas y valores ausentes (incluido el marcador `-999` si se confirma en el archivo fuente).
- Repositorios concretos y fuente local SQLite.
- Metadatos de fuente, versión/fecha de descarga, cobertura, unidades y limitaciones.
- La importación nunca convierte silenciosamente un valor faltante en cero.

### Integración MCP propuesta

- Servidor local de solo lectura para consultar ubicaciones, metadatos y resúmenes de datos validados durante el desarrollo.
- Accede a través de los mismos contratos o una capa de consulta dedicada; no contiene credenciales ni permite escritura arbitraria.
- El servidor MCP no es una dependencia de ejecución de la app Android.
- Su alcance, SDK y transporte se decidirán en `docs/mcp.md` tras revisar herramientas y requisitos académicos.

## 4. Organización lógica propuesta

La siguiente estructura es orientativa y se ajustará a las convenciones reales de Flutter cuando se cree el esqueleto:

```text
lib/
  app/                 # composición de dependencias y navegación
  core/                # errores, tipos compartidos y utilidades pequeñas
  features/locations/
    presentation/      # explorador, detalle, ViewModels
    domain/             # entidades, casos de uso, contratos
    data/               # DTO, importación, SQLite y repositorios
  features/similarity/  # dominio y datos de comparación, solo tras validación
  features/sources/     # consulta y presentación de procedencia
mcp_server/             # herramienta de consulta local, fuera del runtime móvil
assets/data/             # archivos de datos verificados empaquetados, si se elige seed
```

Esta organización no exige crear todos los directorios ahora. Se materializará al aprobar arquitectura y contratos.

## 5. Contratos de dominio propuestos

Los tipos siguientes describen el contrato conceptual, no código Dart definitivo.

### `Location`

- `id`: identificador estable, por ejemplo `chimborazo_arenal`.
- `name`: nombre mostrado.
- `region`: país o región.
- `latitude`, `longitude`: coordenadas usadas para obtener el dato; deben verificarse frente al sitio representado.
- `description`: resumen educativo con fuente si contiene afirmaciones científicas.

### `EnvironmentalVariable`

- `code`: identificador de fuente, por ejemplo `T2M` o `PRECTOTCORR`.
- `displayName`: etiqueta legible.
- `unit`: unidad declarada por la fuente y validada.
- `aggregation`: significado temporal del valor (media, suma, máximo u otro según metadatos).

### `EnvironmentalObservation`

- `locationId` y `variableCode`.
- `periodStart`, `periodEnd` o período mensual inequívoco.
- `value`: número válido; ausencias se representan como ausencia explícita, nunca como cero implícito.
- `sourceId`: referencia al registro de procedencia.

### `DataSource`

- `id`, `provider`, `title`, `url`.
- `retrievedAt` y versión/identificación del archivo.
- `coverageStart`, `coverageEnd`, unidades y limitaciones.
- `isValidated` y notas de validación enlazadas a evidencia del repositorio.

### `SimilarityResult` (condicionado)

- `locationId`, `referenceId`, `methodVersion`.
- `score` y escala declarada.
- contribuciones por variable, variables omitidas y motivo.
- referencias, parámetros/pesos y limitaciones.

No se construirá ni persistirá `SimilarityResult` para el producto hasta que se apruebe el método científico.

## 6. Interfaces de repositorio propuestas

En términos conceptuales, el dominio necesita operaciones equivalentes a:

- `LocationRepository.listLocations()` → lista de ubicaciones.
- `LocationRepository.getLocation(id)` → ubicación o ausencia explícita.
- `ClimateRepository.getObservations(locationId, period?)` → observaciones verificadas y metadatos asociados.
- `SourceRepository.getSourcesFor(locationId)` → procedencia y limitaciones.
- `SimilarityRepository` o servicio de dominio → no se define como interfaz operativa hasta aprobar la investigación.

Los errores de almacenamiento se traducen a resultados comprensibles en la presentación; los detalles SQL no cruzan hacia UI.

## 7. Persistencia y consulta sin conexión

La implementación seleccionada es una base SQLite preconstruida y empaquetada como asset. `SeedDatabase` copia la base al directorio privado de la app en el primer uso, y `SqliteLocationRepository` la consulta en modo de solo lectura. El flujo se verificó sin Internet; el resultado y sus límites de evidencia están en `docs/evidencia_integracion.md`.

El esquema implementado relaciona ubicaciones, variables, observaciones temporales y fuentes. Las claves y restricciones evitan duplicados. Los cambios futuros de esquema o migraciones deberán documentarse y probarse antes de publicarse.

### Implementación actual de la capa climática

La primera integración Android usa el SQLite generado por `tools/build_climate_db.py`, empaquetado como `assets/data/marsmatch.sqlite`. `SeedDatabase` lo copia al directorio privado de bases del dispositivo la primera vez que se consulta y abre la copia en modo de solo lectura. El nombre `marsmatch_seed_v1.sqlite` identifica la versión del esquema; un cambio incompatible debe incrementar esa versión y empaquetar una nueva seed. `SqliteLocationRepository` implementa el catálogo y el detalle ambiental sobre el contrato conceptual de `docs/contratos_datos.md`.

Esta capa entrega datos y procedencia; no define pantallas ni comparación con Marte. El contrato compartido y la estrategia de evolución del seed conservan el estado de revisión indicado al inicio del documento.

## 8. Flujo de datos

1. Obtener cada dataset desde su fuente identificada y conservar el original fuera de modificaciones manuales no trazables.
2. Registrar URL, fecha de descarga y metadatos disponibles.
3. Validar formato, columnas, coordenadas, cobertura, unidades, duplicados, rangos y marcadores de faltantes.
4. Transformar a un formato normalizado sin perder vínculo al archivo y campo de origen.
5. Revisar manualmente incidencias y documentar decisiones.
6. Cargar únicamente datos validados a la base local.
7. Consultar por repositorio y exponerlos en la ficha con fuente, período y límites.

La comparación marciana añade un flujo separado de selección y validación de fuentes, compatibilidad de variables y evaluación del método; no se deduce directamente de los datos terrestres.

## 9. Errores y datos incompletos

- Archivo o fuente inaccesible: registrar el fallo y no declarar los datos disponibles.
- Columna o unidad inesperada: detener la importación y revisar el dataset.
- Marcador de ausencia, valor no numérico o registro incompleto: representar como faltante o rechazar según regla documentada.
- Coordenadas o período no coincidentes: marcar incidencia y evitar atribuir el registro al sitio sin revisión.
- Error de consulta local: traducir a estado de error recuperable para la interfaz.

## 10. Verificación de la arquitectura

Antes de considerar la arquitectura implementada, las pruebas deben demostrar al menos:

- mapeo correcto de una fila fuente con unidades y período;
- rechazo o tratamiento explícito de valores faltantes y marcadores;
- relación correcta entre ubicación, observaciones y fuente;
- consulta de catálogo y detalle desde almacenamiento local;
- comportamiento ante ubicación inexistente y fallo de persistencia;
- ejecución del flujo principal de exploración a detalle.

La integración actual cuenta con análisis y pruebas Flutter, pruebas Python para MCP y el constructor de datos, compilación del APK en CI y una verificación manual sin Internet reportada por el Integrante 2. La evidencia registrada y los artefactos aún por adjuntar están en `docs/evidencia_integracion.md`. Estos criterios siguen siendo la guía para futuras modificaciones y no implican que cada caso enumerado tenga una prueba automatizada dedicada.

## 11. Decisiones y aprobaciones pendientes

- Revisar y aprobar formalmente los nombres/campos del contrato compartido y los borradores de arquitectura y especificación.
- Mantener los datos y sus límites conforme a `docs/validacion_ubicaciones.md`; no inferir representatividad local a partir de las coordenadas del producto NASA POWER.
- Seleccionar fuentes marcianas y decidir si comparación/ranking entra en una revisión futura del MVP.
- Definir la tarea y evaluación del Agent Skill según la rúbrica oficial.
- Registrar la versión mínima de Android y el entorno de entrega cuando se confirme el criterio del curso.

