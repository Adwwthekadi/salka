import '../models/models.dart';

/// Placeholder data for Greater Cairo network.
class DemoData {
  static const places = <Place>[
    Place('tahrir', 'pl_tahrir', 'Tahrir Square', LatLng(30.0444, 31.2357)),
    Place('ramses', 'pl_ramses', 'Ramses Station', LatLng(30.0659, 31.2407)),
    Place('nasr', 'pl_nasr', 'Nasr City', LatLng(30.0667, 31.3333)),
    Place('maadi', 'pl_maadi', 'Maadi', LatLng(29.9740, 31.2560)),
    Place('giza', 'pl_giza', 'Giza', LatLng(30.0131, 31.2089)),
    Place('heliopolis', 'pl_heliopolis', 'Heliopolis', LatLng(30.0985, 31.3270)),
    Place('october', 'pl_october', '6 October City', LatLng(29.9667, 30.9167)),
    Place('cairoair', 'pl_cairoair', 'Cairo Airport', LatLng(30.1219, 31.4056)),
    Place('newcairo', 'pl_newcapital', 'New Cairo', LatLng(30.0271, 31.4461)),
    Place('elmarg', 'pl_elmarg', 'El Marg', LatLng(30.1520, 31.3440)),
    Place('dokki', 'pl_dokki', 'Dokki', LatLng(30.0400, 31.2100)),
    Place('capital', 'pl_shorouk', 'New Capital', LatLng(30.5000, 31.7500)),
  ];

  static Place place(String id) =>
      places.firstWhere((p) => p.id == id, orElse: () => places.first);

  static String _line(String id) => place(id).fallbackName;

  static List<RouteLeg> _w(int m, [int meters = 350]) => [
        RouteLeg(
            mode: TravelMode.walk,
            minutes: m,
            walkMeters: meters.toDouble(),
            path: const []),
      ];

  /// Generates 2–4 route options between two places (deterministic demo data).
  static List<RouteOption> routesFor(String originId, String destId) {
    final o = _line(originId);
    final d = _line(destId);

    final all = <RouteOption>[
      // A: Metro-based, verified, fast
      RouteOption(
        id: '${originId}_$destId' '_a',
        reliability: Reliability.verified,
        rating: 4.5,
        ratingsCount: 128,
        originId: originId,
        destId: destId,
        scoutName: 'Omar K.',
        whyTextEn: 'Fastest option — direct metro line, minimal waiting.',
        whyTextAr: 'الأسرع — مترو مباشر بدون انتظار طويل.',
        legs: [
          ..._w(4, 300),
          RouteLeg(
              mode: TravelMode.metro,
              lineName: 'Metro Line 1',
              fromStop: o,
              toStop: d,
              minutes: 18,
              fare: 8,
              stopsCount: 6,
              path: _path(originId, destId)),
          ..._w(3, 250),
        ],
      ),
      // B: Cheapest — bus + microbus
      RouteOption(
        id: '${originId}_$destId' '_b',
        reliability: Reliability.unverified,
        rating: 3.8,
        ratingsCount: 41,
        originId: originId,
        destId: destId,
        scoutName: 'Yara M.',
        whyTextEn: 'Cheapest fare — one transfer, frequent buses.',
        whyTextAr: 'أرخص سعر — تحويل واحد والأوتوبيسات كتير.',
        legs: [
          ..._w(6, 500),
          RouteLeg(
              mode: TravelMode.bus,
              lineName: 'Bus 333',
              fromStop: o,
              toStop: 'Midway',
              minutes: 26,
              fare: 6,
              stopsCount: 9,
              path: _path(originId, 'dokki')),
          RouteLeg(
              mode: TravelMode.microbus,
              lineName: 'Microbus $o ⇄ $d',
              fromStop: 'Midway',
              toStop: d,
              minutes: 17,
              fare: 7,
              stopsCount: 5,
              path: _path('dokki', destId)),
          ..._w(2, 150),
        ],
      ),
      // C: Least walking — LRT/BRT combo
      RouteOption(
        id: '${originId}_$destId' '_c',
        reliability: Reliability.stale,
        rating: 4.1,
        ratingsCount: 77,
        originId: originId,
        destId: destId,
        scoutName: 'Ahmed S.',
        whyTextEn: 'Least walking — drops you right at your door.',
        whyTextAr: 'أقل مشي — هينزّلك قدام الوجهة بالظبط.',
        legs: [
          ..._w(2, 120),
          RouteLeg(
              mode: TravelMode.lrt,
              lineName: 'LRT East',
              fromStop: o,
              toStop: 'Connector',
              minutes: 21,
              fare: 12,
              stopsCount: 7,
              path: _path(originId, 'nasr')),
          RouteLeg(
              mode: TravelMode.brt,
              lineName: 'BRT Stage 3',
              fromStop: 'Connector',
              toStop: d,
              minutes: 16,
              fare: 10,
              stopsCount: 4,
              path: _path('nasr', destId)),
        ],
      ),
      // D: Fewest transfers — direct microbus (new, unrated)
      RouteOption(
        id: '${originId}_$destId' '_d',
        reliability: Reliability.unverified,
        rating: null,
        ratingsCount: 0,
        originId: originId,
        destId: destId,
        scoutName: 'Nour A.',
        whyTextEn: 'No transfers — direct microbus, seats-first policy.',
        whyTextAr: 'بدون تحويلات — ميكروباص مباشر بمقاعد ثابتة.',
        legs: [
          ..._w(3, 220),
          RouteLeg(
              mode: TravelMode.microbus,
              lineName: 'Direct: $o ⇄ $d',
              fromStop: o,
              toStop: d,
              minutes: 34,
              fare: 12,
              stopsCount: 0,
              path: _path(originId, destId)),
        ],
      ),
    ];
    return all;
  }

