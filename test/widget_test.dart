import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mars_match/features/locations/domain/location_repository.dart';
import 'package:mars_match/features/locations/domain/models.dart';
import 'package:mars_match/main.dart';

void main() {
  testWidgets('Inicio opens the SQLite catalog and a real-style detail', (
    tester,
  ) async {
    await tester.pumpWidget(
      MarsMatchApp(locationRepository: _FakeLocationRepository()),
    );

    expect(find.text('MarsMatch'), findsOneWidget);
    expect(find.text('Explorar los 6 lugares'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Lugares'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Arenal del Chimborazo'), findsOneWidget);
    expect(find.text('Desierto de Atacama'), findsOneWidget);

    await tester.tap(find.text('Arenal del Chimborazo'));
    await tester.pumpAndSettle();

    expect(find.text('Detalle ambiental'), findsOneWidget);
    expect(find.text('Temperatura de prueba'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Fuentes y referencias'),
      250,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Fuentes y referencias'), findsOneWidget);
  });

  testWidgets('Favorites can be added and removed during the session', (
    tester,
  ) async {
    await tester.pumpWidget(
      MarsMatchApp(locationRepository: _FakeLocationRepository()),
    );

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Lugares'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Añadir a favoritos').first);
    await tester.pumpAndSettle();

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Favoritos'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Arenal del Chimborazo'), findsOneWidget);

    await tester.tap(find.byTooltip('Quitar de favoritos').first);
    await tester.pumpAndSettle();
    expect(find.text('Aún no tienes favoritos'), findsOneWidget);
  });

  testWidgets('Match selectors update the two displayed place names', (
    tester,
  ) async {
    await tester.pumpWidget(
      MarsMatchApp(locationRepository: _FakeLocationRepository()),
    );

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Match'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Sin puntuación de similitud'), findsOneWidget);
    // Each selected name appears in both the dropdown and its summary card.
    expect(find.text('Arenal del Chimborazo'), findsNWidgets(2));
    expect(find.text('Desierto de Atacama'), findsNWidgets(2));

    await tester.tap(find.byType(DropdownButtonFormField<String>).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cráter Haughton').last);
    await tester.pumpAndSettle();

    // The selected name appears in both the dropdown and its summary card.
    expect(find.text('Cráter Haughton'), findsNWidgets(2));
  });
}

class _FakeLocationRepository implements LocationRepository {
  static const _locations = [
    LocationSummary(
      id: 'chimborazo_arenal',
      name: 'Arenal del Chimborazo',
      regionLabel: 'Ecuador',
    ),
    LocationSummary(
      id: 'atacama',
      name: 'Desierto de Atacama',
      regionLabel: 'Chile',
    ),
    LocationSummary(
      id: 'death_valley',
      name: 'Valle de la Muerte',
      regionLabel: 'Estados Unidos',
    ),
    LocationSummary(
      id: 'galapagos_sierra_negra',
      name: 'Sierra Negra',
      regionLabel: 'Galápagos, Ecuador',
    ),
    LocationSummary(
      id: 'haughton_crater',
      name: 'Cráter Haughton',
      regionLabel: 'Canadá',
    ),
    LocationSummary(
      id: 'mcmurdo_dry_valleys',
      name: 'Valles Secos de McMurdo',
      regionLabel: 'Antártida',
    ),
  ];

  @override
  Future<List<LocationSummary>> listLocations() async => _locations;

  @override
  Future<LocationDetail?> getLocationDetail(String locationId) async {
    final location = _locations.firstWhere((item) => item.id == locationId);
    return LocationDetail(
      location: location,
      coordinates: const Coordinates(latitude: -1.47, longitude: -78.82),
      variables: [
        VariableSeries(
          code: 'T2M',
          displayName: 'Temperatura de prueba',
          unit: '°C',
          aggregation: 'Valor mensual de prueba',
          sourceId: 'fixture_source',
          observations: [
            Observation(
              periodStart: DateTime(2024, 1, 1),
              periodEnd: DateTime(2024, 1, 31),
              value: 10,
            ),
          ],
        ),
      ],
      sources: const [
        DataSourceInfo(
          id: 'fixture_source',
          provider: 'Fuente de prueba',
          title: 'NASA POWER (fixture)',
          url: null,
          retrievedAt: null,
          coverage: null,
          notes: ['Fixture sintética usada solo por esta prueba.'],
          validationStatus: DataValidationStatus.validated,
        ),
      ],
      coverage: DateRange(
        start: DateTime(2024, 1, 1),
        end: DateTime(2024, 1, 31),
      ),
      limitations: const ['Fixture sintética de prueba.'],
    );
  }
}
