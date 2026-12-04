import 'package:flutter/material.dart';

import '../data/demo_data.dart';
import '../l10n/app_strings.dart';
import '../models/models.dart';
import '../theme.dart';

/// Localized place name.
String placeName(BuildContext context, String id) {
  final s = S.of(context);
  final p = DemoData.place(id);
  final v = s.t(p.nameKey);
  return v == p.nameKey ? p.fallbackName : v;
}

String legModeName(BuildContext context, TravelMode m) => S.of(context).t(m.key);

/// Small pill chip.
class Pill extends StatelessWidget {
  final String label;
  final Color color;
  final IconData? icon;
  const Pill(this.label, {super.key, this.color = AppTheme.primary, this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.10),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: color.withOpacity(0.45)),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (icon != null) ...[
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
        ],
        Text(label,
            style: TextStyle(
                color: color, fontSize: 12.5, fontWeight: FontWeight.w700)),
      ]),
    );
  }
}

/// Reliability badge (Verified / Unverified / Stale).
class ReliabilityBadge extends StatelessWidget {
  final Reliability r;
  const ReliabilityBadge(this.r, {super.key});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Pill(s.t(r.key), color: r.color, icon: r.icon);
  }
}

/// Mode icon sequence, e.g. 🚶 → 🚇 → 🚐 → 🚶
class ModeSequence extends StatelessWidget {
  final List<TravelMode> modes;
  const ModeSequence(this.modes, {super.key});

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[];
    for (var i = 0; i < modes.length; i++) {
      final m = modes[i];
      children.add(Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: m.color.withOpacity(0.14),
          shape: BoxShape.circle,
        ),
        child: Icon(m.icon, size: 18, color: m.color),
      ));
      if (i != modes.length - 1) {
        children.add(const Padding(
          padding: EdgeInsets.symmetric(horizontal: 2),
          child: Icon(Icons.arrow_forward_ios, size: 10, color: AppTheme.textSub),
        ));
      }
    }
    return Row(mainAxisSize: MainAxisSize.min, children: children);
  }
}

/// Star rating or "New" label.
class RatingWidget extends StatelessWidget {
  final double? rating;
  final int count;
  const RatingWidget({super.key, required this.rating, this.count = 0});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    if (rating == null) return Pill(s.t('new_label'), color: AppTheme.accent, icon: Icons.fiber_new);
    return Row(mainAxisSize: MainAxisSize.min, children: [
      const Icon(Icons.star_rounded, color: Colors.amber, size: 20),
      Text(' ${rating!.toStringAsFixed(1)}',
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
      if (count > 0)
        Text(' ($count)',
            style: const TextStyle(color: AppTheme.textSub, fontSize: 12.5)),
    ]);
  }
}

/// Selectable criteria chip.
class CriteriaChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;
  const CriteriaChip({
    super.key,
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      selected: selected,
      onSelected: (_) => onTap(),
      avatar: Icon(icon,
          size: 18, color: selected ? Colors.white : AppTheme.primary),
      label: Text(label,
          style: TextStyle(
              fontWeight: FontWeight.w600,
              color: selected ? Colors.white : AppTheme.textMain)),
      backgroundColor: Colors.white,
      selectedColor: AppTheme.primary,
      showCheckmark: false,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      side: BorderSide(color: selected ? AppTheme.primary : const Color(0xFFD7E0EC)),
    );
  }
}

/// Placeholder map canvas with drawn polylines & markers.
class FakeMap extends StatelessWidget {
  final List<List<LatLng>> paths;
  final LatLng? center;
  final List<LatLng> stops;
  final LatLng? origin;
  final LatLng? destination;
  final double height;
  const FakeMap({
    super.key,
    this.paths = const [],
    this.center,
    this.stops = const [],
    this.origin,
    this.destination,
    this.height = 220,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: CustomPaint(
          painter: _FakeMapPainter(
            paths: paths,
            stops: stops,
            origin: origin,
            destination: destination,
            note: S.of(context).t('map_placeholder_note'),
            isAr: S.of(context).isAr,
          ),
        ),
      ),
    );
  }
}

