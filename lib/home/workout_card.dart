import 'package:flutter/material.dart';

import '../format.dart';
import '../palette.dart';
import '../workout/workout.dart';
import '../workout/workout_type_display.dart';

/// A Workout on Home: its Workout Type and total time, name, parameters and
/// the start of its Notes, with a button to open the run screen. Tapping
/// anywhere on the card opens it too; [menu] holds the other actions.
class WorkoutCard extends StatelessWidget {
  const WorkoutCard({
    super.key,
    required this.workout,
    required this.onOpen,
    required this.menu,
  });

  final Workout workout;
  final VoidCallback onOpen;
  final Widget menu;

  @override
  Widget build(BuildContext context) {
    final params = workout.params;
    final display = WorkoutTypeDisplay.of(params);
    final colour = display.colour;
    final text = Theme.of(context).textTheme;
    final dim = text.bodySmall!.color!.withValues(alpha: 0.6);
    return Material(
      color: Color.lerp(_cardBase, colour, 0.12),
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ColoredBox(color: colour, child: const SizedBox(width: 8)),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 4, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(display.icon, size: 16, color: colour),
                          const SizedBox(width: 6),
                          Text(
                            display.label.toUpperCase(),
                            style: text.labelMedium!.copyWith(
                              color: colour,
                              letterSpacing: 1.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const Spacer(),
                          if (params.totalTime case final total?)
                            Text(
                              formatElapsed(total),
                              style: text.titleMedium!.copyWith(
                                fontWeight: FontWeight.w700,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        workout.name,
                        style: text.headlineSmall!.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(_summary(params), style: text.bodyMedium),
                      if (workout.notes.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          workout.notes,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: text.bodySmall!.copyWith(color: dim),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  menu,
                  Padding(
                    padding: const EdgeInsets.fromLTRB(0, 0, 12, 12),
                    child: IconButton.filled(
                      tooltip: 'Open Workout',
                      iconSize: 32,
                      style: IconButton.styleFrom(
                        backgroundColor: colour,
                        foregroundColor: textColourOn(colour),
                        minimumSize: const Size(56, 56),
                      ),
                      icon: const Icon(Icons.arrow_forward),
                      onPressed: onOpen,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// The neutral card colour, tinted towards the Workout Type's colour.
  static const _cardBase = Color(0xFF1E1E1E);
}

/// The Workout's parameters in words, e.g. "20s work · 10s rest · 8 Rounds".
String _summary(WorkoutParams params) => switch (params) {
  EmomParams(:final minutes) => '$minutes × 1 min',
  TabataParams(:final work, :final rest, :final rounds) =>
    '${work.inSeconds}s work · ${rest.inSeconds}s rest · $rounds Rounds',
  RoundsParams(:final rest, :final targetRounds) =>
    '${targetRounds == null ? 'Open-ended' : '$targetRounds Rounds'}'
        ' · ${rest.inSeconds}s rest',
  AmrapParams() => 'As many Rounds as possible',
};
