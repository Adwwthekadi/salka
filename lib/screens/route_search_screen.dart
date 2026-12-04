import 'package:flutter/material.dart';

import '../data/demo_data.dart';
import '../l10n/app_strings.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'route_results_screen.dart';

class RouteSearchScreen extends StatefulWidget {
  final AppState app;
  final String? initialOrigin;
  final String? initialDest;
  const RouteSearchScreen(
      {super.key, required this.app, this.initialOrigin, this.initialDest});

  @override
  State<RouteSearchScreen> createState() => _RouteSearchScreenState();
}

class _RouteSearchScreenState extends State<RouteSearchScreen> {
  String? originId;
  String? destId;
  final Set<String> criteria = {'fastest'};

  static const _criteriaDefs = [
    ('fastest', Icons.bolt),
    ('cheapest', Icons.payments),
    ('least_walking', Icons.directions_walk),
    ('fewest_transfers', Icons.swap_horiz),
  ];

  @override
  void initState() {
    super.initState();
    originId = widget.initialOrigin ?? 'tahrir';
    destId = widget.initialDest;
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);

    Widget field({
      required bool isOrigin,
      required String? valueId,
      required Color dotColor,
    }) {
      return InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _pickPlace(isOrigin: isOrigin),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFD7E0EC)),
          ),
          child: Row(
            children: [
              CircleAvatar(radius: 6, backgroundColor: dotColor),
              const SizedBox(width: 12),
              Expanded(
                child: valueId == null
                    ? Text(
                        isOrigin ? s.t('origin') : s.t('destination'),
                        style: const TextStyle(
                            fontSize: 16.5,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textSub))
                    : Text(placeName(context, valueId),
                        style: const TextStyle(
                            fontSize: 16.5,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textMain)),
              ),
              if (valueId != null)
                IconButton(
                    visualDensity: VisualDensity.compact,
                    onPressed: () =>
                        setState(() => isOrigin ? originId = null : destId = null),
                    icon: const Icon(Icons.close,
                        size: 18, color: AppTheme.textSub)),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(s.t('route_search'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
        children: [
          // Origin / destination with swap
          Stack(
            children: [
              Column(children: [
                field(isOrigin: true, valueId: originId, dotColor: const Color(0xFF2E7D32)),
                const SizedBox(height: 12),
                field(isOrigin: false, valueId: destId, dotColor: const Color(0xFFB71C1C)),
              ]),
              PositionedDirectional(
                top: 44,
                end: 6,
                child: Material(
                  color: AppTheme.primary,
                  shape: const CircleBorder(),
                  elevation: 2,
                  child: IconButton(
                    tooltip: s.t('swap'),
                    onPressed: () => setState(() {
                      final t = originId;
                      originId = destId;
                      destId = t;
                    }),
                    icon: const Icon(Icons.swap_vert, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),

          // Leave now row
          Padding(
            padding: const EdgeInsets.only(top: 16, bottom: 4),
            child: Row(
              children: [
                const Icon(Icons.schedule, color: AppTheme.primary, size: 20),
                const SizedBox(width: 8),
                Text(s.t('leave_now'),
                    style: const TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textMain)),
                const Spacer(),
                Text(_nowLabel(),
                    style: const TextStyle(
                        fontSize: 14, color: AppTheme.textSub)),
              ],
            ),
          ),

          SectionTitle(s.t('criteria')),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (key, icon) in _criteriaDefs)
                CriteriaChip(
                  label: s.t(key),
                  icon: icon,
                  selected: criteria.contains(key),
                  onTap: () => setState(() {
                    criteria.clear();
                    criteria.add(key);
                  }),
                ),
            ],
          ),

          const SizedBox(height: 26),
          FilledButton.icon(
            onPressed: () {
              if (originId == null || destId == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(s.t('choose_place'))));
                return;
              }
              if (originId == destId) {
                ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(s.t('choose_place'))));
                return;
              }
              final routes = DemoData.routesFor(originId!, destId!);
              Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => RouteResultsScreen(
                      app: widget.app,
                      originId: originId!,
                      destId: destId!,
                      routes: routes,
                      criteria: criteria.first)));
            },
            icon: const Icon(Icons.search),
            label: Text(s.t('find_routes')),
          ),
        ],
      ),
    );
  }

  String _nowLabel() {
    final n = TimeOfDay.now();
    final h = n.hourOfPeriod == 0 ? 12 : n.hourOfPeriod;
    return '$h:${n.minute.toString().padLeft(2, '0')} ${n.period == DayPeriod.am ? 'AM' : 'PM'}';
  }

  void _pickPlace({required bool isOrigin}) {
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
                child: Text(isOrigin ? s.t('origin') : s.t('destination'),
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w800)),
              ),
              ListTile(
                leading: const CircleAvatar(
                    backgroundColor: Color(0xFFE3F2FD),
                    child: Icon(Icons.my_location,
                        size: 20, color: AppTheme.primary)),
                title: Text(s.t('my_current_location')),
                onTap: () {
                  Navigator.pop(ctx);
                  setState(() =>
                      isOrigin ? originId = 'tahrir' : destId = 'tahrir');
                },
              ),
              const Divider(height: 1),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final p in DemoData.places)
                      ListTile(
                        leading: const Icon(Icons.place_outlined,
                            color: AppTheme.primary),
                        title: Text(placeName(ctx, p.id)),
                        onTap: () {
                          Navigator.pop(ctx);
                          setState(() =>
                              isOrigin ? originId = p.id : destId = p.id);
                        },
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
