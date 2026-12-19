import 'dart:convert';
import 'dart:io';

import 'workout.dart';
import 'workout_json.dart';
import 'workout_store.dart';

/// Keeps Workouts in a JSON file on the device, so they survive restarts.
///
/// The file is read once, on first use; every change rewrites it whole.
class JsonFileWorkoutStore implements WorkoutStore {
  JsonFileWorkoutStore(this._file);

  final File _file;
  List<Workout>? _workouts;

  /// Serialises loads and writes so changes land on disk in order.
  Future<void> _pending = Future.value();

  @override
  Future<List<Workout>> list() =>
      _queue(() async => List.unmodifiable(await _load()));

  @override
  Future<void> save(Workout workout) => _queue(() async {
    final workouts = await _load();
    final i = workouts.indexWhere((w) => w.id == workout.id);
    if (i == -1) {
      workouts.add(workout);
    } else {
      workouts[i] = workout;
    }
    await _write(workouts);
  });

  @override
  Future<void> delete(String id) => _queue(() async {
    final workouts = await _load();
    workouts.removeWhere((w) => w.id == id);
    await _write(workouts);
  });

  Future<T> _queue<T>(Future<T> Function() action) {
    final result = _pending.then((_) => action());
    _pending = result.then((_) {}, onError: (_) {});
    return result;
  }

  Future<List<Workout>> _load() async {
    final cached = _workouts;
    if (cached != null) return cached;
    final workouts = await _file.exists()
        ? workoutsFromDocument(
            jsonDecode(await _file.readAsString()) as Map<String, Object?>,
          )
        : <Workout>[];
    return _workouts = workouts;
  }

  /// Writes to a temporary file first, so a crash mid-write never leaves a
  /// truncated document behind.
  Future<void> _write(List<Workout> workouts) async {
    final tmp = File('${_file.path}.tmp');
    await tmp.parent.create(recursive: true);
    await tmp.writeAsString(
      const JsonEncoder.withIndent('  ').convert(workoutsToDocument(workouts)),
      flush: true,
    );
    await tmp.rename(_file.path);
  }
}
