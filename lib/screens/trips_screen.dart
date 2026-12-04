import 'package:flutter/material.dart';

import '../data/demo_data.dart';
import '../l10n/app_strings.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/route_card.dart';
import 'route_details_screen.dart';
import 'route_search_screen.dart';

/// Favorites tab.
class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final app = AppScope.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(s.t('favorites'))),
      body: app.favorites.isEmpty
          ? _EmptyState(icon: Icons.favorite_border, text: s.t('favorites_empty'))
          : ListView(
              padding: const EdgeInsets.symmetric(vertical: 10),
              children: [
                for (final r in app.favorites)
                  RouteCard(
                    route: r,
                    onTap: () => Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) =>
                            RouteDetailsScreen(app: app, route: r))),
                  ),
              ],
            ),
    );
  }
}

/// Trips tab — history + scout/admin entries.
class TripsScreen extends StatelessWidget {
  const TripsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final app = AppScope.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(s.t('trip_history'))),
      body: app.history.isEmpty
          ? _EmptyState(icon: Icons.history, text: s.t('history_empty'))
          : ListView(
              padding: const EdgeInsets.symmetric(vertical: 10),
              children: [
                for (final t in app.history) _HistoryTile(record: t),
                // Scout / Admin quick access
                if (app.role != UserRole.rider) ...[
                  SectionTitle(s.t('scout')),
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.add_road, color: AppTheme.primary),
                      title: Text(s.t('add_route'),
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.of(context).push(MaterialPageRoute(
                          builder: (_) => AddRouteScreen(app: app))),
                    ),
                  ),
                  Card(
                    child: ListTile(
                      leading:
                          const Icon(Icons.fact_check, color: AppTheme.primary),
                      title: Text(s.t('my_submissions'),
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text(
                          '${app.submissions.where((x) => x.scoutName == 'You').length} ${s.isAr ? 'طلبات' : 'submissions'}'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.of(context).push(MaterialPageRoute(
                          builder: (_) => MySubmissionsScreen(app: app))),
                    ),
                  ),
                ],
                if (app.role == UserRole.admin) ...[
                  SectionTitle(s.t('admin_review')),
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.admin_panel_settings,
                          color: AppTheme.primary),
                      title: Text(s.t('admin_review'),
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text(
                          '${app.submissions.where((x) => x.status == SubmissionStatus.pending).length} ${s.isAr ? 'بانتظار المراجعة' : 'pending'}'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.of(context).push(MaterialPageRoute(
                          builder: (_) => ReviewQueueScreen(app: app))),
                    ),
                  ),
                ],
              ],
            ),
    );
  }
}

