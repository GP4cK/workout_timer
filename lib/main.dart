import 'dart:io';

import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

import 'app.dart';
import 'cues/alarm_stream_cue_player.dart';
import 'run/foreground_service_run_keep_alive.dart';
import 'workout/json_file_workout_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  ForegroundServiceRunKeepAlive.init();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  final dataDir = await getApplicationSupportDirectory();
  runApp(
    WorkoutTimerApp(
      clock: const Clock(),
      store: JsonFileWorkoutStore(File('${dataDir.path}/workouts.json')),
      cuePlayer: await AlarmStreamCuePlayer.create(),
      keepAlive: ForegroundServiceRunKeepAlive(),
    ),
  );
}
