import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app.dart';
import 'cues/alarm_stream_cue_player.dart';
import 'workout/in_memory_workout_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(
    WorkoutTimerApp(
      clock: const Clock(),
      store: InMemoryWorkoutStore(),
      cuePlayer: await AlarmStreamCuePlayer.create(),
    ),
  );
}
