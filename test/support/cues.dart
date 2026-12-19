import 'harness.dart';

const tick = RecordedCue.countdownTick;
const go = RecordedCue.phaseStart;
const end = RecordedCue.end;

/// Get Ready's 3-2-1 and the start of the first work.
const getReady = [tick, tick, tick, go];
