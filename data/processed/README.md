# Dataset local de preparación

`marsmatch.sqlite` es una base SQLite generada a partir de los CSV originales de [`data/raw/nasa_power/`](../raw/nasa_power/). Se construye de forma reproducible con:

```powershell
python tools/build_climate_db.py
```

La base contiene seis ubicaciones, nueve variables, seis registros de procedencia y 15 552 observaciones mensuales (6 × 9 × 24 × 12), de enero de 2001 a diciembre de 2024. No importa la columna anual `ANN`; la tabla `observations` guarda cada mes con inicio y fin de período. El valor `-999`, si aparece en una futura respuesta, se conserva como `NULL`.

El esquema relaciona `locations`, `variables`, `data_sources` y `observations`, con clave primaria por ubicación, variable y período para impedir duplicados. La tabla `data_sources` conserva URL, fecha de descarga, cobertura, nombre de archivo original, SHA-256 y estado de validación.

**Estado actual:** base de preparación. Las fuentes tienen `validation_status = validated` únicamente para integridad estructural, metadatos, faltantes y filtros amplios de plausibilidad explicados en [`docs/validacion_ubicaciones.md`](../../docs/validacion_ubicaciones.md). Esto no certifica mediciones locales ni la equivalencia de un lugar con Marte. Este archivo aún no se declara asset empaquetado para Flutter: la decisión de empaquetado y el contrato compartido siguen sujetos al estado de `docs/arquitectura.md` y `docs/contratos_datos.md`.

