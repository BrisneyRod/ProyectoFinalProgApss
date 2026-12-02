import 'package:flutter/material.dart';

void main() {
  runApp(const MarsMatchApp());
}

const Color _accent = Color(0xFF984D49);
const Color _accentSoft = Color(0xFFF3E9E7);
const Color _ink = Color(0xFF292524);
const Color _muted = Color(0xFF716967);
const Color _background = Color(0xFFF8F6F4);
const Color _surface = Color(0xFFFFFFFF);
const Color _border = Color(0xFFE8DFDC);

/// Local preview data only. These are the six place names from the draft
/// contract; no environmental measurements or scientific results are used.
const List<LocationSummary> _demoLocations = [
  LocationSummary(id: 'chimborazo_arenal', name: 'Arenal del Chimborazo'),
  LocationSummary(
    id: 'galapagos_sierra_negra',
    name: 'Sierra Negra, Galápagos',
  ),
  LocationSummary(id: 'atacama', name: 'Desierto de Atacama'),
  LocationSummary(id: 'death_valley', name: 'Valle de la Muerte'),
  LocationSummary(id: 'haughton_crater', name: 'Cráter Haughton'),
  LocationSummary(id: 'mcmurdo_dry_valleys', name: 'Valles Secos de McMurdo'),
];

class LocationSummary {
  const LocationSummary({required this.id, required this.name});

  final String id;
  final String name;
}

class MarsMatchApp extends StatelessWidget {
  const MarsMatchApp({super.key});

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
      home: const MarsMatchShell(),
    );
  }
}

class MarsMatchShell extends StatefulWidget {
  const MarsMatchShell({super.key});

  @override
  State<MarsMatchShell> createState() => _MarsMatchShellState();
}

class _MarsMatchShellState extends State<MarsMatchShell> {
  int _selectedIndex = 0;
  LocationSummary? _selectedLocation;
  final Set<String> _favoriteIds = {};
  String _matchA = _demoLocations[0].id;
  String _matchB = _demoLocations[1].id;

  void _selectPage(int index) {
    setState(() {
      _selectedIndex = index;
      _selectedLocation = null;
    });
  }

  void _toggleFavorite(LocationSummary location) {
    setState(() {
      if (!_favoriteIds.add(location.id)) {
        _favoriteIds.remove(location.id);
      }
    });
  }

  void _openLocation(LocationSummary location) {
    setState(() => _selectedLocation = location);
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
            const _PreviewBadge(),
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
            child: _selectedLocation == null
                ? _buildSelectedPage()
                : _LocationDetailPage(
                    location: _selectedLocation!,
                    isFavorite: _favoriteIds.contains(_selectedLocation!.id),
                    onBack: () => setState(() => _selectedLocation = null),
                    onToggleFavorite: () => _toggleFavorite(_selectedLocation!),
                  ),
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
    switch (_selectedIndex) {
      case 1:
        return _LocationsPage(
          locations: _demoLocations,
          favoriteIds: _favoriteIds,
          onOpen: _openLocation,
          onToggleFavorite: _toggleFavorite,
        );
      case 2:
        return _MatchPage(
          selectedA: _matchA,
          selectedB: _matchB,
          onChangedA: (value) => setState(() => _matchA = value),
          onChangedB: (value) => setState(() => _matchB = value),
        );
      case 3:
        return _FavoritesPage(
          locations: _demoLocations
              .where((location) => _favoriteIds.contains(location.id))
              .toList(),
          favoriteIds: _favoriteIds,
          onOpen: _openLocation,
          onToggleFavorite: _toggleFavorite,
          onExplore: () => _selectPage(1),
        );
      default:
        return _HomePage(
          onExplore: () => _selectPage(1),
          onCompare: () => _selectPage(2),
        );
    }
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
                'Explora paisajes que nos ayudan a entender Marte',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: _ink,
                  fontWeight: FontWeight.w600,
                  height: 1.12,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Consulta información ambiental, su procedencia y sus límites.',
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
          text: 'Boceto con datos locales de prueba. No incluye mediciones ambientales validadas.',
        ),
        const SizedBox(height: 14),
        OutlinedButton.icon(
          onPressed: onCompare,
          icon: const Icon(Icons.compare_arrows_rounded),
          label: const Text('Comparar dos lugares'),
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
        const _SectionHeading(title: 'Lugares', trailing: '6 sitios'),
        const SizedBox(height: 8),
        const Text(
          'Elige un lugar para abrir su ficha. Las mediciones siguen pendientes de validación.',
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
    required this.selectedA,
    required this.selectedB,
    required this.onChangedA,
    required this.onChangedB,
  });

  final String selectedA;
  final String selectedB;
  final ValueChanged<String> onChangedA;
  final ValueChanged<String> onChangedB;

  LocationSummary _locationFor(String id) => _demoLocations.firstWhere(
    (location) => location.id == id,
    orElse: () => _demoLocations.first,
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
          'Compara dos lugares lado a lado.',
          style: TextStyle(color: _muted),
        ),
        const SizedBox(height: 14),
        const _PreviewBadge(label: 'Prueba local · sin puntuación'),
        const SizedBox(height: 18),
        _LocationSelector(
          label: 'Lugar A',
          value: selectedA,
          onChanged: onChangedA,
        ),
        const SizedBox(height: 12),
        _LocationSelector(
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
          text: 'Las variables comparables aparecerán cuando los datos de ambos lugares estén validados. Esta vista previa no calcula resultados.',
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
            'Tus lugares guardados durante esta prueba local.',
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
          'Guardados solo mientras esta prueba está abierta.',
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

class _LocationDetailPage extends StatelessWidget {
  const _LocationDetailPage({
    required this.location,
    required this.isFavorite,
    required this.onBack,
    required this.onToggleFavorite,
  });

  final LocationSummary location;
  final bool isFavorite;
  final VoidCallback onBack;
  final VoidCallback onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back_rounded),
            label: const Text('Volver a lugares'),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          location.name,
          style: Theme.of(context).textTheme.headlineSmall
              ?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 10),
        const _PreviewBadge(label: 'Ficha de prueba local'),
        const SizedBox(height: 20),
        const _SectionHeading(title: 'Variables ambientales'),
        const SizedBox(height: 8),
        const _Notice(
          icon: Icons.pending_outlined,
          text: 'Variables, unidades y período: pendientes de validación.',
        ),
        const SizedBox(height: 20),
        const _SectionHeading(title: 'Fuente y limitaciones'),
        const SizedBox(height: 8),
        const Text(
          'La fuente y sus limitaciones se mostrarán aquí después de validar los datos.',
          style: TextStyle(color: _muted, height: 1.45),
        ),
        const SizedBox(height: 18),
        OutlinedButton.icon(
          onPressed: onToggleFavorite,
          icon: Icon(
            isFavorite ? Icons.star_rounded : Icons.star_border_rounded,
          ),
          label: Text(
            isFavorite ? 'Guardado en favoritos' : 'Guardar en favoritos',
          ),
        ),
      ],
    );
  }
}

class _LocationSelector extends StatelessWidget {
  const _LocationSelector({
    required this.label,
    required this.value,
    required this.onChanged,
  });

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
        for (final location in _demoLocations)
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
      color: _surface,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(17),
        side: const BorderSide(color: _border),
      ),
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
        subtitle: const Text(
          'Ficha · datos por validar',
          style: TextStyle(color: _muted),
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

class _PreviewBadge extends StatelessWidget {
  const _PreviewBadge({this.label = 'Prueba local'});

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