class _HistoryTile extends StatelessWidget {
  final TripRecord record;
  const _HistoryTile({required this.record});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final app = AppScope.of(context);
    final days = DateTime.now().difference(record.when).inDays;
    final when = days <= 0
        ? s.t('today')
        : days == 1
            ? s.t('yesterday')
            : '${record.when.day}/${record.when.month}';

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => RouteDetailsScreen(app: app, route: record.route))),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${placeName(context, record.route.originId)} → ${placeName(context, record.route.destId)}',
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w800),
                    ),
                  ),
                  Text(when,
                      style: const TextStyle(
                          fontSize: 13, color: AppTheme.textSub)),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  ModeSequence(record.route.modes),
                  const Spacer(),
                  Pill('${record.route.totalMinutesLow} min',
                      icon: Icons.schedule),
                  const SizedBox(width: 6),
                  Pill(s.fareEGP(record.route.totalFare),
                      icon: Icons.payments_outlined),
                ],
              ),
              const SizedBox(height: 8),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton.icon(
                  onPressed: () {
                    Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) => RouteSearchScreen(
                            app: app,
                            initialOrigin: record.route.originId,
                            initialDest: record.route.destId)));
                  },
                  icon: const Icon(Icons.refresh, size: 18),
                  label: Text(s.t('re_run'),
                      style: const TextStyle(fontSize: 13.5)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String text;
  const _EmptyState({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 70, color: AppTheme.textSub.withOpacity(0.5)),
            const SizedBox(height: 16),
            Text(text,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 16, color: AppTheme.textSub, height: 1.5)),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────── Scout screens ───────────────────────────

class AddRouteScreen extends StatefulWidget {
  final AppState app;
  const AddRouteScreen({super.key, required this.app});

  @override
  State<AddRouteScreen> createState() => _AddRouteScreenState();
}

class _AddRouteScreenState extends State<AddRouteScreen> {
  bool recording = false;
  final List<LatLng> stops = [];
  TravelMode mode = TravelMode.microbus;
  final _name = TextEditingController();
  final _fare = TextEditingController(text: '8');
  final _notes = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _fare.dispose();
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(s.t('add_route'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // capture method
          SegmentedButton<String>(
            segments: [
              ButtonSegment(
                  value: 'gps',
                  icon: const Icon(Icons.gps_fixed, size: 18),
                  label: Text(s.t('record_gps'),
                      style: const TextStyle(fontSize: 13))),
              ButtonSegment(
                  value: 'stops',
                  icon: const Icon(Icons.map, size: 18),
                  label: Text(s.t('pick_stops'),
                      style: const TextStyle(fontSize: 13))),
            ],
            selected: {recording ? 'gps' : 'stops'},
            onSelectionChanged: (v) => setState(() {
              if (v.first == 'gps') {
                recording = true;
              } else {
                recording = false;
              }
            }),
            style: SegmentedButton.styleFrom(
                selectedBackgroundColor: AppTheme.primary,
                selectedForegroundColor: Colors.white),
          ),
          const SizedBox(height: 14),
          if (recording)
            Card(
              margin: EdgeInsets.zero,
              color: const Color(0xFFFFEBEE),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const Icon(Icons.fiber_manual_record,
                        color: Colors.red, size: 26),
                    const SizedBox(width: 12),
                    Expanded(
                        child: Text(s.t('recording'),
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w800))),
                    FilledButton(
                      style: FilledButton.styleFrom(
                          backgroundColor: Colors.red, minimumSize: const Size(0, 42)),
                      onPressed: () => setState(() => recording = false),
                      child: Text(s.t('stop_recording'),
                          style: const TextStyle(fontSize: 13.5)),
                    ),
                  ],
                ),
              ),
            )
          else
            GestureDetector(
              onTapDown: (d) {
                final box = context.findRenderObject() as RenderBox?;
                if (box == null) return;
                setState(() {
                  stops.add(LatLng(
                      30.15 - d.localPosition.dy / 260 * 0.25,
                      31.15 + d.localPosition.dx / MediaQuery.sizeOf(context).width * 0.35));
                });
              },
              child: Stack(
                children: [
                  FakeMap(
                      height: 240,
                      stops: stops,
                      paths: stops.length > 1 ? [stops] : const []),
                  PositionedDirectional(
                    top: 10,
                    start: 10,
                    child: Pill(s.t('tap_map_add_stops'),
                        color: AppTheme.primary, icon: Icons.touch_app),
                  ),
                  if (stops.isNotEmpty)
                    PositionedDirectional(
                      top: 10,
                      end: 10,
                      child: IconButton(
                        tooltip: s.t('clear_stops'),
                        onPressed: () => setState(stops.clear),
                        icon: const CircleAvatar(
                            backgroundColor: Colors.white,
                            child: Icon(Icons.delete_outline,
                                color: AppTheme.textSub, size: 20)),
                      ),
                    ),
                ],
              ),
            ),
          const SizedBox(height: 16),
          TextField(
            controller: _name,
            decoration: InputDecoration(
                hintText: s.t('route_name'),
                helperText: s.t('route_name_hint')),
          ),
          const SizedBox(height: 14),
          Text(s.t('mode'),
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final m in TravelMode.values)
                if (m != TravelMode.walk)
                  ChoiceChip(
                    selected: mode == m,
                    showCheckmark: false,
                    avatar: Icon(m.icon,
                        size: 18, color: mode == m ? Colors.white : m.color),
                    label: Text(legModeName(context, m)),
                    selectedColor: m.color,
                    labelStyle: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: mode == m ? Colors.white : AppTheme.textMain),
                    onSelected: (_) => setState(() => mode = m),
                  ),
            ],
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _fare,
            keyboardType: TextInputType.number,
            decoration:
                InputDecoration(hintText: s.t('fare_egp'), prefixIcon: const Icon(Icons.payments_outlined, color: AppTheme.textSub)),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _notes,
            maxLines: 3,
            decoration: InputDecoration(
                hintText: s.t('notes'), helperText: s.t('notes_hint')),
          ),
          const SizedBox(height: 10),
          Pill(s.t('earned_points').replaceAll('{p}', '25'),
              icon: Icons.star, color: const Color(0xFF2E7D32)),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: () {
              widget.app.addSubmission(RouteSubmission(
                id: 'u${DateTime.now().millisecondsSinceEpoch}',
                routeName: _name.text.isEmpty
                    ? '${legModeName(context, mode)} · ${stops.length} ${s.isAr ? 'محطات' : 'stops'}'
                    : _name.text,
                mode: mode,
                fare: double.tryParse(_fare.text) ?? 8,
                notes: _notes.text,
                scoutName: 'You',
                submittedAt: DateTime.now(),
                stops: stops.isEmpty
                    ? [DemoData.place('tahrir').latlng, DemoData.place('nasr').latlng]
                    : stops,
              ));
              ScaffoldMessenger.of(context)
                  .showSnackBar(SnackBar(content: Text(s.t('submission_saved'))));
              Navigator.of(context).pop();
            },
            icon: const Icon(Icons.check_circle),
            label: Text(s.t('submit')),
          ),
        ],
      ),
    );
  }
}

