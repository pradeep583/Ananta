// Meal ideas, counted in portions. Pure Dart. No calories, no grams, nothing called good or bad.
// The pairings need a dietitian's review before release.
import 'food.dart';
import 'profile.dart';

enum Meal {
  breakfast('breakfast'),
  lunch('lunch'),
  snack('a snack'),
  dinner('dinner');

  const Meal(this.label);
  final String label;

  static Meal at(int hour) => hour < 11 ? breakfast : (hour < 15 ? lunch : (hour < 19 ? snack : dinner));
}

class Idea {
  const Idea(this.name, this.meals, this.diet, {this.protein = 0, this.plants = 0, this.carbs = 0});

  final String name;
  final Set<Meal> meals;

  /// The narrowest diet that includes it: a veg idea suits everyone.
  final Diet diet;
  final int protein, plants, carbs;

  bool suits(Diet other) => diet.index <= other.index;

  Map<Portion, int> get portions => {
    if (protein > 0) Portion.protein: protein,
    if (plants > 0) Portion.vegFruit: plants,
    if (carbs > 0) Portion.carbs: carbs,
  };
}

const _b = {Meal.breakfast}, _l = {Meal.lunch}, _s = {Meal.snack}, _d = {Meal.dinner};
const _ld = {Meal.lunch, Meal.dinner}, _bs = {Meal.breakfast, Meal.snack};
const _v = Diet.veg, _e = Diet.egg, _n = Diet.nonVeg;

const ideas = <Idea>[
  Idea('Idli, sambar, coconut chutney', _b, _v, protein: 1, plants: 1, carbs: 1),
  Idea('Moong dal chilla, mint chutney', _b, _v, protein: 1, plants: 1),
  Idea('Poha with peanuts and peas', _b, _v, protein: 1, plants: 1, carbs: 1),
  Idea('Curd, banana, soaked chana', _bs, _v, protein: 1, plants: 1),
  Idea('Besan cheela, tomato, curd', _b, _v, protein: 2, plants: 1),
  Idea('Ragi porridge with milk and nuts', _b, _v, protein: 1, carbs: 1),
  Idea('Egg omelette, toast, tomato', _b, _e, protein: 1, plants: 1, carbs: 1),
  Idea('Boiled eggs and fruit', _bs, _e, protein: 1, plants: 1),
  Idea('Rajma, rice, onion salad', _l, _v, protein: 1, plants: 1, carbs: 1),
  Idea('Sambar rice, beans poriyal, curd', _l, _v, protein: 1, plants: 1, carbs: 1),
  Idea('Chole, 2 roti, cucumber', _ld, _v, protein: 1, plants: 1, carbs: 2),
  Idea('Soya pulao with raita', _l, _v, protein: 2, plants: 1, carbs: 1),
  Idea('Egg curry, rice, salad', _ld, _e, protein: 2, plants: 1, carbs: 1),
  Idea('Chicken curry, roti, salad', _ld, _n, protein: 2, plants: 1, carbs: 1),
  Idea('Fish curry, rice, greens', _ld, _n, protein: 2, plants: 1, carbs: 1),
  Idea('Roasted chana and an apple', _s, _v, protein: 1, plants: 1),
  Idea('Sprout chaat with lemon', _s, _v, protein: 1, plants: 1),
  Idea('Buttermilk and peanuts', _s, _v, protein: 1),
  Idea('Paneer cubes with cucumber', _s, _v, protein: 1, plants: 1),
  Idea('Egg bhurji on toast', _s, _e, protein: 1, carbs: 1),
  Idea('Chicken tikka and onion rings', _s, _n, protein: 2, plants: 1),
  Idea('Dal, 1 roti, bhindi sabzi', _d, _v, protein: 1, plants: 1, carbs: 1),
  Idea('Curd rice, cucumber salad', _d, _v, protein: 1, plants: 1, carbs: 1),
  Idea('Paneer bhurji, 2 roti', _d, _v, protein: 2, carbs: 2),
  Idea('Vegetable khichdi with curd', _d, _v, protein: 1, plants: 1, carbs: 1),
  Idea('Tofu and mixed vegetable stir fry', _d, _v, protein: 2, plants: 2),
  Idea('Grilled fish, vegetables, a little rice', {..._d}, _n, protein: 2, plants: 2, carbs: 1),
];

/// Up to [count] ideas for this meal and diet. [page] steps through the rest.
List<Idea> ideasFor(Meal meal, Diet diet, {int page = 0, int count = 3}) {
  final all = [
    for (final i in ideas)
      if (i.meals.contains(meal) && i.suits(diet)) i,
  ];
  if (all.length <= count) return all;
  return [for (var k = 0; k < count; k++) all[(page * count + k) % all.length]];
}

/// [day] with an idea's portions added, up to the most that can be counted.
FoodDay addIdea(FoodDay day, Idea idea) {
  var next = day;
  for (final e in idea.portions.entries) {
    next = next.change(e.key, e.value);
  }
  return next;
}
