import 'package:flutter/material.dart';

import 'app/app_dependencies.dart';
import 'features/locations/domain/location_repository.dart';
import 'features/locations/domain/models.dart';
import 'features/locations/presentation/location_detail_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MarsMatchApp());
}

const Color _accent = Color(0xFF984D49);
const Color _accentSoft = Color(0xFFF3E9E7);
const Color _ink = Color(0xFF292524);
const Color _muted = Color(0xFF716967);
const Color _background = Color(0xFFF8F6F4);
const Color _surface = Color(0xFFFFFFFF);
const Color _border = Color(0xFFE8DFDC);

class MarsMatchApp extends StatelessWidget {
  const MarsMatchApp({this.locationRepository, super.key});

  /// Optional repository injection keeps the app screens easy to test.
  final LocationRepository? locationRepository;

  @override
  Widget build(BuildContext context) {
    final colorScheme =
        ColorScheme.fromSeed(
          seedColor: _accent,
          brightness: Brightness.light,
        ).copyWith(
          primary: _accent,
          onPrimary: Colors.white,
          surface: _surface,
          onSurface: _ink,
        );
    final repository =
        locationRepository ?? AppDependencies.create().locationRepository;

    return MaterialApp(
      title: 'MarsMatch',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: colorScheme,
        scaffoldBackgroundColor: _background,
        appBarTheme: const AppBarTheme(
          backgroundColor: _background,
          foregroundColor: _ink,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
        ),
        cardTheme: CardThemeData(
          color: _surface,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(17),
            side: const BorderSide(color: _border),
          ),
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: _surface,
          indicatorColor: _accentSoft,
          labelTextStyle: WidgetStateProperty.resolveWith((states) {
            return TextStyle(
              color: states.contains(WidgetState.selected) ? _accent : _muted,
              fontSize: 12,
              fontWeight: states.contains(WidgetState.selected)
                  ? FontWeight.w600
                  : FontWeight.w400,
            );
          }),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: _surface,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: _border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: _border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: _accent, width: 1.5),
          ),
        ),
      ),
      home: MarsMatchShell(repository: repository),
    );
  }
}

class MarsMatchShell extends StatefulWidget {
  const MarsMatchShell({required this.repository, super.key});

  final LocationRepository repository;

  @override
  State<MarsMatchShell> createState() => _MarsMatchShellState();
}

class _MarsMatchShellState extends State<MarsMatchShell> {
  int _selectedIndex = 0;
  late Future<List<LocationSummary>> _locations;
  final Set<String> _favoriteIds = {};
  String? _matchA;
  String? _matchB;

  @override
  void initState() {
    super.initState();
    _locations = widget.repository.listLocations();
  }

  void _selectPage(int index) => setState(() => _selectedIndex = index);

  Future<void> _reloadLocations() async {
    setState(() => _locations = widget.repository.listLocations());
    await _locations;
  }

  void _toggleFavorite(LocationSummary location) {
    setState(() {
      if (!_favoriteIds.add(location.id)) _favoriteIds.remove(location.id);
    });
  }

  Future<void> _openLocation(LocationSummary location) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => LocationDetailPage(
          repository: widget.repository,
          locationId: location.id,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        titleSpacing: 20,
        title: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: _accent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.public, color: Colors.white, size: 19),
            ),
            const SizedBox(width: 10),
            const Text(
              'MarsMatch',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 18),
            ),
            const Spacer(),
            const _Badge(label: 'Datos locales'),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: _border),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: _buildSelectedPage(),
          ),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _selectPage,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Inicio',
          ),
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore_rounded),
            label: 'Lugares',
          ),
          NavigationDestination(
            icon: Icon(Icons.compare_arrows_rounded),
            label: 'Match',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border_rounded),
            selectedIcon: Icon(Icons.favorite_rounded),
            label: 'Favoritos',
          ),
        ],
      ),
    );
  }

  Widget _buildSelectedPage() {
    if (_selectedIndex == 0) {
      return _HomePage(
        onExplore: () => _selectPage(1),
        onCompare: () => _selectPage(2),
      );
    }

    return FutureBuilder<List<LocationSummary>>(
      future: _locations,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const _CatalogLoading();
        }
        if (snapshot.hasError) {
          return _CatalogMessage(
            message: 'No se pudo cargar el catálogo local.',
            actionLabel: 'Reintentar',
            onAction: _reloadLocations,
          );
        }

        final locations = snapshot.data ?? const <LocationSummary>[];
        if (locations.isEmpty) {
          return _CatalogMessage(
            message: 'No hay lugares disponibles en el catálogo.',
            actionLabel: 'Volver a Inicio',
            onAction: () => _selectPage(0),
          );
        }

        _matchA ??= locations.first.id;
        _matchB ??= locations.length > 1 ? locations[1].id : locations.first.id;

        switch (_selectedIndex) {
          case 1:
            return _LocationsPage(
              locations: locations,
              favoriteIds: _favoriteIds,
              onOpen: _openLocation,
              onToggleFavorite: _toggleFavorite,
            );
          case 2:
            return _MatchPage(
              locations: locations,
              selectedA: _matchA!,
              selectedB: _matchB!,
              onChangedA: (id) => setState(() => _matchA = id),
              onChangedB: (id) => setState(() => _matchB = id),
            );
          case 3:
            return _FavoritesPage(
              locations: locations
                  .where((location) => _favoriteIds.contains(location.id))
                  .toList(growable: false),
              favoriteIds: _favoriteIds,
              onOpen: _openLocation,
              onToggleFavorite: _toggleFavorite,
              onExplore: () => _selectPage(1),
            );
          default:
            return const SizedBox.shrink();
        }
      },
    );
  }
}

