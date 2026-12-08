# Validación inicial de ubicaciones y NASA POWER — MarsMatch

**Estado:** verificación estructural y controles iniciales de plausibilidad completados para las seis series. La representatividad geográfica de cada punto sigue limitada a la definición del material del curso; no hay validación contra estaciones locales para estos puntos.
**Responsable:** Integrante 1 (datos y análisis científico)
**Datos consultados:** 2026-12-01
**Material del curso:** `SpaceApps2026_Datos_y_Enlaces_de_Descarga.pdf`, páginas 20–21.

## 1. Qué representan los puntos

Se conservan las seis coordenadas indicadas por el material del curso. Cambiarlas por una coordenada que el equipo elija para un rasgo geológico más pequeño cambiaría el dataset de referencia y no debe hacerse silenciosamente.

| Lugar del proyecto | Coordenada (latitud, longitud) | Resultado de la revisión |
|---|---:|---|
| Atacama, Chile | `-24.5, -69.25` | Punto indicado por el material del curso. “Atacama” es una región extensa; no se afirma que sea Yungay ni otro sitio de muestreo concreto. |
| Flujos de lava de Sierra Negra, Galápagos | `-0.83, -91.17` | Punto indicado por el curso. La EPN usa las mismas coordenadas para localizar el flanco norte de Sierra Negra y cartografió allí campos de lava de 2018, incluyendo la fisura 3. Se tratará como punto de grilla para la zona de Sierra Negra; no como estación sobre una colada específica. |
| Arenal del Chimborazo, Ecuador | `-1.47, -78.82` | Punto indicado por el curso. La evidencia revisada no lo asocia inequívocamente al “Gran Arenal” ni a un punto de muestreo particular. Se conserva como **sector/punto representativo definido por el dataset del curso**, sin adjudicarle mayor precisión geológica. |
| Valle de la Muerte, EE. UU. | `36.46, -116.87` | Punto indicado por el curso. No se afirma que corresponda a Badwater Basin ni a otra estación específica. |
| Cráter Haughton, Canadá | `75.38, -89.68` | Punto indicado por el curso; representa el entorno del cráter a la escala de NASA POWER. |
| Valles Secos de McMurdo, Antártida | `-77.5, 162.0` | Punto indicado por el curso. Los Valles Secos abarcan una región; el punto no debe interpretarse como representativo de todos sus valles. |

### Decisión sobre Arenal y Sierra Negra

Los dos puntos de atención se resuelven para el alcance de esta carga inicial así: **usar los valores originales del curso y exponer claramente su precisión y límites**. No mover Arenal a un “Gran Arenal” no confirmado ni Sierra Negra a un punto de fisura elegido de un mapa. Si el equipo decide estudiar un rasgo más específico, eso requerirá una decisión de alcance, nueva fuente espacial, coordenada documentada y una nueva consulta de NASA POWER.

Esta decisión permite usar reproduciblemente el dataset asignado y evita afirmar una identificación geológica que las fuentes disponibles no demuestran. La coordenada de consulta no equivale a observación local: POWER reporta un producto de grilla/modelo para la ubicación solicitada. El encabezado de cada CSV indica una región nativa de `0.5 × 0.625°` para la elevación MERRA-2, lo que refuerza que no es una estación puntual.

## 2. Descarga y comprobaciones efectuadas

