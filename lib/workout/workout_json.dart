import 'workout.dart';
import 'workout_store.dart';

/// The JSON document holding saved Workouts and the app-wide settings. It is
/// versioned and keyed so it can grow and be reused by import/export.
/// `settings` is optional; a missing setting takes its default.
///
/// ```json
/// {
///   "version": 1,
///   "settings": {"getReadySeconds": 5},
///   "workouts": [
///     {
///       "id": "…",
///       "name": "Tabata 20/10 × 8",
///       "hasAutomaticName": true,
///       "notes": "",
///       "type": "tabata",
///       "params": {"workSeconds": 20, "restSeconds": 10, "rounds": 8}
///     },
///     {
///       "id": "…",
///       "name": "AMRAP 30 min",
///       "hasAutomaticName": true,
///       "notes": "",
///       "type": "amrap",
///       "params": {"durationSeconds": 1800}
///     }
///   ]
/// }
/// ```
///
/// `params` by `type`:
/// - `emom`: `{"minutes": 10}`
/// - `tabata`: `{"workSeconds": 20, "restSeconds": 10, "rounds": 8}`
/// - `rounds`: `{"restSeconds": 35, "targetRounds": 10}`; `targetRounds` is
///   null when open-ended.
/// - `amrap`: `{"durationSeconds": 1800}`
const workoutsDocumentVersion = 1;

Map<String, Object?> workoutsToDocument(
  List<Workout> workouts, {
  Duration getReady = defaultGetReady,
}) => {
  'version': workoutsDocumentVersion,
  'settings': {'getReadySeconds': getReady.inSeconds},
  'workouts': [for (final w in workouts) workoutToJson(w)],
};

List<Workout> workoutsFromDocument(Map<String, Object?> document) {
  final version = document['version'];
  if (version != workoutsDocumentVersion) {
    throw FormatException('Unsupported Workouts document version: $version');
  }
  final workouts = document['workouts'] as List<Object?>? ?? const [];
  return [
    for (final w in workouts) workoutFromJson(w! as Map<String, Object?>),
  ];
}

/// The Get Ready setting in a document already checked by
/// [workoutsFromDocument].
Duration getReadyFromDocument(Map<String, Object?> document) {
  final settings = document['settings'] as Map<String, Object?>?;
  final seconds = settings?['getReadySeconds'] as int?;
  return seconds == null ? defaultGetReady : Duration(seconds: seconds);
}

Map<String, Object?> workoutToJson(Workout workout) => {
  'id': workout.id,
  'name': workout.name,
  'hasAutomaticName': workout.hasAutomaticName,
  'notes': workout.notes,
  ...switch (workout.params) {
    TabataParams(:final work, :final rest, :final rounds) => {
      'type': 'tabata',
      'params': {
        'workSeconds': work.inSeconds,
        'restSeconds': rest.inSeconds,
        'rounds': rounds,
      },
    },
    RoundsParams(:final rest, :final targetRounds) => {
      'type': 'rounds',
      'params': {'restSeconds': rest.inSeconds, 'targetRounds': targetRounds},
    },
    EmomParams(:final minutes) => {
      'type': 'emom',
      'params': {'minutes': minutes},
    },
    AmrapParams(:final duration) => {
      'type': 'amrap',
      'params': {'durationSeconds': duration.inSeconds},
    },
  },
};

Workout workoutFromJson(Map<String, Object?> json) => Workout(
  id: json['id']! as String,
  name: json['name']! as String,
  hasAutomaticName: json['hasAutomaticName'] as bool? ?? true,
  notes: json['notes'] as String? ?? '',
  params: _paramsFromJson(
    json['type']! as String,
    json['params']! as Map<String, Object?>,
  ),
);

WorkoutParams _paramsFromJson(String type, Map<String, Object?> p) =>
    switch (type) {
      'tabata' => TabataParams(
        work: Duration(seconds: p['workSeconds']! as int),
        rest: Duration(seconds: p['restSeconds']! as int),
        rounds: p['rounds']! as int,
      ),
      'rounds' => RoundsParams(
        rest: Duration(seconds: p['restSeconds']! as int),
        targetRounds: p['targetRounds'] as int?,
      ),
      'emom' => EmomParams(minutes: p['minutes']! as int),
      'amrap' => AmrapParams(
        duration: Duration(seconds: p['durationSeconds']! as int),
      ),
      _ => throw FormatException('Unknown Workout Type: $type'),
    };
