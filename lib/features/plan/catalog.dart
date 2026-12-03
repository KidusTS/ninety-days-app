import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;

/// A skill or activity a user can choose to focus on.
class FocusArea {
  const FocusArea({
    required this.id,
    required this.name,
    required this.category,
    required this.icon,
    required this.slot,
    required this.minutes,
    required this.defaultSessions,
    required this.maxSessions,
    required this.summary,
    required this.phases,
  });

  final String id, name, category, icon, slot, summary;

  /// `morning`, `main` or `secondary`: where in the day it fits best.
  final int minutes, defaultSessions, maxSessions;

  /// Focus items for each of the three months.
  final List<List<String>> phases;

  factory FocusArea.fromJson(Map<String, dynamic> j) => FocusArea(
    id: j['id'] as String,
    name: j['name'] as String,
    category: j['category'] as String,
    icon: j['icon'] as String,
    slot: j['slot'] as String,
    minutes: j['minutes'] as int,
    defaultSessions: j['default_sessions'] as int,
    maxSessions: j['max_sessions'] as int,
    summary: j['summary'] as String,
    phases: [for (final p in j['phases'] as List) List<String>.from(p as List)],
  );
}

class Catalog {
  const Catalog(this.categories, this.areas);

  /// Category id -> display label, in display order.
  final Map<String, String> categories;
  final List<FocusArea> areas;

  FocusArea byId(String id) => areas.firstWhere((a) => a.id == id);

  static Future<Catalog> load() async => Catalog.parse(
    await rootBundle.loadString('assets/catalog/focus_areas.json'),
  );

  factory Catalog.parse(String text) {
    final j = jsonDecode(text) as Map<String, dynamic>;
    return Catalog(Map<String, String>.from(j['categories'] as Map), [
      for (final a in j['areas'] as List)
        FocusArea.fromJson(a as Map<String, dynamic>),
    ]);
  }
}

/// Loaded in main() and overridden.
final catalogProvider = Provider<Catalog>((_) => throw UnimplementedError());
