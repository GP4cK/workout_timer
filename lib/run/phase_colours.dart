import 'package:flutter/material.dart';

import '../palette.dart';
import 'workout_run.dart';

export '../palette.dart' show endScreenColour, textColourOn;

/// The full-screen background for [phase].
Color phaseColour(RunPhase phase) => switch (phase) {
  RunPhase.getReady => tigerFlame,
  RunPhase.work => yellow,
  RunPhase.rest => azureBlue,
  RunPhase.done => endScreenColour,
};
