import 'package:flutter/material.dart';

import 'app/app_dependencies.dart';
import 'features/locations/presentation/location_explorer_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(MarsMatchApp(dependencies: AppDependencies.create()));
}

class MarsMatchApp extends StatelessWidget {
  const MarsMatchApp({required this.dependencies, super.key});

  final AppDependencies dependencies;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MarsMatch',
      home: LocationExplorerPage(repository: dependencies.locationRepository),
    );
  }
}
