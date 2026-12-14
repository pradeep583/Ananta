import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'log_rules.dart';
import 'tokens.dart';
import 'widgets.dart';

class Notice {
  const Notice(this.text, this.undo);
  final String text;
  final VoidCallback undo;
}

class Logger extends StatefulWidget {
  const Logger({super.key, required this.weight, required this.reps, required this.notice, required this.onAdd});

  /// What the fields start with: the last set of this exercise, or the empty bar.
  final double weight;
  final int reps;

  final Notice? notice;
  final void Function(double kg, int reps) onAdd;

  @override
  State<Logger> createState() => _LoggerState();
}

class _LoggerState extends State<Logger> {
  late final _weight = TextEditingController(text: show(widget.weight));
  late final _reps = TextEditingController(text: "${widget.reps}");
  final _weightFocus = FocusNode();
  final _repsFocus = FocusNode();
  bool _tried = false;

  @override
  void dispose() {
    _weight.dispose();
    _reps.dispose();
    _weightFocus.dispose();
    _repsFocus.dispose();
    super.dispose();
  }

  void _submit() {
    final kg = parseValue(_weight.text, Field.weight), reps = parseValue(_reps.text, Field.reps);
    setState(() => _tried = true);
    if (kg == null || reps == null) return;
    FocusScope.of(context).unfocus();
    HapticFeedback.lightImpact();
    widget.onAdd(kg, reps.toInt());
  }

  Widget _stepper(Tokens t, Field field, String title, TextEditingController text, FocusNode focus, double fallback) {
    final unit = field == Field.weight ? 'kilograms' : 'rep';
    final invalid = _tried && parseValue(text.text, field) == null;
    Widget button(int direction, String symbol, String label) => Tap(
      label: label,
      background: t.bg,
      border: Border.all(color: t.control),
      onTap: () => setState(() => text.text = show(stepValue(text.text, field, direction, fallback))),
      child: Text(
        symbol,
        style: Type.numeric.copyWith(color: t.ink),
        textScaler: TextScaler.noScaling,
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(title, style: Type.caption.copyWith(color: t.muted)),
        Row(
          children: [
            button(-1, '−', 'Take off ${show(field.step)} $unit'),
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  focus.requestFocus();
                  text.selection = TextSelection(baseOffset: 0, extentOffset: text.text.length);
                },
                child: Container(
                  constraints: const BoxConstraints(minHeight: Sizes.target),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: invalid ? t.ink : t.control, width: invalid ? 3 : 1),
                    ),
                  ),
                  child: Semantics(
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
                ),
              ),
            ),
            button(1, '+', 'Add ${show(field.step)} $unit'),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = Tokens.of(context);
    final kg = parseValue(_weight.text, Field.weight), reps = parseValue(_reps.text, Field.reps);
    final valid = kg != null && reps != null;
    final weight = _stepper(t, Field.weight, 'Weight, kg', _weight, _weightFocus, 20);
    final count = _stepper(t, Field.reps, 'Reps', _reps, _repsFocus, 8);
    final large = MediaQuery.textScalerOf(context).scale(16) > 20;
    return Container(
      color: t.surface,
      padding: const EdgeInsets.fromLTRB(Space.l, Space.s, Space.l, Space.l),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.notice case final notice?)
            Semantics(
              liveRegion: true,
              child: Row(
                children: [
                  Expanded(child: Text(notice.text, style: Type.body)),
                  Tap(
                    onTap: notice.undo,
                    child: Text(
                      'Undo',
                      style: Type.label.copyWith(color: t.ink, decoration: TextDecoration.underline),
                    ),
                  ),
                ],
              ),
            ),
          if (large) ...[
            weight,
            const SizedBox(height: Space.s),
            count,
          ] else
            Row(
              children: [
                Expanded(child: weight),
                const SizedBox(width: Space.l),
                Expanded(child: count),
              ],
            ),
          if (_tried && !valid)
            Padding(
              padding: const EdgeInsets.only(top: Space.s),
              child: Text(
                kg == null ? 'Enter a weight from 0 to 500 kg.' : 'Enter whole reps from 1 to 100.',
                style: Type.label,
              ),
            ),
          const SizedBox(height: Space.s),
          Tap(
            onTap: _submit,
            background: t.accent,
            minHeight: Sizes.primary,
            child: Padding(
              padding: const EdgeInsets.all(Space.s),
              child: Text(
                valid ? 'Add set · ${show(kg)} kg × ${show(reps)}' : 'Add set',
                textAlign: TextAlign.center,
                style: Type.heading.copyWith(color: t.onAccent),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
