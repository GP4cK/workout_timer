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

  /// A new Workout named automatically from its parameters.
  Workout.create({required this.id, required this.params, this.notes = ''})
    : name = params.automaticName,
      hasAutomaticName = true;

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

/// A single countdown of [duration] during which the athlete counts the
/// Rounds they complete.
class AmrapParams extends WorkoutParams {
  const AmrapParams({this.duration = const Duration(minutes: 30)});

  final Duration duration;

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
