import '../format.dart';

/// A saved configuration of one Workout Type and its parameters.
class Workout {
  const Workout({
    required this.id,
    required this.name,
    required this.params,
    this.hasAutomaticName = true,
    this.notes = '',
  });

  final String id;
  final String name;

  /// Whether [name] is still the one generated from [params].
  final bool hasAutomaticName;
  final String notes;
  final WorkoutParams params;

  @override
  bool operator ==(Object other) =>
      other is Workout &&
      other.id == id &&
      other.name == name &&
      other.hasAutomaticName == hasAutomaticName &&
      other.notes == notes &&
      other.params == params;

  @override
  int get hashCode => Object.hash(id, name, hasAutomaticName, notes, params);
}

/// The type-specific parameters of a Workout; one variant per Workout Type.
sealed class WorkoutParams {
  const WorkoutParams();

  String get automaticName;

  /// How long the Workout lasts once started, or null when the athlete sets
  /// the pace.
  Duration? get totalTime;
}

/// Work and rest alternating for [rounds] Rounds, with no rest after the
/// last Round's work.
class TabataParams extends WorkoutParams {
  const TabataParams({
    this.work = const Duration(seconds: 20),
    this.rest = const Duration(seconds: 10),
    this.rounds = 8,
  }) : assert(rounds >= 1);

  final Duration work;
  final Duration rest;
  final int rounds;

  /// Total time from the first work to the end: no final rest.
  @override
  Duration get totalTime => work * rounds + rest * (rounds - 1);

  @override
  String get automaticName =>
      'Tabata ${work.inSeconds}/${rest.inSeconds} × $rounds';

  @override
  bool operator ==(Object other) =>
      other is TabataParams &&
      other.work == work &&
      other.rest == rest &&
      other.rounds == rounds;

  @override
  int get hashCode => Object.hash(work, rest, rounds);
}

/// Untimed work, ended by the athlete, each followed by a fixed [rest]; open
/// ended, or done after [targetRounds] with no rest after the last Round.
class RoundsParams extends WorkoutParams {
  const RoundsParams({
    this.rest = const Duration(seconds: 30),
    this.targetRounds,
  }) : assert(targetRounds == null || targetRounds >= 1);

  final Duration rest;

  /// How many Rounds end the Workout, or null when open-ended.
  final int? targetRounds;

  /// The work is untimed.
  @override
  Duration? get totalTime => null;

  @override
  String get automaticName => switch (targetRounds) {
    null => 'Rounds · ${rest.inSeconds}s rest',
    final n => 'Rounds × $n · ${rest.inSeconds}s rest',
  };

  @override
  bool operator ==(Object other) =>
      other is RoundsParams &&
      other.rest == rest &&
      other.targetRounds == targetRounds;

  @override
  int get hashCode => Object.hash(rest, targetRounds);
}

/// A single countdown of [duration] during which the athlete counts the
/// Rounds they complete.
class AmrapParams extends WorkoutParams {
  const AmrapParams({this.duration = const Duration(minutes: 30)});

  final Duration duration;

  @override
  Duration get totalTime => duration;

  @override
  String get automaticName => duration.inSeconds % 60 == 0
      ? 'AMRAP ${duration.inMinutes} min'
      : 'AMRAP ${formatMinutesSeconds(duration.inSeconds)}';

  @override
  bool operator ==(Object other) =>
      other is AmrapParams && other.duration == duration;

  @override
  int get hashCode => duration.hashCode;
}

/// [minutes] back-to-back 60-second Rounds.
class EmomParams extends WorkoutParams {
  const EmomParams({this.minutes = 10}) : assert(minutes >= 1);

  /// Every EMOM Round lasts exactly one minute.
  static const round = Duration(minutes: 1);

  final int minutes;

  @override
  Duration get totalTime => round * minutes;

  @override
  String get automaticName => 'EMOM $minutes min';

  @override
  bool operator ==(Object other) =>
      other is EmomParams && other.minutes == minutes;

  @override
  int get hashCode => minutes.hashCode;
}

/// A new, unique Workout id.
String newWorkoutId(DateTime now) =>
    '${now.microsecondsSinceEpoch}-${_idCounter++}';
int _idCounter = 0;
