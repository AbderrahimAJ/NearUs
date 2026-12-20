import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../../core/theme/brand.dart';
import '../auth/anonymous_auth_repository.dart';
import 'friend_repository.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _tab = 0;
  final _peopleKey = GlobalKey<_PeopleTabState>();

  @override
  Widget build(BuildContext context) {
    final pages = [
      _MapTab(onOpenPeople: () => setState(() => _tab = 1)),
      _PeopleTab(key: _peopleKey),
      const _MessagesTab(),
      const _ProfileTab(),
    ];
    return Scaffold(
      body: IndexedStack(index: _tab, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (value) {
          setState(() => _tab = value);
          if (value == 1) _peopleKey.currentState?.refresh();
        },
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
  const _MapTab({required this.onOpenPeople});

  final VoidCallback onOpenPeople;

  @override
  State<_MapTab> createState() => _MapTabState();
}

class _MapTabState extends State<_MapTab> {
  final MapController _mapController = MapController();
  LatLng? _position;
  bool _mapReady = false;
  bool _locating = false;
  bool _satellite = false;
  String? _message;

  Future<void> _locate() async {
    if (_locating) return;
    setState(() {
      _locating = true;
      _message = null;
    });
    try {
      final enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) {
        if (mounted) {
          setState(() => _message = 'Turn on your phone location services, then try again.');
        }
        return;
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        if (mounted) {
          setState(() => _message = 'Location permission is off. You can enable it in Android settings.');
        }
        return;
      }
      final current = await Geolocator.getCurrentPosition();
      final point = LatLng(current.latitude, current.longitude);
      if (!mounted) return;
      setState(() => _position = point);
      if (_mapReady) _mapController.move(point, 16);
    } catch (_) {
      if (mounted) {
        setState(() => _message = 'Could not get your location. Please try again.');
      }
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const ink = Color(0xFF172B3A);
    const muted = Color(0xFF738391);
    const accent = Color(0xFF16A6A1);

    return SafeArea(
      top: true,
      bottom: false,
      child: Stack(
        children: [
        Positioned.fill(
          child: FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: const LatLng(34.6814, -1.9086),
              initialZoom: 14,
              onMapReady: () {
                _mapReady = true;
                if (_position != null) _mapController.move(_position!, 16);
              },
            ),
            children: [
              TileLayer(
                urlTemplate: _satellite
                    ? 'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}'
                    : 'https://{s}.basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}{r}.png',
                subdomains: _satellite ? const [] : const ['a', 'b', 'c', 'd'],
                userAgentPackageName: 'com.abderrahim.nearus',
              ),
              if (_position != null)
                MarkerLayer(
                  markers: [
                    Marker(
                      point: _position!,
                      width: 30,
                      height: 30,
                      child: Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFF2878F0),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 4),
                          boxShadow: const [
                            BoxShadow(color: Color(0x55000000), blurRadius: 12, offset: Offset(0, 3)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              RichAttributionWidget(
                attributions: [
                  if (_satellite)
                    TextSourceAttribution('Tiles © Esri')
                  else ...[
                    TextSourceAttribution('© OpenStreetMap contributors'),
                    TextSourceAttribution('© CARTO'),
                  ],
                ],
              ),
            ],
          ),
        ),

        // Compact navigation-style top bar: the map remains the hero.
        Positioned(
          top: 12,
          left: 14,
          right: 14,
          child: Row(
            children: [
              Material(
                color: Colors.white,
                elevation: 7,
                shadowColor: const Color(0x260D2638),
                borderRadius: BorderRadius.circular(20),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 16, 10),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: const Color(0xFFE2F6F3),
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: const Icon(Icons.near_me_rounded, color: accent, size: 22),
                      ),
                      const SizedBox(width: 10),
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('NearUs', style: TextStyle(color: ink, fontSize: 16, fontWeight: FontWeight.w800, height: 1.1)),
                          SizedBox(height: 3),
                          Text('YOUR WORLD, CLOSER', style: TextStyle(color: muted, fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 1.05)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              Material(
                color: Colors.white,
                elevation: 7,
                shadowColor: const Color(0x260D2638),
                borderRadius: BorderRadius.circular(30),
                child: InkWell(
                  borderRadius: BorderRadius.circular(30),
                  onTap: widget.onOpenPeople,
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.people_alt_rounded, color: ink, size: 19),
                        SizedBox(width: 7),
                        Text('People', style: TextStyle(color: ink, fontWeight: FontWeight.w700, fontSize: 13)),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        // Map controls grouped in a floating vertical rail.
        Positioned(
          right: 14,
          bottom: 172,
          child: Material(
            color: Colors.white,
            elevation: 8,
            shadowColor: const Color(0x260D2638),
            borderRadius: BorderRadius.circular(18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                InkWell(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
                  onTap: () => setState(() => _satellite = !_satellite),
                  child: SizedBox(
                    width: 50,
                    height: 50,
                    child: Icon(_satellite ? Icons.map_rounded : Icons.satellite_alt_rounded, color: ink, size: 22),
                  ),
                ),
                Container(width: 28, height: 1, color: const Color(0xFFE8EDF0)),
                InkWell(
                  borderRadius: const BorderRadius.vertical(bottom: Radius.circular(18)),
                  onTap: _locating ? null : _locate,
                  child: SizedBox(
                    width: 50,
                    height: 50,
                    child: Center(
                      child: _locating
                          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2.2))
                          : const Icon(Icons.my_location_rounded, color: Color(0xFF2878F0), size: 22),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        // A real call-to-action to the existing People screen, not a fake search box.
        Positioned(
          left: 14,
          right: 14,
          bottom: 12,
          child: Material(
            color: Colors.white,
            elevation: 10,
            shadowColor: const Color(0x300D2638),
            borderRadius: BorderRadius.circular(24),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(17, 15, 13, 14),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(color: const Color(0xFFE8F7F5), borderRadius: BorderRadius.circular(11)),
                        child: const Icon(Icons.groups_rounded, color: accent, size: 20),
                      ),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Your circle', style: TextStyle(color: ink, fontSize: 15, fontWeight: FontWeight.w800)),
                            SizedBox(height: 2),
                            Text('Stay close to the people who matter.', style: TextStyle(color: muted, fontSize: 11.5)),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                        decoration: BoxDecoration(color: const Color(0xFFFFF4D8), borderRadius: BorderRadius.circular(20)),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.lock_rounded, color: Color(0xFF9A6A12), size: 12),
                            SizedBox(width: 4),
                            Text('PRIVATE', style: TextStyle(color: Color(0xFF9A6A12), fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: .7)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 13),
                  SizedBox(
                    width: double.infinity,
                    height: 43,
                    child: FilledButton.icon(
                      onPressed: widget.onOpenPeople,
                      style: FilledButton.styleFrom(
                        backgroundColor: ink,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        elevation: 0,
                      ),
                      icon: const Icon(Icons.person_add_alt_1_rounded, size: 17),
                      label: const Text('Manage your people', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        if (_message != null)
          Positioned(
            top: 78,
            left: 14,
            right: 14,
            child: Material(
              color: theme.colorScheme.errorContainer,
              borderRadius: BorderRadius.circular(14),
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(_message!, style: TextStyle(color: theme.colorScheme.onErrorContainer)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PeopleTab extends ConsumerStatefulWidget {
  const _PeopleTab({super.key});

  @override
  ConsumerState<_PeopleTab> createState() => _PeopleTabState();
}

class _PeopleTabState extends ConsumerState<_PeopleTab> {
  final _codeController = TextEditingController();
  late Future<_PeopleData> _data;
  bool _sending = false;
  String? _feedback;

  @override
  void initState() {
    super.initState();
    _data = _load();
  }

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<_PeopleData> _load() async {
    final repository = ref.read(friendRepositoryProvider);
    final results = await Future.wait([
      repository.getMyInviteCode(),
      repository.getFriends(),
      repository.getIncomingRequests(),
    ]);
    return _PeopleData(
      results[0] as String,
      results[1] as List<Map<String, dynamic>>,
      results[2] as List<Map<String, dynamic>>,
    );
  }

  void refresh() => setState(() => _data = _load());

  Future<void> _send() async {
    if (_sending) return;
    final code = _codeController.text.trim();
    if (code.length != 8) {
      setState(() => _feedback = 'Enter the 8-character invite code.');
      return;
    }
    setState(() {
      _sending = true;
      _feedback = null;
    });
    try {
      final message = await ref.read(friendRepositoryProvider).sendRequest(code);
      _codeController.clear();
      if (mounted) setState(() => _feedback = message);
      refresh();
    } catch (error) {
      if (mounted) setState(() => _feedback = _friendlyError(error));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _respond(String id, bool accept) async {
    try {
      await ref.read(friendRepositoryProvider).respond(id, accept: accept);
      refresh();
    } catch (error) {
      if (mounted) setState(() => _feedback = _friendlyError(error));
    }
  }

  Future<void> _removeFriend(String friendId, String displayName) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Remove friend?'),
        content: Text(
          'Remove $displayName from your friends? This will disconnect you on both accounts. You can invite each other again later.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await ref.read(friendRepositoryProvider).removeFriend(friendId);
      if (mounted) {
        setState(() => _feedback = '$displayName was removed from your friends.');
        refresh();
      }
    } catch (error) {
      if (mounted) setState(() => _feedback = _friendlyError(error));
    }
  }

  String _friendlyError(Object error) {
    final message = error.toString();
    return message.replaceFirst(RegExp(r'^.*Exception: '), '');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: FutureBuilder<_PeopleData>(
        future: _data,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return _LoadError(message: _friendlyError(snapshot.error!), onRetry: refresh);
          }
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final data = snapshot.data!;
          return RefreshIndicator(
            onRefresh: () async => refresh(),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
              children: [
                Text('People', style: theme.textTheme.headlineMedium),
                const SizedBox(height: 6),
                Text('Connect with people you know. Nobody appears on your map unless you both choose to share.', style: theme.textTheme.bodyMedium),
                const SizedBox(height: 22),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Your invite code', style: theme.textTheme.titleMedium),
                        const SizedBox(height: 6),
                        Text('Share this code privately with someone you trust.', style: theme.textTheme.bodySmall),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(child: SelectableText(data.inviteCode, style: theme.textTheme.headlineMedium?.copyWith(letterSpacing: 4, color: Brand.tealDeep))),
                            IconButton.filledTonal(
                              tooltip: 'Copy invite code',
                              onPressed: () async {
                                await Clipboard.setData(ClipboardData(text: data.inviteCode));
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Invite code copied. Share it only with people you trust.')),
                                  );
                                }
                              },
                              icon: const Icon(Icons.copy),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text('Add someone', style: theme.textTheme.titleLarge),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _codeController,
                        textCapitalization: TextCapitalization.characters,
                        maxLength: 8,
                        decoration: const InputDecoration(hintText: 'Enter invite code', counterText: '', prefixIcon: Icon(Icons.key)),
                      ),
                    ),
                    const SizedBox(width: 10),
                    FilledButton(
                      onPressed: _sending ? null : _send,
                      child: _sending ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('Invite'),
                    ),
                  ],
                ),
                if (_feedback != null) Padding(padding: const EdgeInsets.only(bottom: 12), child: Text(_feedback!, style: theme.textTheme.bodySmall)),
                if (data.requests.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text('Invitations for you', style: theme.textTheme.titleLarge),
                  const SizedBox(height: 8),
                  for (final request in data.requests)
                    Card(
                      child: ListTile(
                        leading: const CircleAvatar(child: Icon(Icons.person_outline)),
                        title: Text(request['sender_name'] as String? ?? 'NearUs member'),
                        subtitle: Text('Code: ${request['sender_invite_code'] ?? ''}'),
                        trailing: Wrap(
                          spacing: 4,
                          children: [
                            IconButton(tooltip: 'Accept', onPressed: () => _respond(request['request_id'] as String, true), icon: const Icon(Icons.check_circle, color: Brand.tealDeep)),
                            IconButton(tooltip: 'Decline', onPressed: () => _respond(request['request_id'] as String, false), icon: const Icon(Icons.close)),
                          ],
                        ),
                      ),
                    ),
                ],
                const SizedBox(height: 18),
                Text('Your people · ${data.friends.length}', style: theme.textTheme.titleLarge),
                const SizedBox(height: 8),
                if (data.friends.isEmpty)
                  const _EmptyState(icon: Icons.people_outline, title: 'Your circle starts here', detail: 'When someone accepts an invitation, they’ll appear here.'),
                for (final friend in data.friends)
                  Card(
                    child: ListTile(
                      leading: const CircleAvatar(child: Icon(Icons.person)),
                      title: Text(friend['display_name'] as String? ?? 'NearUs friend'),
                      subtitle: const Text('Connected · location sharing off'),
                      trailing: IconButton(
                        tooltip: 'Remove friend',
                        onPressed: () => _removeFriend(
                          friend['friend_id'] as String,
                          friend['display_name'] as String? ?? 'this person',
                        ),
                        icon: const Icon(Icons.person_remove_outlined),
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

class _PeopleData {
  const _PeopleData(this.inviteCode, this.friends, this.requests);
  final String inviteCode;
  final List<Map<String, dynamic>> friends;
  final List<Map<String, dynamic>> requests;
}

class _ProfileTab extends ConsumerWidget {
  const _ProfileTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(supabaseClientProvider)?.auth.currentUser;
    final theme = Theme.of(context);
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text('You', style: theme.textTheme.headlineMedium),
          const SizedBox(height: 20),
          const CircleAvatar(radius: 34, child: Icon(Icons.person, size: 34)),
          const SizedBox(height: 12),
          Text(user?.userMetadata?['display_name'] as String? ?? 'Your NearUs account', textAlign: TextAlign.center, style: theme.textTheme.titleLarge),
          const SizedBox(height: 6),
          const Text('Anonymous account', textAlign: TextAlign.center),
          const SizedBox(height: 24),
          const Card(
            child: ListTile(
              leading: Icon(Icons.shield_outlined),
              title: Text('Privacy first'),
              subtitle: Text('Your location is not shared. You decide when to turn sharing on.'),
            ),
          ),
          const Card(
            child: ListTile(
              leading: Icon(Icons.link),
              title: Text('Account recovery'),
              subtitle: Text('Account linking will be added before public launch. Keep this app installed for now.'),
            ),
          ),
        ],
      ),
    );
  }
}

class _MessagesTab extends StatelessWidget {
  const _MessagesTab();

  @override
  Widget build(BuildContext context) => const SafeArea(
    child: _EmptyState(
      icon: Icons.chat_bubble_outline,
      title: 'Messages are coming',
      detail: 'Your private conversations will live here once the messaging layer is connected.',
    ),
  );
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.icon, required this.title, required this.detail});
  final IconData icon;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(28),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 42, color: theme.colorScheme.secondary),
            const SizedBox(height: 14),
            Text(title, style: theme.textTheme.titleLarge, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(detail, style: theme.textTheme.bodyMedium, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.cloud_off_outlined, size: 40),
          const SizedBox(height: 12),
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          FilledButton.tonal(onPressed: onRetry, child: const Text('Try again')),
        ],
      ),
    ),
  );
}
