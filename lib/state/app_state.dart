import 'package:flutter/material.dart';

import '../data/demo_data.dart';
import '../models/models.dart';

enum UserRole { rider, scout, admin }

UserRole userRoleFromKey(String k) {
  switch (k) {
    case 'scout':
      return UserRole.scout;
    case 'admin':
      return UserRole.admin;
    default:
      return UserRole.rider;
  }
}

class AppState extends ChangeNotifier {
  // ---- Session / user ----
  bool loggedIn = false;
  String userName = 'Sara Ahmed';
  UserRole role = UserRole.rider;
  int points = 120;
  bool onboarded = false;

  // ---- Locale ----
  Locale locale = const Locale('en');
  void setLocale(Locale l) {
    locale = l;
    notifyListeners();
  }

  // ---- Saved places for home chips ----
  String? savedHomeId;
  String? savedWorkId;

  // ---- Favorites & history ----
  final List<RouteOption> favorites = [];
  final List<TripRecord> history = [
    TripRecord(DemoData.routesFor('nasr', 'tahrir').first,
        DateTime.now().subtract(const Duration(days: 1))),
    TripRecord(DemoData.routesFor('maadi', 'ramses')[1],
        DateTime.now().subtract(const Duration(days: 3))),
  ];

  bool isFavorite(RouteOption r) => favorites.any((f) => f.id == r.id);

  void toggleFavorite(RouteOption r) {
    if (isFavorite(r)) {
      favorites.removeWhere((f) => f.id == r.id);
    } else {
      favorites.insert(0, r);
    }
    notifyListeners();
  }

  void addTrip(RouteOption r) {
    history.insert(0, TripRecord(r, DateTime.now()));
    notifyListeners();
  }

  // ---- Submissions (Scout + Admin) ----
  final List<RouteSubmission> submissions = List.of(DemoData.initialSubmissions);

  void addSubmission(RouteSubmission s) {
    submissions.insert(0, s);
    points += 10; // submission reward (placeholder)
    notifyListeners();
  }

  void reviewSubmission(String id, bool approve) {
    final s = submissions.firstWhere((e) => e.id == id);
    s.status = approve ? SubmissionStatus.verified : SubmissionStatus.rejected;
    if (approve && s.scoutName == 'You') points += 25;
    notifyListeners();
  }

  // ---- Level system ----
  String get levelKey {
    if (points >= 500) return 'level_expert';
    if (points >= 250) return 'level_trusted';
    if (role != UserRole.rider || points >= 100) return 'level_scout';
    return 'level_newcomer';
  }

  int get nextLevelPoints {
    if (points < 100) return 100 - points;
    if (points < 250) return 250 - points;
    if (points < 500) return 500 - points;
    return 0;
  }

  List<String> get badgeKeys {
    final b = <String>['badge_first_route'];
    if (submissions.where((s) => s.status == SubmissionStatus.verified).length >= 2) {
      b.add('badge_verified_5');
    }
    if (history.length >= 3) b.add('badge_helper');
    if (points >= 250) b.add('badge_city_master');
    return b;
  }

  void becomeScout() {
    if (role == UserRole.rider) role = UserRole.scout;
    notifyListeners();
  }

  void login(UserRole r) {
    loggedIn = true;
    role = r;
    notifyListeners();
  }

  void logout() {
    loggedIn = false;
    notifyListeners();
  }

  void finishOnboarding() {
    onboarded = true;
    notifyListeners();
  }
}
