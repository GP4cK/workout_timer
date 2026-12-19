import 'dart:async';

import 'package:audioplayers/audioplayers.dart';

import 'cue_player.dart';

/// The production Cue Player: short sounds on the Android alarm stream, so
/// they play on silent or vibrate (at the alarm volume), mixed with whatever
/// else is playing rather than taking audio focus.
///
/// Only `main.dart` builds this; widget tests inject a recording Cue Player
/// and never reach the audio plugin.
class AlarmStreamCuePlayer implements CuePlayer {
  AlarmStreamCuePlayer._(this._tick, this._phaseStart, this._end);

  final AudioPlayer _tick;
  final AudioPlayer _phaseStart;
  final AudioPlayer _end;

  static final _context = AudioContext(
    android: const AudioContextAndroid(
      usageType: AndroidUsageType.alarm,
      contentType: AndroidContentType.sonification,
      // Requesting no focus means music apps are never told to pause or duck.
      // (A transient-duck request would only be released on stop, which
      // low-latency players never reach on their own.)
      audioFocus: AndroidAudioFocus.none,
    ),
    iOS: AudioContextIOS(
      category: AVAudioSessionCategory.playback,
      options: const {AVAudioSessionOptions.mixWithOthers},
    ),
  );

  /// Loads the three sounds; call before the first run starts.
  static Future<AlarmStreamCuePlayer> create() async {
    Future<AudioPlayer> load(String name) async {
      final player = AudioPlayer(playerId: 'cue_$name');
      await player.setPlayerMode(PlayerMode.lowLatency);
      await player.setAudioContext(_context);
      await player.setReleaseMode(ReleaseMode.stop);
      await player.setSource(AssetSource('sounds/$name.wav'));
      return player;
    }

    return AlarmStreamCuePlayer._(
      await load('tick'),
      await load('phase_start'),
      await load('end'),
    );
  }

  /// Low-latency (SoundPool) players never report completion, so a second
  /// resume would be ignored: always stop first.
  void _play(AudioPlayer player) =>
      unawaited(player.stop().then((_) => player.resume()));

  @override
  void countdownTick() => _play(_tick);

  @override
  void phaseStart() => _play(_phaseStart);

  @override
  void end() => _play(_end);
}
