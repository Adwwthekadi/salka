import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/route_card.dart';
import 'route_details_screen.dart';

class RouteResultsScreen extends StatelessWidget {
  final AppState app;
  final String originId;
  final String destId;
  final List<RouteOption> routes;
  final String criteria;

  const RouteResultsScreen({
    super.key,
    required this.app,
    required this.originId,
    required this.destId,
    required this.routes,
    required this.criteria,
  });

  List<RouteOption> get sorted {
    final list = [...routes];
    switch (criteria) {
      case 'cheapest':
        list.sort((a, b) => a.totalFare.compareTo(b.totalFare));
        break;
      case 'least_walking':
        list.sort((a, b) => a.totalWalkM.compareTo(b.totalWalkM));
        break;
      case 'fewest_transfers':
        list.sort((a, b) => a.transfers.compareTo(b.transfers));
        break;
      default:
        list.sort((a, b) => a.totalMinutesLow.compareTo(b.totalMinutesLow));
    }
    return list.take(4).toList();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final rs = sorted;

    return Scaffold(
      appBar: AppBar(
        title: Text('${placeName(context, originId)} → ${placeName(context, destId)}',
            style: const TextStyle(fontSize: 17)),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
            child: Row(
              children: [
                Icon(_criteriaIcon(), size: 20, color: AppTheme.primary),
                const SizedBox(width: 8),
                Text(s.t(criteria),
                    style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.primary)),
                const SizedBox(width: 10),
                Text(s.t('routes_found').replaceAll('{n}', '${rs.length}'),
                    style: const TextStyle(
                        fontSize: 15, color: AppTheme.textSub)),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(bottom: 20),
              children: [
                for (final r in rs)
                  RouteCard(
                    route: r,
                    onTap: () => Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) =>
                            RouteDetailsScreen(app: app, route: r))),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  IconData _criteriaIcon() {
    switch (criteria) {
      case 'cheapest':
        return Icons.payments;
      case 'least_walking':
        return Icons.directions_walk;
      case 'fewest_transfers':
        return Icons.swap_horiz;
      default:
        return Icons.bolt;
    }
  }
}
