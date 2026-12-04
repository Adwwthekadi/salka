import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../models/models.dart';
import '../theme.dart';
import 'common.dart';

/// Route result card used on the results screen.
class RouteCard extends StatelessWidget {
  final RouteOption route;
  final VoidCallback onTap;
  const RouteCard({super.key, required this.route, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final low = route.totalMinutesLow;
    final high = route.totalMinutesHigh;
    final walkKm = (route.totalWalkM / 1000);
    final t = route.transfers;
    final why = s.isAr ? route.whyTextAr : route.whyTextEn;

    String transfersLabel() {
      if (t == 0) return s.t('no_transfers');
      if (t == 1) return s.t('transfer_1');
      return s.t('transfers_n').replaceAll('{n}', '$t');
    }

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text('$low–$high ${s.isAr ? 'دقيقة' : 'min'}',
                      style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.textMain)),
                  const SizedBox(width: 10),
                  Text(s.fareEGP(route.totalFare),
                      style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.primary)),
                  const Spacer(),
                  ReliabilityBadge(route.reliability),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  ModeSequence(route.modes),
                  const Spacer(),
                  RatingWidget(rating: route.rating, count: route.ratingsCount),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  Pill('${walkKm.toStringAsFixed(1)} km',
                      icon: Icons.directions_walk, color: const Color(0xFF546E7A)),
                  Pill(transfersLabel(),
                      icon: Icons.swap_horiz, color: AppTheme.primaryLight),
                ],
              ),
              if (why.isNotEmpty) ...[
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEDF3FB),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.lightbulb_outline,
                          size: 18, color: AppTheme.primary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(why,
                            style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.textMain)),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
