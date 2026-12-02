import 'models.dart';

abstract interface class LocationRepository {
  Future<List<LocationSummary>> listLocations();

  /// Returns `null` when [locationId] is not in the local catalogue.
  Future<LocationDetail?> getLocationDetail(String locationId);
}

class LocationRepositoryException implements Exception {
  const LocationRepositoryException();

  @override
  String toString() =>
      'No fue posible consultar los datos ambientales locales.';
}
