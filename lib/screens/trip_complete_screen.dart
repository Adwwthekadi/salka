import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import 'home_shell.dart';

class TripCompleteScreen extends StatefulWidget {
  final AppState app;
  final RouteOption route;
  const TripCompleteScreen({super.key, required this.app, required this.route});

  @override
  State<TripCompleteScreen> createState() => _TripCompleteScreenState();
}

class _TripCompleteScreenState extends State<TripCompleteScreen> {
  int stars = 0;
  int scoutStars = 0;
  final Set<String> tags = {};

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);

    Widget starRow(int value, ValueChanged<int> onChanged, {Color? color}) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(5, (i) {
          return IconButton(
            onPressed: () => onChanged(i + 1),
            iconSize: 40,
            icon: Icon(
              i < value ? Icons.star_rounded : Icons.star_outline_rounded,
              color: i < value ? (color ?? Colors.amber) : AppTheme.textSub,
            ),
          );
        }),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                    color: const Color(0xFFE8F5E9),
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFF2E7D32), width: 3)),
                child: const Icon(Icons.check,
                    size: 56, color: Color(0xFF2E7D32)),
              ).letCenter(),
              const SizedBox(height: 18),
              Text(s.t('trip_complete'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      color: AppTheme.textMain)),
              const SizedBox(height: 26),
              Card(
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    children: [
                      Text(s.t('rate_route'),
                          style: const TextStyle(
                              fontSize: 17, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 6),
                      starRow(stars, (v) => setState(() => stars = v)),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        alignment: WrapAlignment.center,
                        children: [
                          for (final tag in const [
                            ('tag_time_accurate', Icons.schedule),
                            ('tag_fare_accurate', Icons.payments),
                            ('tag_easy_transfer', Icons.swap_horiz),
                          ])
                            FilterChip(
                              selected: tags.contains(tag.$1),
                              onSelected: (sel) => setState(() {
                                sel ? tags.add(tag.$1) : tags.remove(tag.$1);
                              }),
                              avatar: Icon(tag.$2, size: 16),
                              label: Text(s.t(tag.$1)),
                              selectedColor: AppTheme.primary.withOpacity(0.15),
                              showCheckmark: false,
                              labelStyle: const TextStyle(
                                  fontWeight: FontWeight.w600),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(30)),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              if (widget.route.scoutName.isNotEmpty) ...[
                const SizedBox(height: 14),
                Card(
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      children: [
                        Text('${s.t('rate_scout')} · ${widget.route.scoutName}',
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w800)),
                        Text(s.t('rate_scout_optional'),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                fontSize: 13, color: AppTheme.textSub)),
                        const SizedBox(height: 4),
                        starRow(scoutStars, (v) => setState(() => scoutStars = v),
                            color: AppTheme.accent),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: () {
                  widget.app.points += 5; // placeholder feedback reward
                  ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(s.t('thanks_rating'))));
                  Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(
                          builder: (_) => HomeShell(app: widget.app)),
                      (r) => r is! TripCompleteScreen);
                },
                icon: const Icon(Icons.send),
                label: Text(s.t('submit_rating')),
              ),
              const SizedBox(height: 10),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(s.t('skip_for_now'),
                    style: const TextStyle(color: AppTheme.textSub)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

extension _LetCenter on Widget {
  Widget letCenter() => Align(alignment: Alignment.center, child: this);
}
