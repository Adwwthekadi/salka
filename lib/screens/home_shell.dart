import 'package:flutter/material.dart';

import '../data/demo_data.dart';
import '../l10n/app_strings.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'favorites_screen.dart';
import 'profile_screen.dart';
import 'route_search_screen.dart';
import 'trips_screen.dart';

class HomeShell extends StatefulWidget {
  final AppState app;
  const HomeShell({super.key, required this.app});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final pages = [
      HomeTab(app: widget.app),
      const FavoritesScreen(),
      const TripsScreen(),
      ProfileScreen(app: widget.app),
    ];
    return Scaffold(
      body: IndexedStack(index: _tab, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        height: 68,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        onDestinationSelected: (i) => setState(() => _tab = i),
        backgroundColor: Colors.white,
        indicatorColor: AppTheme.primary.withOpacity(0.12),
        destinations: [
          NavigationDestination(
              icon: const Icon(Icons.home_outlined),
              selectedIcon: const Icon(Icons.home, color: AppTheme.primary),
              label: s.t('nav_home')),
          NavigationDestination(
              icon: const Icon(Icons.favorite_border),
              selectedIcon: const Icon(Icons.favorite, color: AppTheme.primary),
              label: s.t('nav_favorites')),
          NavigationDestination(
              icon: const Icon(Icons.history),
              selectedIcon: const Icon(Icons.history, color: AppTheme.primary),
              label: s.t('nav_trips')),
          NavigationDestination(
              icon: const Icon(Icons.person_outline),
              selectedIcon: const Icon(Icons.person, color: AppTheme.primary),
              label: s.t('nav_profile')),
        ],
      ),
    );
  }
}

class HomeTab extends StatelessWidget {
  final AppState app;
  const HomeTab({super.key, required this.app});

  static const _me = LatLng(30.0444, 31.2357); // Tahrir as current location

  void _pickShortcut(BuildContext context,
      {required bool isHome, required AppState app}) {
    final s = S.of(context);
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(isHome ? s.t('home_shortcut') : s.t('work_shortcut'),
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w800)),
              ),
              for (final p in DemoData.places.take(8))
                ListTile(
                  leading: const Icon(Icons.place_outlined,
                      color: AppTheme.primary),
                  title: Text(placeName(ctx, p.id)),
                  onTap: () {
                    Navigator.pop(ctx);
                    if (isHome) {
                      app.savedHomeId = p.id;
                      Navigator.of(ctx).push(MaterialPageRoute(
                          builder: (_) => RouteSearchScreen(
                              app: app, initialOrigin: p.id)));
                    } else {
                      app.savedWorkId = p.id;
                      Navigator.of(ctx).push(MaterialPageRoute(
                          builder: (_) => RouteSearchScreen(
                              app: app, initialDest: p.id)));
                    }
                  },
                ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.route, color: Colors.white),
            const SizedBox(width: 8),
            Text(s.t('app_name')),
          ],
        ),
      ),
      body: Column(
        children: [
          // "Where to?" search bar card
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
            child: Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              elevation: 2,
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => RouteSearchScreen(app: app))),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  child: Row(children: [
                    const Icon(Icons.search, color: AppTheme.primary, size: 26),
                    const SizedBox(width: 12),
                    Text(s.t('where_to'),
                        style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textSub)),
                  ]),
                ),
              ),
            ),
          ),
          // Quick chips + current-location button
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                ActionChip(
                  avatar: const Icon(Icons.home,
                      size: 18, color: AppTheme.primary),
                  label: Text(app.savedHomeId == null
                      ? s.t('home_shortcut')
                      : '${s.t('home_shortcut')} · ${placeName(context, app.savedHomeId!)}'),
                  backgroundColor: Colors.white,
                  side: const BorderSide(color: Color(0xFFD7E0EC)),
                  labelStyle: const TextStyle(
                      fontWeight: FontWeight.w700, color: AppTheme.textMain),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30)),
                  onPressed: () =>
                      _pickShortcut(context, isHome: true, app: app),
                ),
                const SizedBox(width: 10),
                ActionChip(
                  avatar: const Icon(Icons.work,
                      size: 18, color: AppTheme.primary),
                  label: Text(app.savedWorkId == null
                      ? s.t('work_shortcut')
                      : '${s.t('work_shortcut')} · ${placeName(context, app.savedWorkId!)}'),
                  backgroundColor: Colors.white,
                  side: const BorderSide(color: Color(0xFFD7E0EC)),
                  labelStyle: const TextStyle(
                      fontWeight: FontWeight.w700, color: AppTheme.textMain),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30)),
                  onPressed: () =>
                      _pickShortcut(context, isHome: false, app: app),
                ),
                const Spacer(),
                FloatingActionButton.small(
                  heroTag: 'loc',
                  backgroundColor: AppTheme.primary,
                  tooltip: s.t('current_location'),
                  onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('${s.t('current_location')}: ${s.t('pl_tahrir')}'))),
                  child: const Icon(Icons.my_location, color: Colors.white),
                ),
              ],
            ),
          ),
          // Map placeholder filling the rest
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: FakeMap(height: 10000, origin: _me),
                  ),
                  Positioned(
                    top: 12,
                    left: 12,
                    right: 12,
                    child: Card(
                      margin: EdgeInsets.zero,
                      child: ListTile(
                        leading: CircleAvatar(
                            backgroundColor:
                                AppTheme.primary.withOpacity(0.1),
                            child: const Icon(Icons.near_me,
                                color: AppTheme.primary)),
                        title: Text(s.t('nearby_lines'),
                            style: const TextStyle(
                                fontWeight: FontWeight.w800, fontSize: 15)),
                        subtitle: Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: [
                            Pill(s.t('mode_metro'),
                                icon: Icons.subway,
                                color: const Color(0xFF1565C0)),
                            Pill('BRT',
                                icon: Icons.airport_shuttle,
                                color: const Color(0xFFEF6C00)),
                            Pill(s.t('mode_bus'),
                                icon: Icons.directions_bus,
                                color: const Color(0xFF6A1B9A)),
                          ],
                        ),
                        dense: true,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
