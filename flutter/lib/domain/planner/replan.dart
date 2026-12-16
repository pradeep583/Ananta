// Replan after a skipped day. Pure Dart. The wording is neutral: sets are "moved", never "missed".
import 'plan.dart';
import 'targets.dart';

/// The week again with [skippedDays] taken out. Leftover sets merge into the later days under the
/// cap; what does not fit goes to carryToNextWeek. Planned sets plus carry stay equal to the sets
/// that were left before the skip.
WeekPlan replan(PlannerInput input, {required Set<DateTime> skippedDays}) {
  final plan = planWith(input, skippedDays);
  if (plan.days.isEmpty) return WeekPlan(days: plan.days, carryToNextWeek: plan.carryToNextWeek, reason: plan.reason);
  final names = [for (final d in plan.days) shortDay(d.day)].join(', ');
  final carry = plan.carryToNextWeek.isEmpty ? '' : ' The rest waits for next week.';
  return WeekPlan(days: plan.days, carryToNextWeek: plan.carryToNextWeek, reason: 'Moved to $names.$carry');
}