class MySubmissionsScreen extends StatelessWidget {
  final AppState app;
  const MySubmissionsScreen({super.key, required this.app});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final mine = app.submissions.where((x) => x.scoutName == 'You').toList();
    return Scaffold(
      appBar: AppBar(title: Text(s.t('my_submissions'))),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppTheme.primary,
        onPressed: () => Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => AddRouteScreen(app: app))),
        icon: const Icon(Icons.add, color: Colors.white),
        label: Text(s.t('add_route'),
            style: const TextStyle(color: Colors.white)),
      ),
      body: mine.isEmpty
          ? Center(
              child: Padding(
              padding: const EdgeInsets.all(40),
              child: Text(s.t('submissions_empty'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16, color: AppTheme.textSub)),
            ))
          : ListView(
              padding: const EdgeInsets.symmetric(vertical: 10),
              children: [for (final sub in mine) _SubmissionCard(sub: sub)],
            ),
    );
  }
}

class _SubmissionCard extends StatelessWidget {
  final RouteSubmission sub;
  const _SubmissionCard({required this.sub});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    late final Pill status;
    switch (sub.status) {
      case SubmissionStatus.pending:
        status = Pill(s.t('status_pending'),
            color: const Color(0xFFF9A825), icon: Icons.hourglass_top);
        break;
      case SubmissionStatus.verified:
        status = Pill(s.t('status_verified'),
            color: const Color(0xFF2E7D32), icon: Icons.verified);
        break;
      case SubmissionStatus.rejected:
        status = Pill(s.t('status_rejected'),
            color: const Color(0xFFB71C1C), icon: Icons.block);
        break;
    }
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                      color: sub.mode.color.withOpacity(0.14),
                      borderRadius: BorderRadius.circular(10)),
                  child: Icon(sub.mode.icon, color: sub.mode.color),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(sub.routeName,
                      style: const TextStyle(
                          fontSize: 15.5, fontWeight: FontWeight.w800)),
                ),
                status,
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                Pill(s.fareEGP(sub.fare), icon: Icons.payments_outlined),
                Pill('${sub.stops.length} ${s.isAr ? 'محطات' : 'stops'}',
                    icon: Icons.location_on_outlined),
                Pill('${sub.submittedAt.day}/${sub.submittedAt.month}',
                    icon: Icons.event),
              ],
            ),
            if (sub.notes.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(sub.notes,
                  style: const TextStyle(
                      fontSize: 13.5, color: AppTheme.textSub)),
            ],
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────── Admin screen ───────────────────────────

class ReviewQueueScreen extends StatelessWidget {
  final AppState app;
  const ReviewQueueScreen({super.key, required this.app});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final pending =
        app.submissions.where((x) => x.status == SubmissionStatus.pending).toList();
    return Scaffold(
      appBar: AppBar(title: Text(s.t('admin_review'))),
      body: pending.isEmpty
          ? Center(
              child: Text(s.t('queue_empty'),
                  style:
                      const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)))
          : ListView(
              padding: const EdgeInsets.symmetric(vertical: 10),
              children: [
                for (final sub in pending)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(sub.mode.icon, color: sub.mode.color),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(sub.routeName,
                                    style: const TextStyle(
                                        fontSize: 15.5,
                                        fontWeight: FontWeight.w800)),
                              ),
                              Pill(s.fareEGP(sub.fare),
                                  icon: Icons.payments_outlined),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text('${s.t('submitted_by')}: ${sub.scoutName}',
                              style: const TextStyle(
                                  fontSize: 13.5, color: AppTheme.textSub)),
                          if (sub.notes.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text(sub.notes,
                                  style: const TextStyle(
                                      fontSize: 13.5,
                                      color: AppTheme.textSub)),
                            ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: FilledButton.icon(
                                  style: FilledButton.styleFrom(
                                      backgroundColor: const Color(0xFF2E7D32),
                                      minimumSize: const Size(0, 46)),
                                  onPressed: () {
                                    app.reviewSubmission(sub.id, true);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(content: Text(s.t('approved_msg'))));
                                  },
                                  icon: const Icon(Icons.check),
                                  label: Text(s.t('approve')),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: OutlinedButton.icon(
                                  style: OutlinedButton.styleFrom(
                                      foregroundColor: const Color(0xFFB71C1C),
                                      side: const BorderSide(
                                          color: Color(0xFFB71C1C), width: 1.4),
                                      minimumSize: const Size(0, 46)),
                                  onPressed: () {
                                    app.reviewSubmission(sub.id, false);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(content: Text(s.t('rejected_msg'))));
                                  },
                                  icon: const Icon(Icons.close),
                                  label: Text(s.t('reject')),
                                ),
                              ),
                            ],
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
