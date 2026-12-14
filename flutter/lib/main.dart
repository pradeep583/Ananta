import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'exercise_screen.dart';
import 'measure/device.dart';
import 'tokens.dart';

void main() {
  runApp(const AkhadaApp());
  Device.recordColdStart();
}

class AkhadaApp extends StatelessWidget {
  const AkhadaApp({super.key});

  @override
  Widget build(BuildContext context) => WidgetsApp(
    title: 'Akhada',
    color: Tokens.light.accent,
    debugShowCheckedModeBanner: false,
    pageRouteBuilder: <T>(RouteSettings settings, WidgetBuilder builder) =>
        PageRouteBuilder<T>(settings: settings, pageBuilder: (context, _, _) => builder(context)),
    builder: (context, child) {
      final t = Tokens.of(context);
      final dark = identical(t, Tokens.dark);
      return AnnotatedRegion<SystemUiOverlayStyle>(
        value: (dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark).copyWith(
          statusBarColor: t.bg,
          systemNavigationBarColor: t.bg,
        ),
        child: DefaultTextStyle(
          style: Type.body.copyWith(color: t.ink),
          child: child!,
        ),
      );
    },
    home: const ExerciseScreen(),
  );
}
