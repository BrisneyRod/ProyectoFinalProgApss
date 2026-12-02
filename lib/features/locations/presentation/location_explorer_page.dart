import 'package:flutter/material.dart';

import '../domain/location_repository.dart';
import '../domain/models.dart';
import 'location_detail_page.dart';

class LocationExplorerPage extends StatefulWidget {
  const LocationExplorerPage({required this.repository, super.key});

  final LocationRepository repository;

  @override
  State<LocationExplorerPage> createState() => _LocationExplorerPageState();
}

class _LocationExplorerPageState extends State<LocationExplorerPage> {
  late Future<List<LocationSummary>> _locations;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() => _locations = widget.repository.listLocations();

  Future<void> _refresh() async {
    setState(_load);
    await _locations;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('MarsMatch')),
      body: FutureBuilder<List<LocationSummary>>(
        future: _locations,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return _LoadMessage(
              message: 'No se pudo cargar el catálogo de ubicaciones.',
              onRetry: _refresh,
            );
          }
          final locations = snapshot.data ?? const <LocationSummary>[];
          if (locations.isEmpty) {
            return const Center(child: Text('No hay ubicaciones disponibles.'));
          }
          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  'Explora ubicaciones',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Selecciona un lugar para consultar sus datos ambientales.',
                ),
                const SizedBox(height: 16),
                for (final location in locations)
                  Card(
                    child: ListTile(
                      title: Text(location.name),
                      subtitle: Text(
                        [
                          location.regionLabel,
                          if (location.shortDescription?.isNotEmpty == true)
                            location.shortDescription!,
                        ].join('\n'),
                      ),
                      isThreeLine:
                          location.shortDescription?.isNotEmpty == true,
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => LocationDetailPage(
                            repository: widget.repository,
                            locationId: location.id,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _LoadMessage extends StatelessWidget {
  const _LoadMessage({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }
}
