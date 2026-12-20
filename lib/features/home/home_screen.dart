import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../../core/theme/brand.dart';

class NearUsHomeScreen extends StatefulWidget {
  const NearUsHomeScreen({super.key});

  @override
  State<NearUsHomeScreen> createState() => _NearUsHomeScreenState();
}

class _NearUsHomeScreenState extends State<NearUsHomeScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      const _MapTab(),
      const _ConnectionsTab(),
      const _MessagesTab(),
      const _ProfileTab(),
    ];
    return Scaffold(
      body: IndexedStack(index: _tab, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (value) => setState(() => _tab = value),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.map_outlined), selectedIcon: Icon(Icons.map), label: 'Map'),
          NavigationDestination(icon: Icon(Icons.people_outline), selectedIcon: Icon(Icons.people), label: 'People'),
          NavigationDestination(icon: Icon(Icons.chat_bubble_outline), selectedIcon: Icon(Icons.chat_bubble), label: 'Messages'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'You'),
        ],
      ),
    );
  }
}

class _MapTab extends StatefulWidget {
  const _MapTab();

  @override
  State<_MapTab> createState() => _MapTabState();
}

class _MapTabState extends State<_MapTab> {
  static const _fallback = LatLng(31.7917, -7.0926);
  final MapController _mapController = MapController();
  LatLng? _myLocation;
  bool _mapReady = false;
  bool _locating = false;

  Future<void> _locateMe() async {
    if (_locating) return;
    setState(() => _locating = true);
    try {
      final enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) {
        _notice('Turn on your phone’s location services, then try again.');
        return;
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        _notice('Location permission is off. You can enable it in Android settings.');
        return;
      }
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
      );
      final point = LatLng(position.latitude, position.longitude);
      if (!mounted) return;
      setState(() => _myLocation = point);
      if (_mapReady) _mapController.move(point, 15);
    } catch (_) {
      _notice('Could not get your location. Check your connection and try again.');
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  void _notice(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Stack(
      children: [
        FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: _fallback,
            initialZoom: 5.4,
            minZoom: 3,
            maxZoom: 18,
            onMapReady: () => _mapReady = true,
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.nearus.app',
              maxZoom: 19,
            ),
            if (_myLocation != null)
              MarkerLayer(markers: [
                Marker(
                  point: _myLocation!,
                  width: 34,
                  height: 34,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Brand.teal,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 4),
                      boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 10)],
                    ),
                  ),
                ),
              ]),
            RichAttributionWidget(
              alignment: AttributionAlignment.bottomLeft,
              attributions: const [TextSourceAttribution('© OpenStreetMap contributors')],
            ),
          ],
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Material(
                  color: scheme.surface.withValues(alpha: 0.96),
                  elevation: 3,
                  borderRadius: BorderRadius.circular(20),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                    child: Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(color: Brand.coral.withValues(alpha: .14), borderRadius: BorderRadius.circular(13)),
                          child: const Icon(Icons.near_me_rounded, color: Brand.coral),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('NearUs', style: theme.textTheme.titleMedium),
                              Text('Your people, a little closer.', style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
                            ],
                          ),
                        ),
                        Icon(Icons.shield_outlined, color: scheme.onSurfaceVariant),
                      ],
                    ),
                  ),
                ),
                const Spacer(),
                Align(
                  alignment: Alignment.centerRight,
                  child: FloatingActionButton.small(
                    heroTag: 'locate-me',
                    onPressed: _locating ? null : _locateMe,
                    child: _locating
                        ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                        : const Icon(Icons.my_location_rounded),
                  ),
                ),
                const SizedBox(height: 14),
                Material(
                  color: scheme.surface,
                  elevation: 5,
                  borderRadius: BorderRadius.circular(24),
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.people_alt_outlined, color: scheme.primary),
                            const SizedBox(width: 8),
                            Text('Your circle', style: theme.textTheme.titleMedium),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(color: scheme.surfaceContainerHighest, borderRadius: BorderRadius.circular(20)),
                              child: Text('0 connected', style: theme.textTheme.labelSmall),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text('Your map is ready for your people.', style: theme.textTheme.titleSmall),
                        const SizedBox(height: 4),
                        Text('When someone accepts your private invitation and chooses to share their location, they’ll appear here. Nothing is shared by default.', style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant, height: 1.4)),
                        const SizedBox(height: 14),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: () => _notice('Private invitations are the next feature being connected. Your location is not being shared.'),
                            icon: const Icon(Icons.person_add_alt_1),
                            label: const Text('Connect someone'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ConnectionsTab extends StatelessWidget {
  const _ConnectionsTab();

  @override
  Widget build(BuildContext context) => const _EmptyFeaturePage(
    icon: Icons.people_alt_outlined,
    title: 'Your people',
    description: 'Your trusted circle will live here. Connections only appear after both people accept an invitation.',
    action: 'Private invitations are coming next.',
  );
}

class _MessagesTab extends StatelessWidget {
  const _MessagesTab();

  @override
  Widget build(BuildContext context) => const _EmptyFeaturePage(
    icon: Icons.chat_bubble_outline_rounded,
    title: 'Messages',
    description: 'Private conversations with your connected people will appear here.',
    action: 'Messaging is on the roadmap.',
  );
}

class _ProfileTab extends StatelessWidget {
  const _ProfileTab();

  @override
  Widget build(BuildContext context) => _EmptyFeaturePage(
    icon: Icons.shield_outlined,
    title: 'You’re in control',
    description: 'NearUs is designed around consent. Your location is not shared until you choose to share it with an accepted connection.',
    action: 'Location sharing is currently off.',
  );
}

class _EmptyFeaturePage extends StatelessWidget {
  const _EmptyFeaturePage({required this.icon, required this.title, required this.description, required this.action});

  final IconData icon;
  final String title;
  final String description;
  final String action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 18),
            Text('NearUs', style: theme.textTheme.titleMedium?.copyWith(color: scheme.primary)),
            const Spacer(),
            Center(
              child: Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(color: scheme.surfaceContainerHighest, borderRadius: BorderRadius.circular(28)),
                child: Icon(icon, size: 40, color: scheme.primary),
              ),
            ),
            const SizedBox(height: 24),
            Center(child: Text(title, style: theme.textTheme.headlineSmall, textAlign: TextAlign.center)),
            const SizedBox(height: 10),
            Text(description, style: theme.textTheme.bodyLarge?.copyWith(color: scheme.onSurfaceVariant), textAlign: TextAlign.center),
            const SizedBox(height: 18),
            Center(child: Text(action, style: theme.textTheme.labelLarge?.copyWith(color: scheme.primary))),
            const Spacer(flex: 2),
          ],
        ),
      ),
    );
  }
}
