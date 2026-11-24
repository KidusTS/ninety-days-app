import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;

/// Kinds of activity, used for color coding and for choosing which
/// phase content to show. [custom] is any user-chosen focus area, which
/// carries its own [AreaInfo].
enum ActivityKind {
  fullStack,
  manualCoding,
  fundamentals,
  blender,
  drawing,
  workout,
  rest,
  reading,
  social,
  review,
  custom,
}

ActivityKind classifyActivity(String text) {
  final t = text.toLowerCase();
  if (t.contains('full-stack') || t.contains('full stack')) {
    return ActivityKind.fullStack;
  }
  if (t.contains('manual coding') || t.contains('leetcode')) {
    return ActivityKind.manualCoding;
  }
  if (t.contains('fundamentals')) return ActivityKind.fundamentals;
  if (t.contains('blender')) return ActivityKind.blender;
  if (t.contains('drawing')) return ActivityKind.drawing;
  if (t.contains('workout')) return ActivityKind.workout;
  if (t.contains('review')) return ActivityKind.review;
  if (t.contains('reading')) return ActivityKind.reading;
  if (t.contains('social')) return ActivityKind.social;
  return ActivityKind.rest;
}

class RoutineItem {
  const RoutineItem(this.time, this.activity);
  final String time;
  final String activity;
}

/// A user-chosen focus area (only present in generated plans).
class AreaInfo {
  const AreaInfo({
    required this.id,
    required this.name,
    required this.category,
    required this.icon,
  });
  final String id, name, category, icon;
}

class WeekdayPlan {
  const WeekdayPlan(
    this.day,
    this.morning,
    this.main,
    this.secondary, {
    this.morningArea,
    this.mainArea,
    this.secondaryArea,
  });
  final String day, morning, main, secondary;

  /// Focus-area ids for generated plans; null for the original plan.
  final String? morningArea, mainArea, secondaryArea;
}

class Exercise {
  const Exercise(this.name, this.sets, this.reps);
  final String name;
  final int sets;
  final String reps;
}

class PhaseSection {
  const PhaseSection(this.title, this.items);
  final String title;
  final List<String> items;
}

class Phase {
  const Phase({
    required this.month,
    required this.theme,
    required this.startOffset,
    required this.sections,
    this.book = '',
    this.bookAuthor = '',
  });

  final int month;
  final String theme;

  /// Days after the plan's first day on which this phase starts.
  final int startOffset;
  final Map<String, PhaseSection> sections;

  /// Empty when the plan has no reading list.
  final String book, bookAuthor;
}

class Schedule {
  Schedule._(this.raw);
  final Map<String, dynamic> raw;

  static const _asset = '90_day_personal_development_schedule.json';

  static Future<Schedule> load() async {
    final text = await rootBundle.loadString(_asset);
    return Schedule.parse(text);
  }

  factory Schedule.parse(String text) {
    final s = Schedule._(jsonDecode(text) as Map<String, dynamic>);
    s._init();
    return s;
  }

  late final String title, principle;
  late final String? healthNote, readingTarget, socialTarget;
  late final int totalDays;
  late final List<RoutineItem> routine;
  late final List<WeekdayPlan> week; // Monday..Sunday
  late final Map<String, int> weeklyTargets;
  late final List<Phase> phases;
  late final Map<String, List<Exercise>> workouts;
  late final String workoutProgression, workoutRecovery, workoutDuration;
  late final Map<String, dynamic>? nutrition;
  late final List<String> socialActivities;
  late final List<String> rules, successTargets;
  late final List<String> minimumRoutine;

  /// Focus areas by id; empty for the original plan.
  late final Map<String, AreaInfo> areas;

  /// Which optional trackers the plan uses.
  late final bool trackWeight, trackProblems;

  /// True for plans generated from the focus-area catalog.
  bool get isGenerated => areas.isNotEmpty;

