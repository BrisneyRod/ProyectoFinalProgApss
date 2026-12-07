# MarsMatch

Aplicación educativa Flutter para Android que explora datos ambientales NASA POWER de seis lugares terrestres propuestos como análogos. El MVP entrega un APK y conserva los datos consultables sin conexión.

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

## Capa de datos implementada

- Los CSV originales están en `data/raw/nasa_power/`.
- `python tools/build_climate_db.py` genera la base fuente `data/processed/marsmatch.sqlite`.
- `assets/data/marsmatch.sqlite` es la copia empaquetada como asset de Flutter. `SeedDatabase` la copia una vez al directorio privado de bases de datos de Android y la abre en modo de solo lectura.
- Los modelos de dominio y `LocationRepository` están en `lib/features/locations/`. `SqliteLocationRepository` ofrece catálogo y detalle con observaciones, unidades, cobertura, procedencia y limitaciones. `AppDependencies.create()` en `lib/app/app_dependencies.dart` compone el repositorio para las pantallas.
- La base conserva doce observaciones mensuales por año; la columna anual `ANN` del CSV no se importa. Los faltantes son `null`, nunca cero.

Las limitaciones científicas, el alcance de la validación de las seis fuentes y el significado temporal de cada variable están documentados en `docs/validacion_ubicaciones.md`. La validación registrada no declara equivalencia con Marte ni convierte NASA POWER en mediciones de estaciones locales.

## Estado

El flujo funcional inicial incluye un catálogo de ubicaciones y fichas ambientales con selector de mes, valores/unidades, cobertura, referencias y límites. La interfaz usa componentes Material estándar para facilitar la integración posterior con el diseño visual del equipo. No incluye comparación ni puntuación de similitud.
