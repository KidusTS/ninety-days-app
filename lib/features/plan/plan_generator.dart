import 'dart:convert';
import 'catalog.dart';

/// One area the user picked, with how many sessions per week.
class AreaChoice {
  const AreaChoice(this.area, this.sessions);
  final FocusArea area;
  final int sessions;
}

/// Weekly slot capacity: 7 days x 3 slots (morning, main, secondary).
const weeklyCapacity = 21;

const _days = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

/// Where an area goes when its preferred slot is taken.
const _fallbacks = {
  'morning': ['morning', 'secondary', 'main'],
  'main': ['main', 'secondary', 'morning'],
  'secondary': ['secondary', 'main', 'morning'],
};

class WeekGrid {
  WeekGrid() : cells = List.generate(7, (_) => <String, String?>{});

  /// cells[day][slot] = area id.
  final List<Map<String, String?>> cells;

  bool free(int day, String slot) => cells[day][slot] == null;
  bool hasArea(int day, String id) => cells[day].values.contains(id);
}

/// Spreads each area's sessions evenly across the week, packing busiest
/// areas first and falling back to nearby days or other slots on clashes.
/// Returns the grid and how many sessions could not be placed.
(WeekGrid, int) layoutWeek(List<AreaChoice> choices) {
  final grid = WeekGrid();
  var unplaced = 0;
  final sorted = [...choices]..sort((a, b) => b.sessions - a.sessions);

  for (var ci = 0; ci < sorted.length; ci++) {
    final c = sorted[ci];
    final n = c.sessions.clamp(1, 7);
    for (var k = 0; k < n; k++) {
      // Ideal day, staggered per area so areas do not all pile on Monday.
      final ideal = ((k * 7 / n).round() + ci) % 7;
      if (!_place(grid, c.area, ideal)) unplaced++;
    }
  }
  return (grid, unplaced);
}

bool _place(WeekGrid g, FocusArea a, int ideal) {
  // Nearest days first: 0, +1, -1, +2, -2, ...
  final order = <int>[0];
  for (var d = 1; d <= 3; d++) {
    order
      ..add(d)
      ..add(-d);
  }
  // Pass 1: preferred slot on the nearest free day.
  for (final off in order) {
    final day = (ideal + off) % 7;
    if (g.hasArea(day, a.id)) continue;
    if (g.free(day, a.slot)) {
      g.cells[day][a.slot] = a.id;
      return true;
    }
  }
  // Pass 2: any slot, in fallback order.
  for (final off in order) {
    final day = (ideal + off) % 7;
    if (g.hasArea(day, a.id)) continue;
    for (final s in _fallbacks[a.slot]!) {
      if (g.free(day, s)) {
        g.cells[day][s] = a.id;
        return true;
      }
    }
  }
  return false;
}

class GeneratedPlan {
  const GeneratedPlan(this.json, this.unplaced);
  final String json;
  final int unplaced;
}

const _themes = [
  'Build foundations',
  'Build competence',
  'Finish and consolidate',
];

/// Builds a schedule document in the same shape as the bundled original plan,
/// so every screen can read it unchanged.
GeneratedPlan generatePlan(List<AreaChoice> choices, {String? name}) {
  final (grid, unplaced) = layoutWeek(choices);
  final byId = {for (final c in choices) c.area.id: c};

  String label(String? id) =>
      id == null ? 'Rest / free time' : byId[id]!.area.name;

  final week = [
    for (var d = 0; d < 7; d++)
      {
        'day': _days[d],
        'morning': label(grid.cells[d]['morning']),
        'main_session': label(grid.cells[d]['main']),
        'secondary': label(grid.cells[d]['secondary']),
        if (grid.cells[d]['morning'] != null)
          'morning_area': grid.cells[d]['morning'],
        if (grid.cells[d]['main'] != null) 'main_area': grid.cells[d]['main'],
        if (grid.cells[d]['secondary'] != null)
          'secondary_area': grid.cells[d]['secondary'],
      },
  ];

  final phases = [
    for (var i = 0; i < 3; i++)
      {
        'month': i + 1,
        'theme': _themes[i],
        'start_offset': i * 28,
        for (final c in choices) c.area.id: c.area.phases[i],
      },
  ];

  final ids = choices.map((c) => c.area.id).toSet();
  final doc = <String, dynamic>{
    'plan': {
      'title': name == null || name.isEmpty ? 'My 90-Day Plan' : name,
      'principle':
          'Consistency beats intensity. Show up for the few things that matter most.',
    },
    'areas': {
      for (final c in choices)
        c.area.id: {
          'name': c.area.name,
          'category': c.area.category,
          'icon': c.area.icon,
        },
    },
    'trackers': [
      if (ids.contains('strength')) 'weight',
      if (ids.contains('programming')) 'problems',
    ],
    'standard_weekday_routine': const [
      {'time': '06:30', 'activity': 'Wake up, wash up and hydrate'},
      {
        'time': '06:45-07:30',
        'activity': 'Workout or morning activity on scheduled days',
      },
      {'time': '07:30-08:30', 'activity': 'Breakfast and preparation'},
      {'time': '09:00-17:00', 'activity': 'Work or study'},
      {'time': '17:00-18:00', 'activity': 'Commute, decompress and rest'},
      {'time': '18:00-19:00', 'activity': 'Dinner and personal time'},
      {'time': '19:00-20:30', 'activity': 'Main learning or project session'},
      {'time': '20:30-21:00', 'activity': 'Secondary activity or free time'},
      {
        'time': '21:00-21:30',
        'activity': 'Reading, drawing or preparation for tomorrow',
      },
      {'time': '22:30', 'activity': 'Sleep'},
    ],
    'weekly_schedule': week,
    'phases': phases,
    'rules': const [
      'Work on a small number of focus areas at a time.',
      'Aim for 70-80% consistency rather than perfection.',
      "Do not double the next day's workload to make up for missed sessions.",
      'On difficult days, use a minimum routine: 10 minutes of focused practice, 10 minutes of movement or something creative if energy allows, eat properly and prioritize sleep.',
      'Review your week once: what worked and what to adjust.',
    ],
    'success_targets': [
      for (final c in choices)
        'About ${(c.sessions * 90 / 7).round()} ${c.area.name} sessions',
      'A sustainable weekly routine',
    ],
  };
  return GeneratedPlan(jsonEncode(doc), unplaced);
}