  void _init() {
    final plan = raw['plan'] as Map<String, dynamic>;
    title = plan['title'] as String;
    principle = (plan['principle'] ?? '') as String;
    healthNote = raw['health_note'] as String?;
    totalDays =
        int.tryParse(RegExp(r'\d+').firstMatch(title)?.group(0) ?? '') ?? 90;

    areas = {
      for (final e
          in ((raw['areas'] ?? <String, dynamic>{}) as Map<String, dynamic>)
              .entries)
        e.key: AreaInfo(
          id: e.key,
          name: e.value['name'] as String,
          category: e.value['category'] as String,
          icon: (e.value['icon'] ?? 'star') as String,
        ),
    };
    final trackers = raw['trackers'] as List?;
    trackWeight = trackers == null || trackers.contains('weight');
    trackProblems = trackers == null || trackers.contains('problems');

    routine = [
      for (final r in raw['standard_weekday_routine'] as List)
        RoutineItem(r['time'] as String, r['activity'] as String),
    ];
    week = [
      for (final d in raw['weekly_schedule'] as List)
        WeekdayPlan(
          d['day'],
          d['morning'],
          d['main_session'],
          d['secondary'],
          morningArea: d['morning_area'] as String?,
          mainArea: d['main_area'] as String?,
          secondaryArea: d['secondary_area'] as String?,
        ),
    ];

    final wt =
        (raw['weekly_targets'] ?? <String, dynamic>{}) as Map<String, dynamic>;
    weeklyTargets = {
      for (final e in wt.entries)
        if (e.value is int) e.key: e.value as int,
    };
    socialTarget = wt['social_activity_target'] as String?;

    final planStart = DateTime.parse(
      (plan['start_date'] ?? '2000-01-03') as String,
    );
    final books = (raw['reading_habit']?['books'] ?? const []) as List;
    phases = [
      for (final p in raw['phases'] as List)
        _phase(p as Map<String, dynamic>, planStart, books),
    ];

    final wp = raw['workout_plan'] as Map<String, dynamic>?;
    workouts = {
      for (final e
          in ((wp?['sessions'] ?? <String, dynamic>{}) as Map<String, dynamic>)
              .entries)
        e.key: [
          for (final x in e.value as List)
            Exercise(x['exercise'], x['sets'] as int, '${x['reps']}'),
        ],
    };
    workoutProgression = (wp?['progression'] ?? '') as String;
    workoutRecovery = (wp?['recovery'] ?? '') as String;
    workoutDuration = (wp?['session_duration'] ?? '') as String;
    nutrition = raw['nutrition_guidelines'] as Map<String, dynamic>?;
    socialActivities = List<String>.from(
      (raw['social_development']?['activities'] ?? const []) as List,
    );
    rules = List<String>.from(raw['rules'] as List);
    successTargets = List<String>.from(raw['success_targets'] as List);
    readingTarget = raw['reading_habit']?['daily_target'] as String?;

    // The minimum routine is stated inside one of the rules.
    final min = rules.firstWhere(
      (r) => r.toLowerCase().contains('minimum routine'),
      orElse: () => '',
    );
    minimumRoutine = min.isEmpty
        ? const []
        : min
              .split(':')
              .last
              .split(RegExp(r',\s*|\.\s*'))
              .map((e) => e.trim())
              .where((e) => e.isNotEmpty)
              .toList();
  }

  static const _skip = {'month', 'dates', 'theme', 'reading', 'start_offset'};

  Phase _phase(Map<String, dynamic> p, DateTime planStart, List books) {
    final int offset;
    if (p['start_offset'] is int) {
      offset = p['start_offset'] as int;
    } else {
      final startStr = (p['dates'] as String).split(' to ').first;
      offset = DateTime.parse(startStr).difference(planStart).inDays;
    }
    final sections = <String, PhaseSection>{};
    for (final e in p.entries) {
      if (_skip.contains(e.key)) continue;
      final v = e.value;
      final items = <String>[];
      if (v is List) {
        items.addAll(v.map((x) => '$x'));
      } else if (v is Map) {
        for (final f in v.entries) {
          final fv = f.value;
          if (fv is List) {
            items.add('${_label(f.key)}: ${fv.join(', ')}');
          } else if (fv is Map) {
            for (final w in fv.entries) {
              items.add('${_label(w.key)}: ${(w.value as List).join(', ')}');
            }
          } else {
            items.add('${_label(f.key)}: $fv');
          }
        }
      }
      sections[e.key] = PhaseSection(_label(e.key), items);
    }
    Map<String, dynamic>? book;
    for (final b in books) {
      if (b['month'] == p['month']) book = b as Map<String, dynamic>;
    }
    final author = book == null
        ? ''
        : (book['author'] ?? (book['authors'] as List).join(' & ')) as String;
    return Phase(
      month: p['month'] as int,
      theme: p['theme'] as String,
      startOffset: offset,
      sections: sections,
      book: (book?['title'] ?? '') as String,
      bookAuthor: author,
    );
  }

  static String _label(String key) {
    final s = key.replaceAll('_', ' ');
    return s[0].toUpperCase() + s.substring(1);
  }

  Phase phaseForDay(int dayIndex) {
    Phase cur = phases.first;
    for (final p in phases) {
      if (p.startOffset <= dayIndex) cur = p;
    }
    return cur;
  }

  /// Phase section key backing each activity kind in the original plan.
  static const sectionFor = {
    ActivityKind.fullStack: 'full_stack',
    ActivityKind.manualCoding: 'manual_coding',
    ActivityKind.fundamentals: 'software_engineering',
    ActivityKind.blender: 'blender',
    ActivityKind.drawing: 'drawing',
    ActivityKind.workout: 'fitness',
    ActivityKind.social: 'social',
  };
}
