// The pushed pages, by route name.
import 'package:flutter/widgets.dart';

import '../data/app_data.dart';
import '../domain/exercises.dart';
import '../domain/muscle_groups.dart';
import 'akhada_screen.dart';
import 'exercise_screen.dart';
import 'focus_screen.dart';
import 'library_screen.dart';
import 'growth_pages.dart';
import 'muscle_page.dart';
import 'routine_screen.dart';
import 'session_screen.dart';
import 'setup_screen.dart';
import 'week_screen.dart';

/// Null for a name that is not a page.
Widget? pageFor(AppData data, String? name) {
  if (name != null && name.startsWith('/exercise/')) {
    final exercise = Exercise.byId(name.substring(10));
    return exercise == null ? null : ExerciseScreen(data: data, exercise: exercise);
  }
  if (name != null && name.startsWith('/muscle/')) {
    final group = MuscleGroup7.values.asNameMap()[name.substring(8)];
    return group == null ? null : MusclePage(data: data, group: group);
  }
  return switch (name) {
    '/akhada' => AkhadaScreen(data: data),
    '/growth/lifts' => GrowthLiftsPage(data: data),
    '/growth/bests' => GrowthBestsPage(data: data),
    '/growth/hard' => GrowthHardPage(data: data),
    '/growth/calendar' => GrowthCalendarPage(data: data),
    '/week' => WeekScreen(data: data),
    '/focus' => FocusScreen(data: data),
    '/session' => SessionScreen(data: data),
    '/exercises' => const LibraryScreen(),
    '/routine' => RoutineScreen(data: data),
    '/setup' => Builder(
      builder: (context) => ListenableBuilder(
        listenable: data,
        builder: (context, _) => SetupScreen(data: data, onDone: () => Navigator.of(context).pop()),
      ),
    ),
    _ => null,
  };
}