class _HomePage extends StatelessWidget {
  const _HomePage({required this.onExplore, required this.onCompare});

  final VoidCallback onExplore;
  final VoidCallback onCompare;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 28),
      children: [
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: _accentSoft,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _Eyebrow('LUGARES EXTREMOS DE LA TIERRA'),
              const SizedBox(height: 12),
              Text(
                'Explora paisajes extremos y sus datos ambientales',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: _ink,
                  fontWeight: FontWeight.w600,
                  height: 1.12,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Consulta sus fuentes, periodos y limitaciones.',
                style: TextStyle(color: _muted, height: 1.45),
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: onExplore,
                icon: const Icon(Icons.explore_outlined),
                label: const Text('Explorar los 6 lugares'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        const _SectionHeading(title: 'Empieza por aquí'),
        const SizedBox(height: 10),
        const _Notice(
          icon: Icons.info_outline_rounded,
          text: 'NASA POWER ofrece estimaciones de grilla/modelo; no son mediciones tomadas en una estación local.',
        ),
        const SizedBox(height: 14),
        OutlinedButton.icon(
          onPressed: onCompare,
          icon: const Icon(Icons.compare_arrows_rounded),
          label: const Text('Ver Match'),
        ),
      ],
    );
  }
}

class _LocationsPage extends StatelessWidget {
  const _LocationsPage({
    required this.locations,
    required this.favoriteIds,
    required this.onOpen,
    required this.onToggleFavorite,
  });

  final List<LocationSummary> locations;
  final Set<String> favoriteIds;
  final ValueChanged<LocationSummary> onOpen;
  final ValueChanged<LocationSummary> onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 28),
      children: [
        _SectionHeading(
          title: 'Lugares',
          trailing: '${locations.length} sitios',
        ),
        const SizedBox(height: 8),
        const Text(
          'Elige un lugar para consultar su ficha ambiental y sus fuentes.',
          style: TextStyle(color: _muted, height: 1.4),
        ),
        const SizedBox(height: 14),
        for (final location in locations)
          _LocationTile(
            location: location,
            isFavorite: favoriteIds.contains(location.id),
            onOpen: () => onOpen(location),
            onToggleFavorite: () => onToggleFavorite(location),
          ),
      ],
    );
  }
}

class _MatchPage extends StatelessWidget {
  const _MatchPage({
    required this.locations,
    required this.selectedA,
    required this.selectedB,
    required this.onChangedA,
    required this.onChangedB,
  });

  final List<LocationSummary> locations;
  final String selectedA;
  final String selectedB;
  final ValueChanged<String> onChangedA;
  final ValueChanged<String> onChangedB;

  LocationSummary _locationFor(String id) => locations.firstWhere(
    (location) => location.id == id,
    orElse: () => locations.first,
  );

  @override
  Widget build(BuildContext context) {
    final locationA = _locationFor(selectedA);
    final locationB = _locationFor(selectedB);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 28),
      children: [
        Text('Match', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 5),
        const Text(
          'Selecciona dos lugares para verlos lado a lado.',
          style: TextStyle(color: _muted),
        ),
        const SizedBox(height: 14),
        const _Badge(label: 'Sin puntuación de similitud'),
        const SizedBox(height: 18),
        _LocationSelector(
          locations: locations,
          label: 'Lugar A',
          value: selectedA,
          onChanged: onChangedA,
        ),
        const SizedBox(height: 12),
        _LocationSelector(
          locations: locations,
          label: 'Lugar B',
          value: selectedB,
          onChanged: onChangedB,
        ),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: _PlaceSummary(label: 'Lugar A', location: locationA),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _PlaceSummary(label: 'Lugar B', location: locationB),
            ),
          ],
        ),
        const SizedBox(height: 14),
        const _Notice(
          icon: Icons.pending_outlined,
          text: 'Esta vista no calcula similitud ni ranking. Esos resultados requieren fuentes y un método aprobados.',
        ),
      ],
    );
  }
}

