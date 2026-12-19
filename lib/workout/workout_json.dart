import 'workout.dart';

/// The JSON document holding saved Workouts. It is versioned and keyed so it
/// can grow (e.g. app settings) and be reused by import/export.
///
/// ```json
/// {
///   "version": 1,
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
const workoutsDocumentVersion = 1;

Map<String, Object?> workoutsToDocument(List<Workout> workouts) => {
  'version': workoutsDocumentVersion,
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
      'amrap' => AmrapParams(
        duration: Duration(seconds: p['durationSeconds']! as int),
      ),
      _ => throw FormatException('Unknown Workout Type: $type'),
    };
