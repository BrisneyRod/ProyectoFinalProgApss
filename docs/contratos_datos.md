# Contratos compartidos de datos — MarsMatch

**Estado:** borrador v0.1; propuesta de interfaz pendiente de acuerdo de ambos integrantes  
**Versión:** 0.1  
**Responsables:** compartido (integrantes 1 y 2)  
**Relacionado con:** `docs/arquitectura.md`, `spec/spec.md`

## 1. Propósito

Acordar qué información necesita la interfaz y qué entrega el área de datos. Este documento establece contratos conceptuales para que las partes puedan desarrollarse sin depender de detalles internos de almacenamiento o diseño visual. Los nombres son propuestas y se convertirán en tipos Dart después de aprobarse.

## 2. Identificadores de ubicaciones

Se usarán identificadores estables en minúsculas con guion bajo. El nombre mostrado puede cambiar sin alterar el identificador.

| ID propuesto | Nombre mostrado |
|---|---|
| `chimborazo_arenal` | Arenal del Chimborazo |
| `galapagos_sierra_negra` | Sierra Negra, Galápagos |
| `atacama` | Desierto de Atacama |
| `death_valley` | Valle de la Muerte |
| `haughton_crater` | Cráter Haughton |
| `mcmurdo_dry_valleys` | Valles Secos de McMurdo |

Las coordenadas que se utilizarán para extraer los datos se guardarán junto a los metadatos de la fuente y se verificarán antes de importar datasets. El catálogo no debe deducir coordenadas a partir del nombre.

## 3. Contrato de lectura para la interfaz

La interfaz necesita dos consultas principales:

- `listLocations()` entrega una lista estable de ubicaciones, incluso si alguna todavía no tiene variables validadas.
- `getLocationDetail(locationId)` entrega la ficha de una ubicación, sus variables disponibles, cobertura, fuentes y limitaciones. Para un ID inexistente entrega un resultado explícito de “no encontrada”.

Las operaciones pueden ser asíncronas. El ViewModel presenta estados de carga, éxito vacío/error y éxito con datos; no expone objetos SQL ni errores internos de SQLite.

## 4. Tipos de datos conceptuales

### `LocationSummary`

- `id: String`
- `name: String`
- `regionLabel: String`
- `shortDescription: String?`

### `LocationDetail`

- `location: LocationSummary`
- `coordinates: Coordinates?` (coordenadas de extracción validadas; no necesariamente se mostrarán al usuario)
- `variables: List<VariableSeries>`
- `sources: List<DataSourceInfo>`
- `coverage: DateRange?`
- `limitations: List<String>`

### `VariableSeries`

- `code: String` (código original de la fuente)
- `displayName: String`
- `unit: String`
- `aggregation: String` (por ejemplo, media mensual o acumulado mensual, confirmado desde metadatos)
- `observations: List<Observation>` ordenadas por período
- `sourceId: String`

### `Observation`

- `periodStart: DateTime`
- `periodEnd: DateTime`
- `value: double?`; `null` significa faltante/no disponible, nunca cero por defecto

### `DataSourceInfo`

- `id: String`
- `provider: String`
- `title: String`
- `url: Uri?`
- `retrievedAt: DateTime?`
- `coverage: DateRange?`
- `notes: List<String>`
- `validationStatus: DataValidationStatus` (`pending`, `validated`, `rejected`)

### Estados de consulta

Una consulta no debe mezclar error con lista vacía. Se representará como estado de carga, resultado exitoso (con datos o sin datos) o error recuperable con mensaje apto para usuario. El detalle de la implementación queda a cargo de la capa de presentación.

## 5. Reglas de compatibilidad

- No cambiar los IDs acordados sin coordinarlo con ambas partes.
- Agregar campos opcionales es compatible; renombrar o cambiar el significado de un campo requiere actualizar este contrato y avisar a ambas partes.
- La interfaz muestra solo variables con `validationStatus = validated`.
- Código de variable, unidad, agregación y fuente deben mantenerse vinculados en toda transformación.
- Los valores faltantes permanecen explícitos; nunca se convierten silenciosamente en cero.
- El orden temporal de observaciones es ascendente y los períodos no se duplican para la misma variable y ubicación.
- El diseño visual puede presentar resúmenes, pero no debe reinterpretar o recalcular los datos científicos sin una regla aprobada.
- El contrato de comparación/ranking no se define aquí; queda condicionado a la validación científica y a una revisión aprobada de la especificación.

## 6. Decisión provisional de almacenamiento

Se propone SQLite como almacenamiento local de la aplicación. Para reducir complejidad y asegurar el uso sin conexión desde la primera apertura, se propone empaquetar una base local inicial con los datos ya verificados y copiarla al almacenamiento de la app en el primer inicio si la solución Flutter elegida lo requiere. La alternativa de importar CSV al iniciar solo se elegirá si aporta una ventaja concreta.

El esquema mínimo relacionará `locations`, `variables`, `observations` y `sources`, con claves estables y unicidad para evitar duplicados. El SQL y la estrategia de migraciones se definirán al crear la arquitectura ejecutable, antes de implementar persistencia.

## 7. Pendientes que no bloquean el inicio de UI

El integrante 2 puede iniciar diseño visual y componentes de navegación usando los seis IDs y modelos conceptuales de este contrato. Puede usar datos de presentación claramente identificados como fixtures; no debe mostrarlos como mediciones reales.

Antes de mostrar valores ambientales reales, el integrante 1 debe validar datasets, coordenadas, unidades, cobertura y procedencia. Antes de implementar comparaciones, ranking o puntuaciones, ambos deben aprobar una actualización con fuentes marcianas y método reproducible.

## 8. Aprobación

Este documento es una propuesta de contratos. Ambos integrantes deben revisarlo y acordar los cambios antes de tratarlo como interfaz estable para desarrollo paralelo.

