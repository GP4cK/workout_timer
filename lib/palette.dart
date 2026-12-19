import 'package:flutter/material.dart';

/// The user's palette.
const tigerFlame = Color(0xFFFF621F);
const yellow = Color(0xFFFFF903);
const azureBlue = Color(0xFF037CFE);
const aquamarine = Color(0xFF00FFE0);
const slimeLime = Color(0xFF94EC0E);

/// The dark neutral behind the end screen.
const endScreenColour = Color(0xFF212121);

/// Black on light backgrounds, white on dark ones.
Color textColourOn(Color background) =>
    background.computeLuminance() > 0.4 ? Colors.black : Colors.white;
