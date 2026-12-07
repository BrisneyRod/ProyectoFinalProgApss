# NASA POWER — archivos fuente sin transformar

Los seis CSV de esta carpeta se descargaron el **2026-12-01** desde el endpoint mensual/punto de [NASA POWER](https://power.larc.nasa.gov/docs/services/api/temporal/monthly/), siguiendo las coordenadas y variables del documento Space Apps 2026 del curso (págs. 20–21).

## Solicitud usada

- `parameters=T2M,T2M_MAX,T2M_MIN,PRECTOTCORR,RH2M,ALLSKY_SFC_SW_DWN,ALLSKY_SFC_UV_INDEX,WS2M,PS`
- `community=RE`
- `start=2001`, `end=2024`, `format=CSV`
- `longitude` y `latitude` son las coordenadas documentadas para cada archivo; cada CSV incluye las coordenadas reportadas por el servicio en su encabezado.

## Archivos

| Archivo | Latitud | Longitud |
|---|---:|---:|
| `Atacama_Chile_mensual_2001-2024.csv` | -24.5 | -69.25 |
| `Galapagos_Sierra_Negra_lava_mensual_2001-2024.csv` | -0.83 | -91.17 |
| `Chimborazo_arenal_Ecuador_mensual_2001-2024.csv` | -1.47 | -78.82 |
| `Valle_de_la_Muerte_EEUU_mensual_2001-2024.csv` | 36.46 | -116.87 |
| `Crater_Haughton_Canada_mensual_2001-2024.csv` | 75.38 | -89.68 |
| `Valles_Secos_McMurdo_Antartida_mensual_2001-2024.csv` | -77.5 | 162.0 |

Los archivos se conservan tal como los devolvió NASA POWER, incluido su encabezado y la fila `ANN`; no se han normalizado, convertido ni importado a SQLite. El análisis de unidades, ubicación, agregación y límites está en [`docs/validacion_ubicaciones.md`](../../../docs/validacion_ubicaciones.md).

