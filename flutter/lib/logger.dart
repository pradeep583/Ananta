import 'dart:async';

import 'haptics.dart';

import 'package:flutter/widgets.dart';

import 'design/design.dart';
import 'domain/exercises.dart';
import 'domain/log_rules.dart';
import 'domain/training.dart';
import 'tokens.dart';
import 'widgets.dart';

class Notice {
  const Notice(this.text, this.undo);
  final String text;
  final VoidCallback undo;
}

typedef NewSet = ({double? kg, int? reps, int? seconds});

/// Weight and reps (or seconds) steppers with one "Add set" button, filled from the last set.
class Logger extends StatefulWidget {
  const Logger({
    super.key,
    required this.exercise,
    required this.last,
    required this.notice,
    required this.onAdd,
    this.start,
    this.weightStep,
    this.action,
    this.onWarmUp,
    this.embedded = false,
  });

  final Exercise exercise;
  final SetRecord? last;
  final Notice? notice;
  final void Function(NewSet set) onAdd;

  /// What the fields begin with, when it is not simply the last set.
  final NewSet? start;

  /// The weight jump for this exercise.
  final double? weightStep;

  /// The main button's words, for example "Done, set 2". The default names the values.
  final String? action;
  final void Function(NewSet set)? onWarmUp;

  /// True in the workout: the card has a rounded top and no warm-up link (that lives behind "More").
  final bool embedded;

  @override
  State<Logger> createState() => _LoggerState();
}

class _LoggerState extends State<Logger> {
  late final List<Field> _fields = widget.exercise.timed ? [Field.seconds] : [Field.weight, Field.reps];
  late final Map<Field, double> _start = {
    Field.weight: widget.start?.kg ?? widget.last?.kg ?? widget.exercise.startKg,
    Field.reps: (widget.start?.reps ?? widget.last?.reps ?? widget.exercise.reps.$1).toDouble(),
    Field.seconds: (widget.start?.seconds ?? widget.last?.seconds ?? 30).toDouble(),
  };
  late final _text = {for (final f in _fields) f: TextEditingController(text: show(_start[f]!))};
  late final _focus = {for (final f in _fields) f: FocusNode()};
  bool _tried = false;

  @override
  void dispose() {
    _repeat?.cancel();
    for (final f in _fields) {
      _text[f]!.dispose();
      _focus[f]!.dispose();
    }
    super.dispose();
  }

  double? _value(Field field) => parseValue(_text[field]?.text ?? '', field);

  bool get _valid => _fields.every((f) => _value(f) != null);

  void _submit([void Function(NewSet set)? to]) {
    setState(() => _tried = true);
    if (!_valid) return;
    FocusScope.of(context).unfocus();
    Haptics.tick();
    (to ?? widget.onAdd)((
      kg: _value(Field.weight),
      reps: _value(Field.reps)?.toInt(),
      seconds: _value(Field.seconds)?.toInt(),
    ));
  }

  /// Holding a stepper keeps it running, so a big jump is still one gesture.
  Timer? _repeat;

  String get _button {
    if (!_valid) return 'Add set';
    if (widget.exercise.timed) return 'Add set · ${show(_value(Field.seconds)!)} s';
    final kg = _value(Field.weight)!;
    return 'Add set · ${kg == 0 ? 'bodyweight' : '${show(kg)} kg'} × ${show(_value(Field.reps)!)}';
  }

  Widget _stepper(Tokens t, Field field) {
    final (title, unit) = switch (field) {
      Field.weight => ('Weight, kg', 'kilograms'),
      Field.reps => ('Reps', 'rep'),
      Field.seconds => ('Hold, seconds', 'seconds'),
    };
    final caption = switch (field) {
      Field.weight => 'kg',
      Field.reps => 'reps',
      Field.seconds => 'seconds',
    };
    final text = _text[field]!, focus = _focus[field]!;
    final invalid = _tried && _value(field) == null;
    final step = field == Field.weight ? widget.weightStep ?? field.step : field.step;
    Widget button(int direction, AkIcon icon, String label) {
      void once() => setState(() => text.text = show(stepValue(text.text, field, direction, _start[field]!, step)));
      return GestureDetector(
        onLongPressStart: (_) => _repeat = Timer.periodic(const Duration(milliseconds: 120), (_) => once()),
        onLongPressEnd: (_) => _repeat?.cancel(),
        onLongPressCancel: () => _repeat?.cancel(),
        child: AkPress(
          label: label,
          onTap: once,
          radius: 28,
          minHeight: Sizes.primary,
          minWidth: Sizes.primary,
          child: DecoratedBox(
            decoration: BoxDecoration(color: t.pressed, shape: BoxShape.circle),
            child: SizedBox.square(
              dimension: Sizes.primary,
              child: Center(child: Ico(icon, size: 24, color: t.ink)),
            ),
          ),
        ),
      );
    }

    return Row(
      children: [
        button(-1, AkIcon.remove, 'Take off ${show(step)} $unit'),
        Expanded(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              focus.requestFocus();
              text.selection = TextSelection(baseOffset: 0, extentOffset: text.text.length);
            },
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: Sizes.primary),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Semantics(
                    label: title,
                    child: EditableText(
                      controller: text,
                      focusNode: focus,
                      textAlign: TextAlign.center,
                      style: Type.title.copyWith(color: t.ink),
                      cursorColor: t.ink,
                      backgroundCursorColor: t.muted,
                      selectionColor: t.pressed,
                      textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.5),
                      keyboardType: TextInputType.numberWithOptions(decimal: field == Field.weight),
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  Text(
                    invalid ? 'Check this number' : caption,
                    style: Type.caption.copyWith(color: invalid ? t.ink : t.muted),
                  ),
                ],
              ),
            ),
          ),
        ),
        button(1, AkIcon.add, 'Add ${show(step)} $unit'),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = Tokens.of(context);
    final wrong = _tried ? _fields.where((f) => _value(f) == null).firstOrNull : null;
    final radius = widget.embedded ? Ak.tokens(context).radiusSheet : 0.0;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(radius)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Space.l, Space.m, Space.l, Space.m),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.notice case final notice?)
              Padding(
                padding: const EdgeInsets.only(bottom: Space.s),
                child: UndoBar(text: notice.text, onUndo: notice.undo),
              ),
            for (final f in _fields)
              Padding(
                padding: const EdgeInsets.only(bottom: Space.s),
                child: _stepper(t, f),
              ),
            if (wrong != null)
              Padding(
                padding: const EdgeInsets.only(bottom: Space.s),
                child: Text(switch (wrong) {
                  Field.weight => 'Enter a weight from 0 to 500 kg.',
                  Field.reps => 'Enter whole reps from 1 to 100.',
                  Field.seconds => 'Enter whole seconds from 1 to 600.',
                }, style: Type.label),
              ),
            AkButton(label: widget.action ?? _button, onPressed: _submit),
            if (widget.onWarmUp case final warmUp? when !widget.embedded)
              Center(
                child: Tap(
                  onTap: () => _submit(warmUp),
                  child: Text(
                    'Log as a warm-up',
                    style: Type.label.copyWith(color: t.ink, decoration: TextDecoration.underline),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
