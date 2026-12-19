import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../format.dart';

/// A form row showing [label] above [value]. Tapping it calls [onTap], which
/// opens wheels to change the value: no keyboard.
class PickerField extends StatelessWidget {
  const PickerField({
    super.key,
    required this.label,
    required this.value,
    required this.onTap,
    this.helperText,
  });

  /// Keys the text showing the current value.
  static const valueKey = Key('picked-value');

  final String label;
  final String value;
  final VoidCallback onTap;
  final String? helperText;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: onTap,
        child: InputDecorator(
          decoration: InputDecoration(
            labelText: label,
            helperText: helperText,
            suffixIcon: const Icon(Icons.unfold_more),
          ),
          child: Text(
            value,
            key: valueKey,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
      ),
    );
  }
}

/// A duration picked as minutes and seconds, in 5-second steps from
/// [minSeconds] to [maxSeconds].
class SecondsField extends StatelessWidget {
  const SecondsField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.helperText,
  });

  static const minSeconds = 5;
  static const maxSeconds = 10 * 60;
  static const step = 5;

  final String label;
  final Duration value;
  final ValueChanged<Duration> onChanged;
  final String? helperText;

  @override
  Widget build(BuildContext context) {
    return PickerField(
      label: label,
      value: formatMinutesSeconds(value.inSeconds),
      helperText: helperText,
      onTap: () async {
        final picked = await _showWheelSheet<Duration>(
          context,
          _MinutesSecondsSheet(label: label, initial: value),
        );
        if (picked != null) onChanged(picked);
      },
    );
  }
}

/// A whole number picked from 1 to [max], shown with [unit] when given. With
/// a [noneLabel], the wheel starts with that choice, which picks null.
class CountField extends StatelessWidget {
  const CountField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.max = 99,
    this.unit,
    this.noneLabel,
    this.helperText,
  });

  final String label;
  final int? value;
  final ValueChanged<int?> onChanged;
  final int max;
  final String? unit;
  final String? noneLabel;
  final String? helperText;

  @override
  Widget build(BuildContext context) {
    final count = value;
    return PickerField(
      label: label,
      value: switch (count) {
        null => noneLabel ?? '',
        _ when unit != null => '$count $unit',
        _ => '$count',
      },
      helperText: helperText,
      onTap: () async {
        final picked = await _showWheelSheet<_Picked<int?>>(
          context,
          _CountSheet(
            label: label,
            initial: count,
            max: max,
            unit: unit,
            noneLabel: noneLabel,
          ),
        );
        if (picked != null) onChanged(picked.value);
      },
    );
  }
}

/// One scrolling wheel of [items]; the one in the middle is selected.
class Wheel extends StatelessWidget {
  const Wheel({
    super.key,
    required this.items,
    required this.controller,
    this.width = 80,
  });

  final List<String> items;
  final FixedExtentScrollController controller;
  final double width;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.headlineSmall;
    return SizedBox(
      width: width,
      child: CupertinoPicker(
        scrollController: controller,
        itemExtent: 44,
        squeeze: 1.1,
        onSelectedItemChanged: null,
        children: [
          for (final item in items) Center(child: Text(item, style: style)),
        ],
      ),
    );
  }
}

/// A picked value; tells "picked null" apart from "dismissed".
class _Picked<T> {
  const _Picked(this.value);
  final T value;
}

Future<T?> _showWheelSheet<T>(BuildContext context, Widget sheet) =>
    showModalBottomSheet<T>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => sheet,
    );

/// The layout shared by the wheel sheets: [title], the [wheels] and Done.
class _WheelSheetLayout extends StatelessWidget {
  const _WheelSheetLayout({
    required this.title,
    required this.wheels,
    required this.onDone,
  });

  final String title;
  final List<Widget> wheels;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            SizedBox(
              height: 200,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: wheels,
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(onPressed: onDone, child: const Text('Done')),
          ],
        ),
      ),
    );
  }
}

