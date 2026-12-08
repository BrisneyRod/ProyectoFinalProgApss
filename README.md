# MarsMatch

Aplicación educativa Flutter para Android que explora datos ambientales NASA POWER de seis lugares terrestres propuestos como análogos. El MVP entrega un APK y conserva los datos consultables sin conexión.

[![Flutter CI](https://github.com/BrisneyRod/ProyectoFinalProgApss/actions/workflows/flutter-ci.yml/badge.svg?branch=main)](https://github.com/BrisneyRod/ProyectoFinalProgApss/actions/workflows/flutter-ci.yml)

## Equipo

- **Integrante 1 — @BrisneyRod:** datos y validación, SQLite, fichas, MCP y pruebas de datos.
- **Integrante 2 — @dgakj:** experiencia visual, flujo Flutter, pruebas de UI, CI/CD y Agent Skill.

## Capturas

Capturas reales del APK release instalado en el emulador Android:

- [Inicio](evidencias/marsmatch-inicio.png)
- [Catálogo de seis lugares](evidencias/marsmatch-catalogo.png)
- [Ficha ambiental de Arenal, abierta sin conexión](evidencias/marsmatch-offline-detalle.png)

La configuración del emulador, el resultado y el alcance de la prueba sin Internet están en [`docs/evidencia_integracion.md`](docs/evidencia_integracion.md).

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

El PR #3 integró la interfaz, SQLite, MCP y CI en `main`. El workflow analiza Flutter, ejecuta pruebas Flutter y Python y compila el APK en cada pull request a `main`. El flujo de catálogo y ficha también se verificó manualmente sin Internet; el registro y las limitaciones de la evidencia están en [`docs/evidencia_integracion.md`](docs/evidencia_integracion.md).

El estado contra los criterios del curso y las tareas de cierre está en [`docs/checklist_rubrica.md`](docs/checklist_rubrica.md).

## Documentación

- [Especificación](spec/spec.md) y [escenarios BDD](spec/escenarios_bdd.md)
- [Arquitectura](docs/arquitectura.md), [contratos de datos](docs/contratos_datos.md) y [validación de ubicaciones](docs/validacion_ubicaciones.md)
- [Seguridad](docs/seguridad.md), [MCP](docs/mcp.md) y [Agent Skill](.agents/skills/marsmatch-delivery-review/SKILL.md)
- [Bitácora de IA](docs/bitacora_ia.md), [evidencia de integración](docs/evidencia_integracion.md) y [checklist de rúbrica](docs/checklist_rubrica.md)

## Créditos y licencia

Las fuentes de datos y componentes de terceros identificados están descritos en [CREDITS.md](CREDITS.md). El proyecto aún requiere que sus autores elijan una licencia de distribución.
