import '../features/locations/data/local/seed_database.dart';
import '../features/locations/data/local/sqlite_location_repository.dart';
import '../features/locations/domain/location_repository.dart';

class AppDependencies {
  AppDependencies._({required this.locationRepository});

  factory AppDependencies.create() {
    final seedDatabase = SeedDatabase();
    return AppDependencies._(
      locationRepository: SqliteLocationRepository(seedDatabase),
    );
  }

  final LocationRepository locationRepository;
}
