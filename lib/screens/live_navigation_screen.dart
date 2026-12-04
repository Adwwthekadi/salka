import 'dart:async';

import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';

class LiveNavigationScreen extends StatefulWidget {
  final AppState app;
  final List<RouteLeg> legs;
  final VoidCallback onArrived;
  const LiveNavigationScreen(
      {super.key, required this.app, required this.legs, required this.onArrived});

  @override
  State<LiveNavigationScreen> createState() => _LiveNavigationScreenState();
}

class _LiveNavigationScreenState extends State<LiveNavigationScreen> {
  int step = 0;
  bool offRoute = false;
  Timer? _timer;

  RouteLeg get leg => widget.legs[step];

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 8), (t) {
      if (!mounted) return;
      setState(() {
        // simulate occasional drift off route
        if (!offRoute && step < widget.legs.length - 1 && step.isOdd) {
          offRoute = true;
          t.cancel();
        }
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _instruction(BuildContext context) {
    final s = S.of(context);
    final l = leg;
    if (l.isWalk) {
      return s.t('walk_m').replaceAll('{m}', l.walkMeters.toStringAsFixed(0));
    }
    final next = l.toStop.isEmpty ? s.t('destination') : l.toStop;
    return '${s.t('ride_stops_n').replaceAll('{n}', l.stopsCount > 0 ? '${l.stopsCount}' : '—')} · ${s.t('get_off_at')} $next';
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final paths =
        widget.legs.where((l) => l.path.isNotEmpty).map((l) => l.path).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(s.t('live_navigation')),
        actions: [
          IconButton(
              tooltip: s.t('end_trip'),
              onPressed: () {
                Navigator.of(context).pop();
                widget.onArrived();
              },
              icon: const Icon(Icons.flag)),
        ],
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: FakeMap(
              height: 10000,
              paths: paths,
              origin: paths.isNotEmpty ? paths.first.first : null,
              destination: paths.isNotEmpty ? paths.last.last : null,
              stops: paths.expand((p) => p.skip(1)).toList(),
            ),
          ),
          // Next instruction banner
          PositionedDirectional(
            top: 12,
            start: 12,
            end: 12,
            child: Card(
              margin: EdgeInsets.zero,
              color: AppTheme.primary,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(9),
                      decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(12)),
                      child: Icon(leg.mode.icon, color: Colors.white, size: 26),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(s.t('next_stop'),
                              style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white.withOpacity(0.75))),
                          Text(_instruction(context),
                              style: const TextStyle(
                                  fontSize: 16.5,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white)),
                        ],
                      ),
                    ),
                    Text('${step + 1}/${widget.legs.length}',
                        style: const TextStyle(
                            color: Colors.white70,
                            fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
            ),
          ),
          // Off-route alert
          if (offRoute)
            PositionedDirectional(
              top: 110,
              start: 12,
              end: 12,
              child: Card(
                margin: EdgeInsets.zero,
                color: const Color(0xFFFFF3E0),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: const BorderSide(color: Colors.orange, width: 1.6),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      const Icon(Icons.warning_amber_rounded,
                          color: Colors.deepOrange, size: 30),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(s.t('off_route_title'),
                                style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFFBF360C))),
                            Text(s.t('off_route_body'),
                                style: const TextStyle(
                                    fontSize: 13.5, color: AppTheme.textSub)),
                          ],
                        ),
                      ),
                      FilledButton(
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(0, 42),
                          backgroundColor: Colors.deepOrange,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                        ),
                        onPressed: () => setState(() {
                          offRoute = false;
                          _timer ??= Timer.periodic(
                              const Duration(seconds: 8), (_) {});
                        }),
                        child: Text(s.t('reroute'),
                            style: const TextStyle(fontSize: 14)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          // Bottom controls
          PositionedDirectional(
            bottom: 16,
            start: 16,
            end: 16,
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: AppTheme.textSub,
                        side: const BorderSide(color: Color(0xFFD7E0EC))),
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                    icon: const Icon(Icons.close),
                    label: Text(s.t('cancel')),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () {
                      if (step < widget.legs.length - 1) {
                        setState(() => step++);
                      } else {
                        Navigator.of(context).pop();
                        widget.onArrived();
                      }
                    },
                    icon: const Icon(Icons.skip_next),
                    label: Text(step < widget.legs.length - 1
                        ? s.t('then')
                        : s.t('end_trip')),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
