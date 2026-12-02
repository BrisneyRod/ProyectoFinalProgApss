enum DataValidationStatus { pending, validated, rejected }

DataValidationStatus dataValidationStatusFromString(String value) {
  return DataValidationStatus.values.firstWhere(
    (status) => status.name == value,
    orElse: () => DataValidationStatus.pending,
  );
}

class Coordinates {
  const Coordinates({required this.latitude, required this.longitude});

  final double latitude;
  final double longitude;
}

class DateRange {
  const DateRange({required this.start, required this.end});

  final DateTime start;
  final DateTime end;
}

class LocationSummary {
  const LocationSummary({
    required this.id,
    required this.name,
    required this.regionLabel,
    this.shortDescription,
  });

  final String id;
  final String name;
  final String regionLabel;
  final String? shortDescription;
}

class Observation {
  const Observation({
    required this.periodStart,
    required this.periodEnd,
    required this.value,
  });

  final DateTime periodStart;
  final DateTime periodEnd;
  final double? value;
}

class VariableSeries {
  const VariableSeries({
    required this.code,
    required this.displayName,
    required this.unit,
    required this.aggregation,
    required this.observations,
    required this.sourceId,
  });

  final String code;
  final String displayName;
  final String unit;
  final String aggregation;
  final List<Observation> observations;
  final String sourceId;
}

class DataSourceInfo {
  const DataSourceInfo({
    required this.id,
    required this.provider,
    required this.title,
    required this.url,
    required this.retrievedAt,
    required this.coverage,
    required this.notes,
    required this.validationStatus,
  });

  final String id;
  final String provider;
  final String title;
  final Uri? url;
  final DateTime? retrievedAt;
  final DateRange? coverage;
  final List<String> notes;
  final DataValidationStatus validationStatus;
}

class LocationDetail {
  const LocationDetail({
    required this.location,
    required this.coordinates,
    required this.variables,
    required this.sources,
    required this.coverage,
    required this.limitations,
  });

  final LocationSummary location;
  final Coordinates coordinates;
  final List<VariableSeries> variables;
  final List<DataSourceInfo> sources;
  final DateRange? coverage;
  final List<String> limitations;
}
