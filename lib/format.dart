/// Formats whole seconds as `m:ss` (e.g. 9:30, 0:05, 12:00).
String formatMinutesSeconds(int totalSeconds) {
  final m = totalSeconds ~/ 60;
  final s = totalSeconds % 60;
  return '$m:${s.toString().padLeft(2, '0')}';
}

/// [d] rounded down to whole seconds, as `m:ss`. Used for elapsed times.
String formatElapsed(Duration d) => formatMinutesSeconds(d.inSeconds);

/// [d] rounded up to whole seconds, as `m:ss`. Used for countdowns, so the
/// clock reads 0:01 until the very end of a phase, never 0:00.
String formatRemaining(Duration d) => formatMinutesSeconds(
  (d.inMicroseconds / Duration.microsecondsPerSecond).ceil(),
);
