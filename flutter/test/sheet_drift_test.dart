// A bottom sheet must not move or dim the page behind it (v21 step 1).
import 'package:ananta/screens/week_screen.dart';
import 'package:flutter_test/flutter_test.dart';

import 'week_test.dart' as w;

void main() {
  for (final (name, scale) in [('100% text', 1.0)]) {
    testWidgets('Adjust sheet leaves the page behind in place: $name', (tester) async {
      await w.openWeek(tester, textScale: scale);
      final title = find
          .descendant(of: find.byType(WeekScreen), matching: find.text('This week', skipOffstage: false))
          .first;
      final before = tester.getTopLeft(title);
      final sizeBefore = tester.getSize(title);
      await tester.tap(find.text('Adjust').first, warnIfMissed: false);
      await w.settle(tester);
      await tester.pump(const Duration(milliseconds: 600));
      expect(tester.getTopLeft(title).dx, before.dx, reason: 'page behind moved sideways');
      expect(tester.getSize(title), sizeBefore);
    });
  }
}
