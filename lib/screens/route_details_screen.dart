import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'live_navigation_screen.dart';
import 'report_issue_screen.dart';
import 'trip_complete_screen.dart';

class RouteDetailsScreen extends StatefulWidget {
  final AppState app;
  final RouteOption route;
  const RouteDetailsScreen({super.key, required this.app, required this.route});

  @override
  State<RouteDetailsScreen> createState() => _RouteDetailsScreenState();
}

class _RouteDetailsScreenState extends State<RouteDetailsScreen> {
  late List<RouteLeg> legs = [...widget.route.legs];

  RouteOption get route => widget.route;

  bool get isFavorite => AppScope.of(context).isFavorite(route);

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final app = AppScope.of(context);
    final totalMin = legs.fold(0, (sum, l) => sum + l.minutes);
    final totalFare = legs.fold<double>(0, (sum, l) => sum + l.fare);
    final paths = legs.where((l) => l.path.isNotEmpty).map((l) => l.path).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(s.t('route_details')),
        actions: [
          IconButton(
            tooltip: isFavorite ? s.t('remove_favorite') : s.t('add_favorite'),
            onPressed: () => app.toggleFavorite(route),
            icon: Icon(isFavorite ? Icons.favorite : Icons.favorite_border,
                color: isFavorite ? Colors.redAccent : Colors.white),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
        children: [
          FakeMap(
            height: 230,
            paths: paths,
            origin: paths.isNotEmpty ? paths.first.first : null,
            destination: paths.isNotEmpty ? paths.last.last : null,
            stops: paths.expand((p) => p.skip(1).take(p.length - 1)).toList(),
          ),
          const SizedBox(height: 14),
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('$totalMin–${(totalMin * 1.2).round()} ${s.isAr ? 'دقيقة' : 'min'}',
                            style: const TextStyle(
                                fontSize: 20, fontWeight: FontWeight.w800)),
                        Text('${s.t('fare')}: ${s.fareEGP(totalFare)}',
                            style: const TextStyle(
                                fontSize: 15,
                                color: AppTheme.textSub,
                                fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                  ReliabilityBadge(route.reliability),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              RatingWidget(rating: route.rating, count: route.ratingsCount),
              const Spacer(),
              if (route.scoutName.isNotEmpty)
                Text('${s.t('submitted_by')}: ${route.scoutName}',
                    style: const TextStyle(
                        fontSize: 13, color: AppTheme.textSub)),
            ],
          ),
          SectionTitle(s.t('steps')),
          ..._stepTiles(context, legs),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _modifySheet,
            icon: const Icon(Icons.edit_note),
            label: Text(s.t('modify_route')),
          ),
          const SizedBox(height: 10),
          FilledButton.icon(
            onPressed: () {
              Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => LiveNavigationScreen(
                      app: app,
                      legs: legs,
                      onArrived: () {
                        app.addTrip(route);
                        Navigator.of(context).push(MaterialPageRoute(
                            builder: (_) =>
                                TripCompleteScreen(app: app, route: route)));
                      })));
            },
            icon: const Icon(Icons.navigation),
            label: Text(s.t('start_navigation')),
          ),
          const SizedBox(height: 10),
          TextButton.icon(
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => ReportIssueScreen(app: app))),
            icon: const Icon(Icons.report_gmailerrorred,
                color: AppTheme.textSub),
            label: Text(s.t('report_issue'),
                style: const TextStyle(color: AppTheme.textSub)),
          ),
        ],
      ),
    );
  }

  List<Widget> _stepTiles(BuildContext context, List<RouteLeg> legs) {
    final s = S.of(context);
    final out = <Widget>[];
    for (var i = 0; i < legs.length; i++) {
      final l = legs[i];
      final isLast = i == legs.length - 1;
      out.add(Card(
        margin: const EdgeInsets.symmetric(vertical: 5),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                    color: l.mode.color.withOpacity(0.14),
                    borderRadius: BorderRadius.circular(12)),
                child: Icon(l.mode.icon, color: l.mode.color, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.isWalk
                          ? '${s.t('mode_walk')} · ${(l.walkMeters).toStringAsFixed(0)} m'
                          : '${legModeName(context, l.mode)} — ${l.lineName}',
                      style: const TextStyle(
                          fontSize: 15.5, fontWeight: FontWeight.w800),
                    ),
                    if (!l.isWalk && l.fromStop.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          '${s.t('ride_from')} ${l.fromStop} → ${s.t('ride_to')} ${l.toStop}'
                          '${l.stopsCount > 0 ? ' · ${s.t('ride_stops_n').replaceAll('{n}', '${l.stopsCount}')}' : ''}',
                          style: const TextStyle(
                              fontSize: 13.5, color: AppTheme.textSub),
                        ),
                      ),
                    if (l.note.isNotEmpty)
                      Text(l.note,
                          style: const TextStyle(
                              fontSize: 13, color: AppTheme.textSub)),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 8,
                      children: [
                        Pill(s.minutes(l.minutes), icon: Icons.schedule),
                        if (l.fare > 0)
                          Pill(s.fareEGP(l.fare), icon: Icons.payments_outlined),
                        if (isLast)
                          Pill(s.t('arrive_at'),
                              color: const Color(0xFFB71C1C),
                              icon: Icons.flag),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ));
    }
    return out;
  }

  void _modifySheet() {
    final s = S.of(context);
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(s.t('modify_route'),
                  style:
                      const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            ),
            for (var i = 0; i < legs.length; i++)
              if (!legs[i].isWalk)
                ListTile(
                  leading: CircleAvatar(
                      backgroundColor: legs[i].mode.color.withOpacity(0.15),
                      child: Icon(legs[i].mode.icon,
                          color: legs[i].mode.color, size: 20)),
                  title: Text(legs[i].lineName.isEmpty
                      ? legModeName(ctx, legs[i].mode)
                      : legs[i].lineName),
                  subtitle: Text('${s.t('replace_mode')} / ${s.t('avoid_mode')}'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.pop(ctx);
                    _replaceLeg(i);
                  },
                ),
            const SizedBox(height: 6),
          ],
        ),
      ),
    );
  }

  void _replaceLeg(int index) {
    final s = S.of(context);
    final original = legs[index];
    final options = TravelMode.values
        .where((m) => m != original.mode && m != TravelMode.walk)
        .toList();

    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text('${s.t('replace_with')} (${original.lineName})',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 17, fontWeight: FontWeight.w800)),
            ),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final m in options)
                  ActionChip(
                    avatar: Icon(m.icon, color: m.color, size: 20),
                    label: Text(legModeName(ctx, m)),
                    onPressed: () {
                      Navigator.pop(ctx);
                      setState(() {
                        legs[index] = RouteLeg(
                          mode: m,
                          lineName:
                              '${legModeName(context, m)} • ${original.fromStop} → ${original.toStop}',
                          fromStop: original.fromStop,
                          toStop: original.toStop,
                          minutes: (original.minutes * 1.15).round(),
                          fare: original.fare + (m == TravelMode.microbus ? 0 : 4),
                          stopsCount: original.stopsCount,
                          path: original.path,
                          note: s.isAr
                              ? 'بديل بعد تعديل الخط'
                              : 'Substitute after route modification',
                        );
                      });
                      ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(s.t('modify_route'))));
                    },
                  ),
                const SizedBox(height: 8),
              ],
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}