  static List<LatLng> _path(String a, String b) {
    final pa = place(a).latlng;
    final pb = place(b).latlng;
    // gentle curve via midpoint offset
    final mid = LatLng((pa.lat + pb.lat) / 2 + 0.012, (pa.lng + pb.lng) / 2 - 0.008);
    return [pa, mid, pb];
  }

  static final initialSubmissions = <RouteSubmission>[
    RouteSubmission(
      id: 'sub1',
      routeName: 'Microbus: Nasr City ⇄ Ramses',
      mode: TravelMode.microbus,
      fare: 9,
      notes: 'Every 10 min from Abbas El Akkad corner, mornings only crowded.',
      scoutName: 'You',
      submittedAt: DateTime.now().subtract(const Duration(days: 1)),
      stops: [place('nasr').latlng, place('ramses').latlng],
      status: SubmissionStatus.pending,
    ),
    RouteSubmission(
      id: 'sub2',
      routeName: 'Bus 801: Maadi ⇄ New Cairo',
      mode: TravelMode.bus,
      fare: 10,
      notes: 'Road 9 bridge stop moved ~100 m north since last month.',
      scoutName: 'Yara M.',
      submittedAt: DateTime.now().subtract(const Duration(days: 2)),
      stops: [place('maadi').latlng, place('newcairo').latlng],
      status: SubmissionStatus.pending,
    ),
    RouteSubmission(
      id: 'sub3',
      routeName: 'LRT Extension: Capital ⇄ Badr',
      mode: TravelMode.lrt,
      fare: 15,
      notes: 'New stage open, trains every 8 min.',
      scoutName: 'Omar K.',
      submittedAt: DateTime.now().subtract(const Duration(days: 5)),
      stops: [place('capital').latlng, place('nasr').latlng],
      status: SubmissionStatus.verified,
    ),
    RouteSubmission(
      id: 'sub4',
      routeName: 'Microbus: Giza ⇄ Dokki shortcut',
      mode: TravelMode.microbus,
      fare: 6,
      notes: 'Unofficial route, driver refused fixed fare.',
      scoutName: 'Khaled F.',
      submittedAt: DateTime.now().subtract(const Duration(days: 7)),
      stops: [place('giza').latlng, place('dokki').latlng],
      status: SubmissionStatus.rejected,
    ),
  ];
}
