import 'dart:async';
import 'dart:io';

import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import 'run_keep_alive.dart';

/// The production Run keep-alive.
///
/// - Keeps the screen awake with a window flag (no permission needed).
/// - On Android, runs a `mediaPlayback` foreground service with an ongoing
///   notification. That keeps the process at foreground priority and holds a
///   partial wake lock, so the run screen's `dart:async` Timer, and with it
///   the cues, keep going while the screen is locked or another app is open.
///   No Dart code runs in the service itself.
///
/// Only `main.dart` builds this; widget tests inject a fake and never reach
/// the plugins.
class ForegroundServiceRunKeepAlive implements RunKeepAlive {
  /// Configures the foreground service. Call once in `main`, before `runApp`.
  static void init() {
    FlutterForegroundTask.init(
      androidNotificationOptions: AndroidNotificationOptions(
        channelId: 'run',
        channelName: 'Workout in progress',
        channelDescription: 'Shown while a Workout is running.',
        channelImportance: NotificationChannelImportance.LOW,
        priority: NotificationPriority.LOW,
        onlyAlertOnce: true,
      ),
      iosNotificationOptions: const IOSNotificationOptions(
        showNotification: false,
        playSound: false,
      ),
      foregroundTaskOptions: ForegroundTaskOptions(
        eventAction: ForegroundTaskEventAction.nothing(),
        allowWakeLock: true,
        allowAutoRestart: false,
        stopWithTask: true,
      ),
    );
  }

  static const _serviceId = 4242;

  /// Start and stop are fire-and-forget from the run screen; chaining them
  /// keeps a quick Stop from racing an unfinished start.
  Future<void> _pending = Future.value();

  Future<void> _enqueue(Future<void> Function() action) =>
      _pending = _pending.then((_) => action()).catchError((_) {});

  @override
  Future<void> start({required String workoutName}) => _enqueue(() async {
    await WakelockPlus.enable();
    // iOS keeps only the screen awake in v1.
    if (!Platform.isAndroid) return;
    // Without the permission the run still works; Android just lists the
    // service in the Task Manager instead of the notification drawer.
    if (await FlutterForegroundTask.checkNotificationPermission() !=
        NotificationPermission.granted) {
      await FlutterForegroundTask.requestNotificationPermission();
    }
    if (await FlutterForegroundTask.isRunningService) return;
    await FlutterForegroundTask.startService(
      serviceId: _serviceId,
      serviceTypes: const [ForegroundServiceTypes.mediaPlayback],
      notificationTitle: workoutName,
      notificationText: 'Workout running – tap to return',
    );
  });

  @override
  Future<void> stop() => _enqueue(() async {
    await WakelockPlus.disable();
    if (Platform.isAndroid && await FlutterForegroundTask.isRunningService) {
      await FlutterForegroundTask.stopService();
    }
  });
}