class _FakeMapPainter extends CustomPainter {
  final List<List<LatLng>> paths;
  final List<LatLng> stops;
  final LatLng? origin;
  final LatLng? destination;
  final String note;
  final bool isAr;

  _FakeMapPainter({
    required this.paths,
    required this.stops,
    required this.origin,
    required this.destination,
    required this.note,
    required this.isAr,
  });

  // Cairo bounding box roughly used to normalize coordinates
  static const minLat = 29.90, maxLat = 30.20, minLng = 31.15, maxLng = 31.50;

  Offset project(LatLng p, Size size) {
    final x = ((p.lng - minLng) / (maxLng - minLng)) * size.width;
    final y = size.height - ((p.lat - minLat) / (maxLat - minLat)) * size.height;
    return Offset(x.clamp(12, size.width - 12), y.clamp(12, size.height - 12));
  }

  @override
  void paint(Canvas canvas, Size size) {
    // background
    canvas.drawRect(Offset.zero & size,
        Paint()..color = const Color(0xFFE8F0F8));

    // fake water (Nile)
    final nile = Path()
      ..moveTo(size.width * 0.36, 0)
      ..cubicTo(size.width * 0.30, size.height * 0.35,
          size.width * 0.44, size.height * 0.6, size.width * 0.38, size.height);
    canvas.drawPath(
        nile,
        Paint()
          ..color = const Color(0xFFBBD7EE)
          ..strokeWidth = 26
          ..style = PaintingStyle.stroke);

    // fake street grid
    final grid = Paint()
      ..color = Colors.white.withOpacity(0.7)
      ..strokeWidth = 1.2;
    for (var x = 0.0; x < size.width; x += 34) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
    }
    for (var y = 0.0; y < size.height; y += 34) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }

    // route polylines
    for (final path in paths) {
      if (path.length < 2) continue;
      final p = Path();
      final pts = path.map((e) => project(e, size)).toList();
      p.moveTo(pts.first.dx, pts.first.dy);
      for (var i = 1; i < pts.length; i++) {
        p.lineTo(pts[i].dx, pts[i].dy);
      }
      canvas.drawPath(
          p,
          Paint()
            ..color = AppTheme.primary.withOpacity(0.25)
            ..strokeWidth = 10
            ..strokeCap = StrokeCap.round
            ..style = PaintingStyle.stroke);
      canvas.drawPath(
          p,
          Paint()
            ..color = AppTheme.primary
            ..strokeWidth = 4.5
            ..strokeCap = StrokeCap.round
            ..style = PaintingStyle.stroke);
    }

    // intermediate stops
    for (final st in stops) {
      final c = project(st, size);
      canvas.drawCircle(c, 6, Paint()..color = Colors.white);
      canvas.drawCircle(
          c, 6, Paint()..color = AppTheme.primary..style = PaintingStyle.stroke..strokeWidth = 2.5);
    }

    void marker(LatLng? p, Color color, IconData icon) {
      if (p == null) return;
      final c = project(p, size);
      canvas.drawCircle(c, 13, Paint()..color = color);
      canvas.drawCircle(c, 13,
          Paint()..color = Colors.white.withOpacity(0.9)..style = PaintingStyle.stroke..strokeWidth = 2);
      // simple glyph dot
      canvas.drawCircle(c, 4, Paint()..color = Colors.white);
    }

    marker(origin, const Color(0xFF2E7D32), Icons.person_pin_circle);
    marker(destination, const Color(0xFFB71C1C), Icons.place);

    // note text
    final tp = TextPainter(
      text: TextSpan(
        text: note,
        style: const TextStyle(fontSize: 11, color: AppTheme.textSub),
      ),
      textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(size.width - tp.width - 10, size.height - tp.height - 8));
  }

  @override
  bool shouldRepaint(covariant _FakeMapPainter old) => true;
}

/// Section header text.
class SectionTitle extends StatelessWidget {
  final String text;
  const SectionTitle(this.text, {super.key});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
      child: Text(text,
          style: const TextStyle(
              fontSize: 18, fontWeight: FontWeight.w800, color: AppTheme.textMain)),
    );
  }
}