/// A unit written beside a wheel.
class _Unit extends StatelessWidget {
  const _Unit(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: 4, right: 16),
    child: Text(text, style: Theme.of(context).textTheme.titleMedium),
  );
}

class _MinutesSecondsSheet extends StatefulWidget {
  const _MinutesSecondsSheet({required this.label, required this.initial});

  final String label;
  final Duration initial;

  @override
  State<_MinutesSecondsSheet> createState() => _MinutesSecondsSheetState();
}

class _MinutesSecondsSheetState extends State<_MinutesSecondsSheet> {
  static const _step = SecondsField.step;
  static const _min = SecondsField.minSeconds;
  static const _max = SecondsField.maxSeconds;

  static final _minuteItems = [for (var m = 0; m <= _max ~/ 60; m++) '$m'];
  static final _secondItems = [
    for (var s = 0; s < 60; s += _step) s.toString().padLeft(2, '0'),
  ];

  // A value saved off the 5-second steps opens on the nearest step.
  late final int _initial = ((widget.initial.inSeconds / _step).round() * _step)
      .clamp(_min, _max);
  late final _minutes = FixedExtentScrollController(
    initialItem: _initial ~/ 60,
  );
  late final _seconds = FixedExtentScrollController(
    initialItem: _initial % 60 ~/ _step,
  );

  int get _total => _minutes.selectedItem * 60 + _seconds.selectedItem * _step;

  @override
  void dispose() {
    _minutes.dispose();
    _seconds.dispose();
    super.dispose();
  }

  /// Once the wheels come to rest out of range (0:00, or past 10:00), turns
  /// the seconds wheel back into range.
  bool _settle(ScrollEndNotification _) {
    // Not while the scroll that just ended is still winding down.
    scheduleMicrotask(() {
      if (!mounted) return;
      final total = _total;
      final target = total < _min ? _min ~/ _step : (total > _max ? 0 : null);
      if (target == null) return;
      _seconds.animateToItem(
        target,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
      );
    });
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollEndNotification>(
      onNotification: _settle,
      child: _WheelSheetLayout(
        title: widget.label,
        wheels: [
          Wheel(
            key: const Key('minutes-wheel'),
            items: _minuteItems,
            controller: _minutes,
          ),
          const _Unit('min'),
          Wheel(
            key: const Key('seconds-wheel'),
            items: _secondItems,
            controller: _seconds,
          ),
          const _Unit('sec'),
        ],
        onDone: () => Navigator.of(
          context,
        ).pop(Duration(seconds: _total.clamp(_min, _max))),
      ),
    );
  }
}

class _CountSheet extends StatefulWidget {
  const _CountSheet({
    required this.label,
    required this.initial,
    required this.max,
    required this.unit,
    required this.noneLabel,
  });

  final String label;
  final int? initial;
  final int max;
  final String? unit;
  final String? noneLabel;

  @override
  State<_CountSheet> createState() => _CountSheetState();
}

class _CountSheetState extends State<_CountSheet> {
  /// The wheel's values, in order; null is the [_CountSheet.noneLabel].
  late final List<int?> _values = [
    if (widget.noneLabel != null) null,
    for (var n = 1; n <= widget.max; n++) n,
  ];
  late final _controller = FixedExtentScrollController(
    initialItem: switch (_values.indexOf(
      widget.initial?.clamp(1, widget.max),
    )) {
      -1 => 0,
      final index => index,
    },
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final unit = widget.unit;
    return _WheelSheetLayout(
      title: widget.label,
      wheels: [
        Wheel(
          key: const Key('count-wheel'),
          items: [for (final n in _values) n?.toString() ?? widget.noneLabel!],
          controller: _controller,
          width: widget.noneLabel == null ? 80 : 160,
        ),
        if (unit != null) _Unit(unit),
      ],
      onDone: () =>
          Navigator.of(context).pop(_Picked(_values[_controller.selectedItem])),
    );
  }
}
