import 'package:wakelock_plus/wakelock_plus.dart';

import 'run_keep_alive.dart';

class WakelockRunKeepAlive implements RunKeepAlive {
  // Serialize changes so stopping quickly cannot leave the screen awake.
  Future<void> _pending = Future.value();

  Future<void> _enqueue(Future<void> Function() action) =>
      _pending = _pending.then((_) => action()).catchError((_) {});

  @override
  Future<void> start() => _enqueue(WakelockPlus.enable);

  @override
  Future<void> stop() => _enqueue(WakelockPlus.disable);
}
