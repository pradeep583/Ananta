import 'dart:io';

import 'package:drift/native.dart';
import 'package:drift/drift.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:path_provider/path_provider.dart';

import 'data/app_data.dart';
import 'data/database.dart';
import 'design/style_scope.dart';
import 'haptics.dart';
import 'motion.dart';
import 'logo/intro.dart';
import 'measure/device.dart';
import 'screens/routes.dart';
import 'screens/shell.dart';
import 'tokens.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Opening waits until first use, so the first frame is not held back by storage.
  final db = AppDatabase(
    LazyDatabase(() async {
      final folder = await getApplicationSupportDirectory();
      return NativeDatabase.createInBackground(File('${folder.path}/akhada.sqlite'));
    }),
  );
  runApp(AkhadaApp(data: AppData(db)));
  Device.recordColdStart();
}

class AkhadaApp extends StatefulWidget {
  const AkhadaApp({super.key, required this.data, this.intro = true});

  final AppData data;

  /// The animated opening. Off in most tests.
  final bool intro;

  @override
  State<AkhadaApp> createState() => _AkhadaAppState();
}

class _AkhadaAppState extends State<AkhadaApp> {
  // "Today" may have changed while the app was in the background.
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: widget.data.refresh);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Widget _themed(BuildContext context, Widget child) {
    final t = Tokens.of(context);
    final dark = MediaQuery.platformBrightnessOf(context) == Brightness.dark;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: (dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark).copyWith(
        statusBarColor: t.bg,
        systemNavigationBarColor: t.bg,
      ),
      child: DefaultTextStyle(
        style: Type.body.copyWith(color: t.ink),
        child: widget.intro ? Intro(claimFull: widget.data.claimFullIntro, child: child) : child,
      ),
    );
  }

  final _trail = Trail();

  @override
  Widget build(BuildContext context) => WidgetsApp(
    title: 'Akhada',
    color: Tokens.light.accent,
    debugShowCheckedModeBanner: false,
    builder: (context, child) => ListenableBuilder(
      listenable: widget.data,
      // A chosen Light or Dark stands in for the phone's setting, for every screen below.
      builder: (context, _) {
        final media = MediaQuery.of(context);
        Haptics.on = widget.data.haptics;
        final mode = widget.data.motionMode;
        Motion.always = mode == MotionMode.always;
        final brightness = switch (widget.data.theme) {
          ThemeChoice.system => media.platformBrightness,
          ThemeChoice.light => Brightness.light,
          ThemeChoice.dark => Brightness.dark,
        };
        return MediaQuery(
          data: media.copyWith(
            platformBrightness: brightness,
            disableAnimations: switch (mode) {
              MotionMode.off => true,
              MotionMode.always => false,
              MotionMode.phone => media.disableAnimations,
            },
          ),
          child: StyleScope(
            style: widget.data.style,
            accent: widget.data.accent,
            child: Builder(builder: (context) => _themed(context, child!)),
          ),
        );
      },
    ),
    pageRouteBuilder: <T>(RouteSettings settings, WidgetBuilder builder) =>
        PageRouteBuilder<T>(settings: settings, pageBuilder: (context, _, _) => builder(context)),
    navigatorObservers: [_trail],
    onGenerateRoute: (settings) {
      final page = settings.name == '/' ? Shell(data: widget.data) : pageFor(widget.data, settings.name);
      return page == null ? null : pageRoute<void>((_) => page, settings: settings);
    },
  );
}
