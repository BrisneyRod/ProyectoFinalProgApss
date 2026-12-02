import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:mars_match/features/locations/data/local/seed_database.dart';
import 'package:mars_match/features/locations/data/local/sqlite_location_repository.dart';
import 'package:mars_match/features/locations/domain/location_repository.dart';
import 'package:mars_match/features/locations/domain/models.dart';

void main() {
  late Database database;
  late SqliteLocationRepository repository;

  setUpAll(sqfliteFfiInit);

  setUp(() async {
    database = await databaseFactoryFfi.openDatabase(inMemoryDatabasePath);
    await _createFixture(database);
    repository = SqliteLocationRepository(_TestSeedDatabase(database));
  });

  tearDown(() => database.close());

  test('lists the six agreed locations in name order', () async {
    final locations = await repository.listLocations();

    expect(locations, hasLength(6));
    expect(locations.map((location) => location.id), [
      'chimborazo_arenal',
      'atacama',
      'haughton_crater',
      'galapagos_sierra_negra',
      'death_valley',
      'mcmurdo_dry_valleys',
    ]);
    expect(locations[1].name, 'Atacama');
    expect(locations[1].shortDescription, contains('Nota de prueba'));
  });

  test(
    'maps only validated observations and preserves missing values',
    () async {
      final detail = await repository.getLocationDetail('atacama');

      expect(detail, isNotNull);
      expect(detail!.coordinates.latitude, -24.5);
      expect(detail.coordinates.longitude, -69.25);
      expect(detail.variables, hasLength(1));
      final variable = detail.variables.single;
      expect(variable.code, 'T2M');
      expect(variable.displayName, 'Temperatura media');
      expect(variable.unit, '°C');
      expect(variable.aggregation, 'Media mensual');
      expect(variable.sourceId, 'power_validated');
      expect(variable.observations, hasLength(2));
      expect(variable.observations.first.periodStart, DateTime(2024, 1, 1));
      expect(variable.observations.first.periodEnd, DateTime(2024, 1, 31));
      expect(variable.observations.first.value, 18.5);
      expect(variable.observations.last.periodStart, DateTime(2024, 2, 1));
      expect(variable.observations.last.value, isNull);
      expect(detail.sources, hasLength(1));
      expect(detail.sources.single.id, 'power_validated');
      expect(
        detail.sources.single.validationStatus,
        DataValidationStatus.validated,
      );
      expect(detail.coverage?.start, DateTime(2024, 1, 1));
      expect(detail.coverage?.end, DateTime(2024, 2, 29));
      expect(detail.limitations.first, contains('Nota de prueba'));
      expect(
        detail.limitations,
        contains(
          'NASA POWER es un producto de grilla/modelo, no una estación local.',
        ),
      );
    },
  );

  test('returns null for a location id that is not in the catalogue', () async {
    expect(await repository.getLocationDetail('not_a_location'), isNull);
  });

  test('wraps database errors in a user-safe repository exception', () async {
    await database.execute('DROP TABLE locations');

    await expectLater(
      repository.listLocations(),
      throwsA(isA<LocationRepositoryException>()),
    );
  });
}

class _TestSeedDatabase extends SeedDatabase {
  _TestSeedDatabase(this._database);

  final Database _database;

  @override
  Future<Database> get database async => _database;
}

Future<void> _createFixture(Database database) async {
  await database.execute('''
    CREATE TABLE locations (
      id TEXT PRIMARY KEY,
      name TEXT NOT NULL,
      region_label TEXT NOT NULL,
      latitude REAL NOT NULL,
      longitude REAL NOT NULL,
      location_note TEXT NOT NULL
    )
  ''');
  await database.execute('''
    CREATE TABLE variables (
      code TEXT PRIMARY KEY,
      source_description TEXT NOT NULL,
      unit TEXT NOT NULL,
      temporal_note TEXT NOT NULL
    )
  ''');
  await database.execute('''
    CREATE TABLE data_sources (
      id TEXT PRIMARY KEY,
      provider TEXT NOT NULL,
      title TEXT NOT NULL,
      url TEXT NOT NULL,
      retrieved_at TEXT NOT NULL,
      coverage_start TEXT NOT NULL,
      coverage_end TEXT NOT NULL,
      original_filename TEXT NOT NULL,
      sha256 TEXT NOT NULL,
      validation_status TEXT NOT NULL,
      notes TEXT NOT NULL
    )
  ''');
  await database.execute('''
    CREATE TABLE observations (
      location_id TEXT NOT NULL,
      variable_code TEXT NOT NULL,
      source_id TEXT NOT NULL,
      period_start TEXT NOT NULL,
      period_end TEXT NOT NULL,
      value REAL,
      PRIMARY KEY (location_id, variable_code, period_start)
    )
  ''');

  const locations = [
    ('chimborazo_arenal', 'Arenal del Chimborazo'),
    ('galapagos_sierra_negra', 'Sierra Negra, Galápagos'),
    ('atacama', 'Atacama'),
    ('death_valley', 'Valle de la Muerte'),
    ('haughton_crater', 'Cráter Haughton'),
    ('mcmurdo_dry_valleys', 'Valles Secos de McMurdo'),
  ];
  for (final (id, name) in locations) {
    await database.insert('locations', {
      'id': id,
      'name': name,
      'region_label': 'Región de prueba',
      'latitude': id == 'atacama' ? -24.5 : 0,
      'longitude': id == 'atacama' ? -69.25 : 0,
      'location_note': id == 'atacama' ? 'Nota de prueba' : 'Fixture de prueba',
    });
  }
  await database.insert('variables', {
    'code': 'T2M',
    'source_description': 'Temperatura media',
    'unit': '°C',
    'temporal_note': 'Media mensual',
  });
  await database.insert('data_sources', {
    'id': 'power_validated',
    'provider': 'NASA POWER (fixture)',
    'title': 'Fuente de prueba',
    'url': 'https://example.test/power',
    'retrieved_at': '2026-01-01T00:00:00Z',
    'coverage_start': '2024-01-01',
    'coverage_end': '2024-02-29',
    'original_filename': 'fixture.csv',
    'sha256': 'fixture',
    'validation_status': 'validated',
    'notes': 'Registro sintético usado solo en pruebas.',
  });
  await database.insert('data_sources', {
    'id': 'power_rejected',
    'provider': 'NASA POWER (fixture)',
    'title': 'Fuente rechazada de prueba',
    'url': 'https://example.test/rejected',
    'retrieved_at': '2026-01-01T00:00:00Z',
    'coverage_start': '2024-01-01',
    'coverage_end': '2024-02-29',
    'original_filename': 'rejected_fixture.csv',
    'sha256': 'fixture',
    'validation_status': 'rejected',
    'notes': 'Registro sintético rechazado usado solo en pruebas.',
  });
  await database.insert('observations', {
    'location_id': 'atacama',
    'variable_code': 'T2M',
    'source_id': 'power_validated',
    'period_start': '2024-01-01',
    'period_end': '2024-01-31',
    'value': 18.5,
  });
  await database.insert('observations', {
    'location_id': 'atacama',
    'variable_code': 'T2M',
    'source_id': 'power_validated',
    'period_start': '2024-02-01',
    'period_end': '2024-02-29',
    'value': null,
  });
  await database.insert('observations', {
    'location_id': 'atacama',
    'variable_code': 'T2M',
    'source_id': 'power_rejected',
    'period_start': '2024-03-01',
    'period_end': '2024-03-31',
    'value': 99.0,
  });
}
