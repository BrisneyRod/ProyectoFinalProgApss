# MarsMatch

Aplicación educativa Flutter para Android que explora datos ambientales NASA POWER de seis lugares terrestres propuestos como análogos. El MVP entrega un APK y conserva los datos consultables sin conexión.

[![Flutter CI](https://github.com/BrisneyRod/ProyectoFinalProgApss/actions/workflows/flutter-ci.yml/badge.svg?branch=main)](https://github.com/BrisneyRod/ProyectoFinalProgApss/actions/workflows/flutter-ci.yml)

## Equipo

- **Integrante 1 — @BrisneyRod:** datos y validación, SQLite, fichas, MCP y pruebas de datos.
- **Integrante 2 — @dgakj:** experiencia visual, flujo Flutter, pruebas de UI, CI/CD y Agent Skill.

## Capturas

Capturas reales del APK release instalado en el emulador Android:

- [Inicio de la Release v1.0, sin conexión](evidencias/marsmatch-v1.0-home-offline.png)
- [Catálogo de seis lugares de la Release v1.0](evidencias/marsmatch-v1.0-catalogo-offline.png)
- [Ficha ambiental de Arenal de la Release v1.0, sin conexión](evidencias/marsmatch-v1.0-detalle-offline.png)

La prueba se hizo en Android 14/API 34 con Wi-Fi y datos móviles desactivados. El procedimiento, el checksum y sus límites están en [`docs/evidencia_integracion.md`](docs/evidencia_integracion.md). La [Release v1.0](https://github.com/BrisneyRod/ProyectoFinalProgApss/releases/tag/v1.0) incluye la APK y `SHA256SUMS.txt`.

## Ejecutar

Se requiere Flutter con Dart 3.13 o posterior.

```powershell
flutter pub get
flutter run
```

Para generar el APK de entrega:

```powershell
flutter build apk --release
```

## CI, cobertura y APK

El workflow [`Flutter CI`](.github/workflows/flutter-ci.yml) ejecuta `flutter analyze`, `flutter test --coverage`, las siete pruebas Python con reporte de cobertura y `flutter build apk --release` para cada pull request y push a `main`. Los reportes de cobertura (`lcov.info` y `python.xml`) y el APK con SHA-256 quedan como artefactos de Actions por 30 días.

Al publicar un tag `v*` sobre un commit que ya pertenezca a `main`, el workflow crea un GitHub Release con el APK y `SHA256SUMS.txt`. La publicación requiere permiso `contents: write` limitado al job de release.

El workflow [`Dependency vulnerability scan`](.github/workflows/osv-scan.yml) revisa `pubspec.lock` y `mcp_server/uv.lock` en PRs, pushes a `main` y semanalmente. La protección de `main` se configura en GitHub Settings y no se activa desde YAML.

## Agent Skill

El Skill de Codex vive en [`.agents/skills/marsmatch-delivery-review/SKILL.md`](.agents/skills/marsmatch-delivery-review/SKILL.md). Revisa cambios y preparación de entrega contra los requisitos del proyecto, separando evidencia confirmada, reportada y pendiente. La evaluación y los casos de activación están en [`docs/evaluacion_skill.md`](docs/evaluacion_skill.md).

## Capa de datos implementada

- Los CSV originales están en `data/raw/nasa_power/`.
- `python tools/build_climate_db.py` genera la base fuente `data/processed/marsmatch.sqlite`.
- `assets/data/marsmatch.sqlite` es la copia empaquetada como asset de Flutter. `SeedDatabase` la copia una vez al directorio privado de bases de datos de Android y la abre en modo de solo lectura.
- Los modelos de dominio y `LocationRepository` están en `lib/features/locations/`. `SqliteLocationRepository` ofrece catálogo y detalle con observaciones, unidades, cobertura, procedencia y limitaciones. `AppDependencies.create()` en `lib/app/app_dependencies.dart` compone el repositorio para las pantallas.
- La base conserva doce observaciones mensuales por año; la columna anual `ANN` del CSV no se importa. Los faltantes son `null`, nunca cero.

Las limitaciones científicas, el alcance de la validación de las seis fuentes y el significado temporal de cada variable están documentados en `docs/validacion_ubicaciones.md`. La validación registrada no declara equivalencia con Marte ni convierte NASA POWER en mediciones de estaciones locales.

## Estado

La interfaz integrada incluye Inicio, catálogo SQLite de seis lugares, fichas ambientales con selector de mes, valores/unidades, cobertura, fuentes y límites, Match y Favoritos. Match permite seleccionar dos lugares y ver sus nombres; no compara variables ambientales ni calcula similitud o ranking. Los Favoritos se conservan durante la sesión, no después de cerrar la app.

El PR #3 integró interfaz, SQLite, MCP y CI; los PR #4 y #5 completaron automatización de entrega, documentación y licencia MIT. La Release `v1.0` está publicada. El flujo de catálogo y ficha de esa APK se verificó sin Internet; la evidencia y sus limitaciones están en [`docs/evidencia_integracion.md`](docs/evidencia_integracion.md).

La regla de protección de `main` está activa: exige pull request, una aprobación del último cambio y aplica también a administradores. GitHub no mostró los checks de CI para agregarlos como requisitos; el checklist documenta ese pendiente. La retrospectiva integra los aportes de ambos y fue revisada por los dos. La presentación final y su guion están en [`presfin/`](presfin/); queda exponerla y hacer el demo en vivo. El checklist de entrega distingue los requisitos cumplidos y pendientes en [`docs/checklist_rubrica.md`](docs/checklist_rubrica.md).

## Documentación

- [Especificación](spec/spec.md) y [escenarios BDD](spec/escenarios_bdd.md)
- [Arquitectura](docs/arquitectura.md), [contratos de datos](docs/contratos_datos.md) y [validación de ubicaciones](docs/validacion_ubicaciones.md)
- [Seguridad](docs/seguridad.md), [MCP](docs/mcp.md) y [Agent Skill](.agents/skills/marsmatch-delivery-review/SKILL.md)
- [Bitácora de IA](docs/bitacora_ia.md), [retrospectiva](docs/retrospectiva.md), [evidencia de integración](docs/evidencia_integracion.md) y [checklist de rúbrica](docs/checklist_rubrica.md)
- [Presentación PowerPoint](presfin/MarsMatch_presentacion_final.pptx), [PDF](presfin/MarsMatch_presentacion_final.pdf) y [guion del demo](presfin/Guion_presentacion_y_demo.md)

## Créditos y licencia

Las fuentes de datos y componentes de terceros identificados están descritos en [CREDITS.md](CREDITS.md). El código del proyecto se distribuye bajo la licencia [MIT](LICENSE).
