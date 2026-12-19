import 'dart:convert';
import 'dart:io';

import 'workout.dart';
import 'workout_json.dart';
import 'workout_store.dart';

/// Keeps Workouts and the app-wide settings in a JSON file on the device, so
/// they survive restarts.
///
/// The file is read once, on first use; every change rewrites it whole.
class JsonFileWorkoutStore implements WorkoutStore {
  JsonFileWorkoutStore(this._file);

  final File _file;
  List<Workout>? _workouts;
  Duration _getReady = defaultGetReady;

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
    await _write();
  });

  @override
  Future<void> delete(String id) => _queue(() async {
    final workouts = await _load();
    workouts.removeWhere((w) => w.id == id);
    await _write();
  });

  @override
  Future<Duration> getReady() => _queue(() async {
    await _load();
    return _getReady;
  });

  @override
  Future<void> setGetReady(Duration getReady) => _queue(() async {
    await _load();
    _getReady = getReady;
    await _write();
  });

  Future<T> _queue<T>(Future<T> Function() action) {
    final result = _pending.then((_) => action());
    _pending = result.then((_) {}, onError: (_) {});
    return result;
  }

  /// Reads the document into memory on first use and returns the Workouts.
  Future<List<Workout>> _load() async {
    final cached = _workouts;
    if (cached != null) return cached;
    if (!await _file.exists()) return _workouts = [];
    final document =
        jsonDecode(await _file.readAsString()) as Map<String, Object?>;
    final workouts = workoutsFromDocument(document);
    _getReady = getReadyFromDocument(document);
    return _workouts = workouts;
  }

  /// Writes to a temporary file first, so a crash mid-write never leaves a
  /// truncated document behind.
  Future<void> _write() async {
    final tmp = File('${_file.path}.tmp');
    await tmp.parent.create(recursive: true);
    await tmp.writeAsString(
      const JsonEncoder.withIndent(
        '  ',
      ).convert(workoutsToDocument(_workouts!, getReady: _getReady)),
      flush: true,
    );
    await tmp.rename(_file.path);
  }
}
