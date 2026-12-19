import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:workout_timer/workout/json_file_workout_store.dart';
import 'package:workout_timer/workout/workout.dart';

void main() {
  late Directory dir;
  late File file;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('workout_store_test');
    file = File('${dir.path}/workouts.json');
  });

  tearDown(() => dir.delete(recursive: true));

  /// A fresh store on the same file, as after killing and relaunching the app.
  JsonFileWorkoutStore relaunch() => JsonFileWorkoutStore(file);

  test('starts with no Workouts when nothing has been saved', () async {
    expect(await relaunch().list(), isEmpty);
  });

  group('a saved Workout comes back equal after a relaunch', () {
    // One entry per Workout Type: add new types here as they are built.
    final workoutsByType = <String, Workout>{
      'Tabata': const Workout(
        id: 'tabata-1',
        name: 'Hell mode 40/20',
        hasAutomaticName: false,
        notes: 'Swings\nPush ups',
        params: TabataParams(
          work: Duration(seconds: 40),
          rest: Duration(seconds: 20),
          rounds: 10,
        ),
      ),
      'Rounds with a target': const Workout(
        id: 'rounds-1',
        name: 'Rounds × 10 · 35s rest',
        notes: 'Halos · pullovers',
        params: RoundsParams(rest: Duration(seconds: 35), targetRounds: 10),
      ),
      'Rounds without a target': const Workout(
        id: 'rounds-2',
        name: 'Rounds · 45s rest',
        params: RoundsParams(rest: Duration(seconds: 45)),
      ),
      'EMOM': const Workout(
        id: 'emom-1',
        name: 'EMOM 30 min',
        notes: '1-2-3… rep ladder',
        params: EmomParams(minutes: 30),
      ),
      'AMRAP': const Workout(
        id: 'amrap-1',
        name: 'AMRAP 30 min',
        notes: 'Swings / presses / squats / push ups',
        params: AmrapParams(duration: Duration(minutes: 30)),
      ),
    };

    workoutsByType.forEach((type, workout) {
      test(type, () async {
        await relaunch().save(workout);

        expect(await relaunch().list(), [workout]);
      });
    });
  });

  test('edits and deletes survive a relaunch, in creation order', () async {
    final first = Workout.create(id: 'a', params: const TabataParams());
    final second = Workout.create(
      id: 'b',
      params: const TabataParams(rounds: 10),
    );
    final third = Workout.create(id: 'c', params: const TabataParams());
    final store = relaunch();
    await store.save(first);
    await store.save(second);
    await store.save(third);
    final renamed = Workout(
      id: 'b',
      name: 'Arm carver',
      hasAutomaticName: false,
      params: const TabataParams(rounds: 10),
    );
    await store.save(renamed);
    await store.delete('a');

    expect(await relaunch().list(), [renamed, third]);
  });

  test('starts with no Workouts when the saved list is empty', () async {
    final store = relaunch();
    await store.save(Workout.create(id: 'a', params: const TabataParams()));
    await store.delete('a');

    expect(await relaunch().list(), isEmpty);
  });

  test('Get Ready is 5s until it is set', () async {
    expect(await relaunch().getReady(), const Duration(seconds: 5));
  });

  test('Get Ready survives a relaunch, alongside the Workouts', () async {
    final workout = Workout.create(id: 'a', params: const TabataParams());
    final store = relaunch();
    await store.save(workout);
    await store.setGetReady(const Duration(seconds: 3));

    final relaunched = relaunch();
    expect(await relaunched.getReady(), const Duration(seconds: 3));
    expect(await relaunched.list(), [workout]);

    // Changing the Workouts afterwards keeps the setting.
    await relaunched.delete('a');
    expect(await relaunch().getReady(), const Duration(seconds: 3));
  });

  test('loads Get Ready from the JSON document format', () async {
    await file.writeAsString('''
{
  "version": 1,
  "settings": {"getReadySeconds": 10},
  "workouts": []
}
''');

    expect(await relaunch().getReady(), const Duration(seconds: 10));
  });

  test('loads Workouts from the JSON document format', () async {
    await file.writeAsString('''
{
  "version": 1,
  "workouts": [
    {
      "id": "w1",
      "name": "Tabata 30/30 × 10",
      "hasAutomaticName": true,
      "notes": "",
      "type": "tabata",
      "params": {"workSeconds": 30, "restSeconds": 30, "rounds": 10}
    }
  ]
}
''');

    expect(await relaunch().list(), [
      const Workout(
        id: 'w1',
        name: 'Tabata 30/30 × 10',
        params: TabataParams(
          work: Duration(seconds: 30),
          rest: Duration(seconds: 30),
          rounds: 10,
        ),
      ),
    ]);
  });
}
