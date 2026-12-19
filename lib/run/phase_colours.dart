import 'package:flutter/material.dart';

import 'workout_run.dart';

const tigerFlame = Color(0xFFFF621F);
const yellow = Color(0xFFFFF903);
const azureBlue = Color(0xFF037CFE);
const endScreenColour = Color(0xFF212121);

/// The full-screen background for [phase].
Color phaseColour(RunPhase phase) => switch (phase) {
  RunPhase.getReady => tigerFlame,
  RunPhase.work => yellow,
  RunPhase.rest => azureBlue,
  RunPhase.done => endScreenColour,
};

/// Black on light backgrounds, white on dark ones.
Color textColourOn(Color background) =>
    background.computeLuminance() > 0.4 ? Colors.black : Colors.white;