class _FavoritesPage extends StatelessWidget {
  const _FavoritesPage({
    required this.locations,
    required this.favoriteIds,
    required this.onOpen,
    required this.onToggleFavorite,
    required this.onExplore,
  });

  final List<LocationSummary> locations;
  final Set<String> favoriteIds;
  final ValueChanged<LocationSummary> onOpen;
  final ValueChanged<LocationSummary> onToggleFavorite;
  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    if (locations.isEmpty) {
      return ListView(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 28),
        children: [
          Text('Favoritos', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 6),
          const Text(
            'Los lugares guardados se conservan durante esta sesión.',
            style: TextStyle(color: _muted),
          ),
          const SizedBox(height: 54),
          const Icon(Icons.favorite_border_rounded, size: 36, color: _accent),
          const SizedBox(height: 12),
          const Text(
            'Aún no tienes favoritos',
            textAlign: TextAlign.center,
            style: TextStyle(fontWeight: FontWeight.w600, color: _ink),
          ),
          const SizedBox(height: 6),
          const Text(
            'Guarda un lugar con la estrella desde el catálogo.',
            textAlign: TextAlign.center,
            style: TextStyle(color: _muted),
          ),
          const SizedBox(height: 16),
          Center(
            child: OutlinedButton.icon(
              onPressed: onExplore,
              icon: const Icon(Icons.explore_outlined),
              label: const Text('Ver lugares'),
            ),
          ),
        ],
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 28),
      children: [
        Text('Favoritos', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 6),
        const Text(
          'Guardados durante esta sesión.',
          style: TextStyle(color: _muted),
        ),
        const SizedBox(height: 14),
        for (final location in locations)
          _LocationTile(
            location: location,
            isFavorite: favoriteIds.contains(location.id),
            onOpen: () => onOpen(location),
            onToggleFavorite: () => onToggleFavorite(location),
          ),
      ],
    );
  }
}

class _LocationSelector extends StatelessWidget {
  const _LocationSelector({
    required this.locations,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final List<LocationSummary> locations;
  final String label;
  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      decoration: InputDecoration(labelText: label),
      isExpanded: true,
      items: [
        for (final location in locations)
          DropdownMenuItem(
            value: location.id,
            child: Text(location.name, overflow: TextOverflow.ellipsis),
          ),
      ],
      onChanged: (nextValue) {
        if (nextValue != null) onChanged(nextValue);
      },
    );
  }
}

class _PlaceSummary extends StatelessWidget {
  const _PlaceSummary({required this.label, required this.location});

  final String label;
  final LocationSummary location;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _accentSoft,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: _muted, fontSize: 12)),
          const SizedBox(height: 5),
          Text(
            location.name,
            style: const TextStyle(color: _ink, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _LocationTile extends StatelessWidget {
  const _LocationTile({
    required this.location,
    required this.isFavorite,
    required this.onOpen,
    required this.onToggleFavorite,
  });

  final LocationSummary location;
  final bool isFavorite;
  final VoidCallback onOpen;
  final VoidCallback onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        minVerticalPadding: 10,
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: _accentSoft,
            borderRadius: BorderRadius.circular(13),
          ),
          child: const Icon(Icons.place_outlined, color: _accent),
        ),
        title: Text(
          location.name,
          style: const TextStyle(color: _ink, fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          location.regionLabel,
          style: const TextStyle(color: _muted),
        ),
        onTap: onOpen,
        trailing: IconButton(
          tooltip: isFavorite ? 'Quitar de favoritos' : 'Añadir a favoritos',
          onPressed: onToggleFavorite,
          icon: Icon(
            isFavorite ? Icons.star_rounded : Icons.star_border_rounded,
            color: isFavorite ? _accent : _muted,
          ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: _accentSoft,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Text(
          label,
          style: const TextStyle(
            color: _accent,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.title, this.trailing});

  final String title;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(color: _ink, fontWeight: FontWeight.w600),
          ),
        ),
        if (trailing != null)
          Text(trailing!, style: const TextStyle(color: _muted, fontSize: 13)),
      ],
    );
  }
}

class _Eyebrow extends StatelessWidget {
  const _Eyebrow(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: _accent,
        fontSize: 12,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.7,
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: _accent),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(color: _muted, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}

class _CatalogLoading extends StatelessWidget {
  const _CatalogLoading();

  @override
  Widget build(BuildContext context) =>
      const Center(child: CircularProgressIndicator());
}

class _CatalogMessage extends StatelessWidget {
  const _CatalogMessage({
    required this.message,
    required this.actionLabel,
    required this.onAction,
  });

  final String message;
  final String actionLabel;
  final VoidCallback onAction;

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
              onPressed: onAction,
              icon: const Icon(Icons.refresh),
              label: Text(actionLabel),
            ),
          ],
        ),
      ),
    );
  }
}
