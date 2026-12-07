import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../domain/location_repository.dart';
import '../domain/models.dart';

class LocationDetailPage extends StatefulWidget {
  const LocationDetailPage({
    required this.repository,
    required this.locationId,
    super.key,
  });

  final LocationRepository repository;
  final String locationId;

  @override
  State<LocationDetailPage> createState() => _LocationDetailPageState();
}

class _LocationDetailPageState extends State<LocationDetailPage> {
  late Future<LocationDetail?> _detail;
  String? _selectedPeriod;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() =>
      _detail = widget.repository.getLocationDetail(widget.locationId);

  Future<void> _refresh() async {
    setState(_load);
    await _detail;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detalle ambiental')),
      body: FutureBuilder<LocationDetail?>(
        future: _detail,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return _DetailMessage(
              message: 'No se pudieron cargar los datos de esta ubicación.',
              onRetry: _refresh,
            );
          }
          final detail = snapshot.data;
          if (detail == null) {
            return const Center(
              child: Text('La ubicación ya no está disponible.'),
            );
          }
          return _buildDetail(context, detail);
        },
      ),
    );
  }

  Widget _buildDetail(BuildContext context, LocationDetail detail) {
    final periods =
        detail.variables
            .expand((variable) => variable.observations)
            .map((observation) => _periodKey(observation.periodStart))
            .toSet()
            .toList()
          ..sort((a, b) => b.compareTo(a));
    final selected = periods.contains(_selectedPeriod)
        ? _selectedPeriod!
        : (periods.isEmpty ? null : periods.first);

    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            detail.location.name,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 4),
          Text(detail.location.regionLabel),
          const SizedBox(height: 16),
          _SectionTitle('Datos ambientales'),
          if (periods.isNotEmpty)
            DropdownButtonFormField<String>(
              initialValue: selected,
              decoration: const InputDecoration(
                labelText: 'Periodo consultado',
              ),
              items: [
                for (final period in periods)
                  DropdownMenuItem(
                    value: period,
                    child: Text(_periodLabel(period)),
                  ),
              ],
              onChanged: (value) => setState(() => _selectedPeriod = value),
            )
          else
            const Text('No hay periodos disponibles para esta ubicación.'),
          const SizedBox(height: 12),
          for (final variable in detail.variables)
            _VariableCard(variable: variable, selectedPeriod: selected),
          const SizedBox(height: 20),
          _SectionTitle('Ubicación consultada'),
          Text(
            'Punto consultado en NASA POWER; no representa un sitio geológico exacto.',
          ),
          const SizedBox(height: 6),
          Text('Latitud: ${detail.coordinates.latitude.toStringAsFixed(4)}°'),
          Text('Longitud: ${detail.coordinates.longitude.toStringAsFixed(4)}°'),
          if (detail.coverage != null) ...[
            const SizedBox(height: 6),
            Text(
              'Cobertura: ${_dateLabel(detail.coverage!.start)} – ${_dateLabel(detail.coverage!.end)}',
            ),
          ],
          const SizedBox(height: 20),
          _SectionTitle('Fuentes y referencias'),
          if (detail.sources.isEmpty)
            const Text('No hay referencias de fuente disponibles.')
          else
            for (final source in detail.sources)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        source.title,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(source.provider),
                      if (source.retrievedAt != null)
                        Text('Consultado: ${_dateLabel(source.retrievedAt!)}'),
                      if (source.validationStatus ==
                          DataValidationStatus.validated)
                        const Text('Estado del registro: validado'),
                      for (final note in source.notes)
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(note),
                        ),
                      if (source.url != null) ...[
                        const SizedBox(height: 8),
                        TextButton.icon(
                          onPressed: () => _openSource(source.url!),
                          icon: const Icon(Icons.open_in_new),
                          label: const Text('Abrir fuente'),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
          const SizedBox(height: 20),
          _SectionTitle('Límites de los datos'),
          if (detail.limitations.isEmpty)
            const Text('No se registraron límites adicionales.')
          else
            for (final limitation in detail.limitations)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text('• $limitation'),
              ),
        ],
      ),
    );
  }

  Future<void> _openSource(Uri uri) async {
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se pudo abrir el enlace de la fuente.'),
        ),
      );
    }
  }
}

class _VariableCard extends StatelessWidget {
  const _VariableCard({required this.variable, required this.selectedPeriod});

  final VariableSeries variable;
  final String? selectedPeriod;

  @override
  Widget build(BuildContext context) {
    Observation? observation;
    for (final item in variable.observations) {
      if (_periodKey(item.periodStart) == selectedPeriod) {
        observation = item;
        break;
      }
    }
    final value = observation?.value;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              variable.displayName,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Text(variable.code),
            const SizedBox(height: 8),
            Text(
              value == null
                  ? 'No disponible'
                  : '${value.toStringAsFixed(2)} ${variable.unit}',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            Text('Agregación: ${variable.aggregation}'),
            if (observation != null)
              Text(
                'Periodo: ${_dateLabel(observation.periodStart)} – ${_dateLabel(observation.periodEnd)}',
              ),
          ],
        ),
      ),
    );
  }
}

class _DetailMessage extends StatelessWidget {
  const _DetailMessage({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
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

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.label);
  final String label;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Text(label, style: Theme.of(context).textTheme.titleLarge),
  );
}

String _periodKey(DateTime date) =>
    '${date.year}-${date.month.toString().padLeft(2, '0')}';

String _periodLabel(String key) {
  final parts = key.split('-');
  const months = [
    'enero',
    'febrero',
    'marzo',
    'abril',
    'mayo',
    'junio',
    'julio',
    'agosto',
    'septiembre',
    'octubre',
    'noviembre',
    'diciembre',
  ];
  final month = int.parse(parts[1]);
  return '${months[month - 1]} ${parts[0]}';
}

String _dateLabel(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
