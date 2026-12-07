# Base SQLite local empaquetada

`data/processed/marsmatch.sqlite` se genera de forma reproducible desde los CSV originales de NASA POWER en [`data/raw/nasa_power/`](../raw/nasa_power/):

```powershell
python tools/build_climate_db.py
Copy-Item data/processed/marsmatch.sqlite assets/data/marsmatch.sqlite -Force
```

La copia de `assets/data/` es el asset que Flutter empaqueta, según `pubspec.yaml`. Mantener ambos archivos sincronizados después de regenerar la base. `SeedDatabase` copia el asset al directorio privado de bases de datos de Android en el primer uso y abre esa copia en modo de solo lectura.

La base contiene seis ubicaciones, nueve variables, seis registros de procedencia y 15 552 observaciones mensuales (6 x 9 x 24 x 12), desde enero de 2001 hasta diciembre de 2024. No importa la columna anual `ANN`. Cada observación conserva el inicio y fin de su período; los valores faltantes se guardan como `NULL`, nunca como cero.

El esquema relaciona `locations`, `variables`, `data_sources` y `observations`. La clave primaria evita observaciones duplicadas para una misma ubicación, variable y período. Las fuentes conservan URL, fecha de consulta, cobertura, nombre del archivo original, SHA-256 y estado de validación.

## Estado de implementación

La base empaquetada, los modelos de dominio, `LocationRepository`, `SqliteLocationRepository`, el explorador y el detalle ambiental ya están implementados en la rama del Integrante 1 y forman parte del PR #2. Están pendientes de revisión e integración; no son implementación faltante. Las pruebas del repositorio están en `test/features/locations/data/local/sqlite_location_repository_test.dart`.

El estado `validated` solo representa las comprobaciones acotadas de archivo, metadatos, faltantes y plausibilidad descritas en [`docs/validacion_ubicaciones.md`](../../docs/validacion_ubicaciones.md). No certifica mediciones de estaciones locales, representatividad geológica ni equivalencia con Marte. NASA POWER sigue siendo un producto de grilla/modelo.
