// Food is counted in portions. There are no calories or body weight anywhere. Pure Dart.

enum Portion {
  protein('Protein', 'About a palm: dal, paneer, eggs, chicken, curd.'),
  vegFruit('Vegetables and fruit', 'About a fist: sabzi, salad, a banana.'),
  carbs('Carbs', 'About a cupped hand: rice, one roti, poha, idli.'),
  water('Water', 'One glass.');

  const Portion(this.label, this.hint);
  final String label, hint;
}

enum FoodStatus { open, enough, notTracking }

const maxPortions = 30;

class FoodDay {
  const FoodDay({this.counts = const {}, this.status = FoodStatus.open});

  final Map<Portion, int> counts;
  final FoodStatus status;

  int of(Portion portion) => counts[portion] ?? 0;

  FoodDay change(Portion portion, int by) =>
      FoodDay(status: status, counts: {...counts, portion: (of(portion) + by).clamp(0, maxPortions)});

  FoodDay withStatus(FoodStatus next) => FoodDay(status: next, counts: counts);
}
