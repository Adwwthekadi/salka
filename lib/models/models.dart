import 'package:flutter/material.dart';

/// Transport modes supported in Greater Cairo.
enum TravelMode { metro, lrt, brt, bus, microbus, walk }

extension TravelModeX on TravelMode {
  String get key => 'mode_${name}';
  IconData get icon {
    switch (this) {
      case TravelMode.metro:
        return Icons.subway;
      case TravelMode.lrt:
        return Icons.light;
      case TravelMode.brt:
        return Icons.airport_shuttle;
      case TravelMode.bus:
        return Icons.directions_bus;
      case TravelMode.microbus:
        return Icons.mini_bus;
      case TravelMode.walk:
        return Icons.directions_walk;
    }
  }

  Color get color {
    switch (this) {
      case TravelMode.metro:
        return const Color(0xFF1565C0);
      case TravelMode.lrt:
        return const Color(0xFF00897B);
      case TravelMode.brt:
        return const Color(0xFFEF6C00);
      case TravelMode.bus:
        return const Color(0xFF6A1B9A);
      case TravelMode.microbus:
        return const Color(0xFFC62828);
      case TravelMode.walk:
        return const Color(0xFF546E7A);
    }
  }
}

enum Reliability { verified, unverified, stale }

extension ReliabilityX on Reliability {
  String get key => name;
  Color get color {
    switch (this) {
      case Reliability.verified:
        return const Color(0xFF2E7D32);
      case Reliability.unverified:
        return const Color(0xFFF9A825);
      case Reliability.stale:
        return const Color(0xFFB71C1C);
    }
  }

  IconData get icon {
    switch (this) {
      case Reliability.verified:
        return Icons.verified;
      case Reliability.unverified:
        return Icons.help_outline;
      case Reliability.stale:
        return Icons.update;
    }
  }
}

class Place {
  final String id;
  final String nameKey; // localization key like pl_tahrir
  final String fallbackName;
  final LatLng latlng;
  const Place(this.id, this.nameKey, this.fallbackName, this.latlng);
}

class LatLng {
  final double lat;
  final double lng;
  const LatLng(this.lat, this.lng);
}

/// One leg of a journey (walk segment or one vehicle ride).
class RouteLeg {
  final TravelMode mode;
  final String lineName; // e.g. "Metro Line 1"
  final String fromStop;
  final String toStop;
  final int minutes;
  final double fare; // EGP
  final double walkMeters; // walking distance for this leg
  final int stopsCount; // number of stops ridden
  final List<LatLng> path; // polyline points for map drawing
  final String note;
  const RouteLeg({
    required this.mode,
    this.lineName = '',
    this.fromStop = '',
    this.toStop = '',
    required this.minutes,
    this.fare = 0,
    this.walkMeters = 0,
    this.stopsCount = 0,
    this.path = const [],
    this.note = '',
  });

  bool get isWalk => mode == TravelMode.walk;
}

class RouteOption {
  final String id;
  final List<RouteLeg> legs;
  final Reliability reliability;
  final double? rating; // null => New
  final int ratingsCount;
  final String whyKey; // short reason text key fallback via whyText
  final String whyTextEn;
  final String whyTextAr;
  final String originId;
  final String destId;
  final String scoutName;

  const RouteOption({
    required this.id,
    required this.legs,
    required this.reliability,
    this.rating,
    this.ratingsCount = 0,
    this.whyTextEn = '',
    this.whyTextAr = '',
    this.originId = '',
    this.destId = '',
    this.scoutName = '',
  });

  int get totalMinutesLow => legs.fold(0, (s, l) => s + l.minutes);
  int get totalMinutesHigh => (totalMinutesLow * 1.2).round();
  double get totalFare => legs.fold(0.0, (s, l) => s + l.fare);
  double get totalWalkM => legs.fold(0.0, (s, l) => s + l.walkMeters);
  int get transfers {
    final rides = legs.where((l) => !l.isWalk).toList();
    return rides.isEmpty ? 0 : rides.length - 1;
  }

  List<TravelMode> get modes => legs.map((l) => l.mode).toList();
}

enum SubmissionStatus { pending, verified, rejected }

class RouteSubmission {
  final String id;
  final String routeName;
  final TravelMode mode;
  final double fare;
  final String notes;
  final String scoutName;
  final DateTime submittedAt;
  final List<LatLng> stops;
  SubmissionStatus status;
  RouteSubmission({
    required this.id,
    required this.routeName,
    required this.mode,
    required this.fare,
    required this.notes,
    required this.scoutName,
    required this.submittedAt,
    required this.stops,
    this.status = SubmissionStatus.pending,
  });
}

class TripRecord {
  final RouteOption route;
  final DateTime when;
  final int? userRating;
  TripRecord(this.route, this.when, {this.userRating});
}
