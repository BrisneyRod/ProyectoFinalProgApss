import '../../domain/location_repository.dart';
import '../../domain/models.dart';
import 'seed_database.dart';

class SqliteLocationRepository implements LocationRepository {
  SqliteLocationRepository(this._seedDatabase);

  final SeedDatabase _seedDatabase;

  @override
  Future<List<LocationSummary>> listLocations() => _guard(_listLocations);

  Future<List<LocationSummary>> _listLocations() async {
    final database = await _seedDatabase.database;
    final rows = await database.query(
      'locations',
      columns: ['id', 'name', 'region_label', 'location_note'],
      orderBy: 'name COLLATE NOCASE',
    );

    return rows.map(_locationSummaryFromRow).toList(growable: false);
  }

  @override
  Future<LocationDetail?> getLocationDetail(String locationId) =>
      _guard(() => _getLocationDetail(locationId));

  Future<LocationDetail?> _getLocationDetail(String locationId) async {
    final database = await _seedDatabase.database;
    final locationRows = await database.query(
      'locations',
      columns: [
        'id',
        'name',
        'region_label',
        'latitude',
        'longitude',
        'location_note',
      ],
      where: 'id = ?',
      whereArgs: [locationId],
      limit: 1,
    );
    if (locationRows.isEmpty) return null;

    final row = locationRows.single;
    final location = _locationSummaryFromRow(row);
    final observationRows = await database.rawQuery(
      '''
      SELECT
        v.code AS variable_code,
        v.source_description,
        v.unit,
        v.temporal_note,
        o.source_id,
        o.period_start,
        o.period_end,
        o.value
      FROM observations o
      JOIN variables v ON v.code = o.variable_code
      JOIN data_sources s ON s.id = o.source_id
      WHERE o.location_id = ? AND s.validation_status = ?
      ORDER BY v.code, o.period_start
      ''',
      [locationId, DataValidationStatus.validated.name],
    );

    final sourceRows = await database.rawQuery(
      '''
      SELECT DISTINCT s.*
      FROM data_sources s
      JOIN observations o ON o.source_id = s.id
      WHERE o.location_id = ? AND s.validation_status = ?
      ORDER BY s.id
      ''',
      [locationId, DataValidationStatus.validated.name],
    );

    final groupedRows = <String, List<Map<String, Object?>>>{};
    for (final observation in observationRows) {
      final code = observation['variable_code']! as String;
      groupedRows.putIfAbsent(code, () => []).add(observation);
    }

    final variables = groupedRows.entries
        .map((entry) {
          final first = entry.value.first;
          return VariableSeries(
            code: entry.key,
            displayName: first['source_description']! as String,
            unit: first['unit']! as String,
            aggregation: first['temporal_note']! as String,
            sourceId: first['source_id']! as String,
            observations: entry.value
                .map(_observationFromRow)
                .toList(growable: false),
          );
        })
        .toList(growable: false);

    final sources = sourceRows.map(_sourceFromRow).toList(growable: false);
    final coverage = sources
        .map((source) => source.coverage)
        .whereType<DateRange>()
        .fold<DateRange?>(null, (current, next) {
          if (current == null) return next;
          return DateRange(
            start: current.start.isBefore(next.start)
                ? current.start
                : next.start,
            end: current.end.isAfter(next.end) ? current.end : next.end,
          );
        });

    return LocationDetail(
      location: location,
      coordinates: Coordinates(
        latitude: (row['latitude']! as num).toDouble(),
        longitude: (row['longitude']! as num).toDouble(),
      ),
      variables: variables,
      sources: sources,
      coverage: coverage,
      limitations: [
        row['location_note']! as String,
        'NASA POWER es un producto de grilla/modelo, no una estación local.',
      ],
    );
  }

  LocationSummary _locationSummaryFromRow(Map<String, Object?> row) {
    return LocationSummary(
      id: row['id']! as String,
      name: row['name']! as String,
      regionLabel: row['region_label']! as String,
      shortDescription: row['location_note'] as String?,
    );
  }

  Observation _observationFromRow(Map<String, Object?> row) {
    return Observation(
      periodStart: DateTime.parse(row['period_start']! as String),
      periodEnd: DateTime.parse(row['period_end']! as String),
      value: (row['value'] as num?)?.toDouble(),
    );
  }

  DataSourceInfo _sourceFromRow(Map<String, Object?> row) {
    final start = DateTime.tryParse(row['coverage_start']! as String);
    final end = DateTime.tryParse(row['coverage_end']! as String);
    final sourceCoverage = start != null && end != null
        ? DateRange(start: start, end: end)
        : null;
    final retrievedAt = DateTime.tryParse(row['retrieved_at']! as String);
    final urlString = row['url']! as String;

    return DataSourceInfo(
      id: row['id']! as String,
      provider: row['provider']! as String,
      title: row['title']! as String,
      url: Uri.tryParse(urlString),
      retrievedAt: retrievedAt,
      coverage: sourceCoverage,
      notes: [row['notes']! as String],
      validationStatus: dataValidationStatusFromString(
        row['validation_status']! as String,
      ),
    );
  }

  Future<T> _guard<T>(Future<T> Function() operation) async {
    try {
      return await operation();
    } on LocationRepositoryException {
      rethrow;
    } catch (_) {
      throw const LocationRepositoryException();
    }
  }
}