Se consultó el endpoint mensual oficial de [NASA POWER](https://power.larc.nasa.gov/docs/services/api/temporal/monthly/) para cada coordenada, con `community=RE`, las nueve variables solicitadas, años 2001–2024 y `format=CSV`. Se guardaron las respuestas originales en [`data/raw/nasa_power/`](../data/raw/nasa_power/).

Comprobaciones automatizadas de estructura/contenido ejecutadas sobre cada respuesta:

- La respuesta comienza con el encabezado nativo de NASA POWER y termina esa sección con `-END HEADER-`.
- El encabezado reporta las coordenadas solicitadas y el intervalo `01/01/2001` a `12/31/2024` en LST.
- Hay 216 filas por archivo: 9 parámetros × 24 años, con 24 registros para cada parámetro y sin pares repetidos `parámetro-año`.
- Cada fila contiene enero–diciembre y `ANN`; todos los campos son numéricos finitos y no se encontró el sentinel `-999` en meses ni anuales.
- Las nueve variables presentes son `T2M`, `T2M_MAX`, `T2M_MIN`, `PRECTOTCORR`, `RH2M`, `ALLSKY_SFC_SW_DWN`, `ALLSKY_SFC_UV_INDEX`, `WS2M` y `PS`.
- Se aplicaron límites amplios de detección de errores (temperatura `-100..70 °C`, precipitación `0..1500 mm/día`, humedad `0..100 %`, irradiancia `0..40 kWh/m²/día`, índice UV `0..30`, viento `0..100 m/s` y presión `0..120 kPa`): ningún valor quedó fuera.
- Para cada año, mes y campo anual se cumple `T2M_MIN ≤ T2M ≤ T2M_MAX` en los seis archivos.
- Rangos observados en los valores mensuales de los seis sitios: `T2M` -42.09 a 35.62 °C; `T2M_MAX` -30.59 a 47.38 °C; `T2M_MIN` -52.01 a 25.59 °C; `PRECTOTCORR` 0 a 10.17 mm/día; `RH2M` 10.77 a 100 %; `ALLSKY_SFC_SW_DWN` 0 a 9.8026 kWh/m²/día; `ALLSKY_SFC_UV_INDEX` 0 a 4.22; `WS2M` 1.11 a 9.95 m/s; `PS` 71.25 a 100.73 kPa.

Los límites son filtros amplios para detectar errores de parseo/unidades, no límites climáticos para aceptar o rechazar un análogo. Los rangos y el orden de temperaturas no prueban que los valores sean observaciones locales ni que el sitio sea un análogo científicamente válido. El estado `validated` en la base significa que pasó las comprobaciones de archivo, metadatos, cobertura, faltantes y plausibilidad descritas aquí; cada ficha debe conservar sus limitaciones geográficas y de producto.

Como paso de preparación, `tools/build_climate_db.py` transforma los doce campos mensuales de cada parámetro a fechas ISO con principio y fin de mes en [`data/processed/marsmatch.sqlite`](../data/processed/marsmatch.sqlite). La base contiene 6 ubicaciones, 9 variables, 6 fuentes y 15 552 observaciones mensuales; no incluye `ANN`. Las seis fuentes llevan `validation_status = validated` para las comprobaciones acotadas anteriores, no como certificación de observación en sitio, comparación con Marte ni aval de representatividad geológica. La receta y el esquema están descritos en [`data/processed/README.md`](../data/processed/README.md).

## 3. Unidades reportadas en los encabezados POWER

| Parámetro | Descripción y unidad del encabezado POWER |
|---|---|
| `T2M`, `T2M_MAX`, `T2M_MIN` | Temperatura a 2 m, °C (máxima/mínima donde aplica). |
| `PRECTOTCORR` | Precipitación corregida, mm/día. |
| `RH2M` | Humedad relativa a 2 m, %. |
| `ALLSKY_SFC_SW_DWN` | Irradiancia solar descendente de onda corta en superficie, kWh/m²/día. |
| `ALLSKY_SFC_UV_INDEX` | Índice UV de cielo completo según definición/unidad del encabezado POWER (`W m⁻² × 40`); conservar metadatos de POWER y no reinterpretarlo como una dosis acumulada sin revisar documentación. |
| `WS2M` | Velocidad del viento a 2 m, m/s. |
| `PS` | Presión superficial, kPa. |

Los datos fuente son estimaciones/modelos NASA POWER (MERRA-2 y CERES, según variable), no medidas directas de Marte ni estaciones instaladas en cada sitio. No se convertirán valores faltantes a cero; cuando aparezca el sentinel `-999` deberá mapearse a faltante explícito.

### Interpretación temporal

NASA POWER documenta que la API mensual devuelve valores por año y mes, y su procesamiento deriva valores mensuales de los diarios y anuales de los mensuales. No todas las variables significan “promedio mensual”: los valores extremos como `T2M_MAX` conservan el extremo horario, mientras que `T2M_MAX_AVG` sería una estadística distinta (promedio de extremos diarios). `PRECTOTCORR` se expresa en `mm/day`, por lo que el valor mensual no debe sumarse como si ya fuera un total mensual. `ANN` es el campo anual que devuelve el servicio; no se usará como sustituto de los doce valores mensuales. La transformación de cada parámetro a un resumen legible debe respetar su semántica de origen y quedar registrada antes de mostrarlo.

Referencias oficiales: [API mensual](https://power.larc.nasa.gov/docs/services/api/temporal/monthly/) y [metodología de procesamiento temporal](https://power.larc.nasa.gov/docs/methodology/data/processing/).

## 4. Fuentes de la identificación espacial

- El PDF de datos del curso (págs. 20–21) especifica las etiquetas de los seis sitios, coordenadas, periodo, parámetros y URLs de descarga NASA POWER.
- La [tesis de la Escuela Politécnica Nacional sobre Sierra Negra](https://bibdigital.epn.edu.ec/handle/15000/22832) identifica la zona de estudio en el flanco norte con `0.83°S, 91.17°W`, y mapea campos de lava de la erupción 2018, incluida la fisura 3. Esto respalda la asociación regional del punto del curso con Sierra Negra, pero no demuestra que el centro de la grilla represente una colada particular.
- Para Arenal, la evidencia usada aquí es el material de datos del curso. No se encontró en esta revisión una fuente independiente que precise el punto como “Gran Arenal”; por eso el nombre se mantiene como etiqueta del curso y no como ubicación de muestreo verificada.

## 5. Seguimiento y límites restantes

1. **Representatividad espacial:** la carga conserva las coordenadas del material del curso. Si el equipo quiere afirmar que un punto representa un rasgo geológico más específico, debe respaldarlo con una fuente espacial independiente y coordinar cualquier cambio de coordenadas y descarga.
2. **Revisión e integración del código:** los modelos, el repositorio SQLite, las fichas y la integración visual están fusionados en `main` mediante el PR #3. La revisión e integración del código ya se completaron; la validez geográfica sigue limitada por las salvedades descritas en este documento.
3. **Interpretación temporal:** la ficha muestra las observaciones mensuales de origen con un selector de período; no calcula promedios ni totales adicionales. Si se agregan resúmenes derivados, primero se debe definir y probar una regla por variable. En particular, `PRECTOTCORR` se expresa en `mm/day` y no debe sumarse como si fuera un total mensual.
4. **Contrato y alcance compartidos:** la interfaz ya consulta el repositorio local. Los borradores de contrato y especificación aún deben revisarse; cualquier cambio de semántica o inclusión de comparación/ranking requiere acuerdo y evidencia científica. La integración de los módulos no aprueba esas ampliaciones.
