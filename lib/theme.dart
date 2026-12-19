import 'package:flutter/material.dart';

import 'palette.dart';

/// The app's dark theme, with accents taken straight from the palette.
final ThemeData appTheme = ThemeData(
  brightness: Brightness.dark,
  colorScheme:
      ColorScheme.fromSeed(
        seedColor: tigerFlame,
        brightness: Brightness.dark,
        dynamicSchemeVariant: DynamicSchemeVariant.fidelity,
      ).copyWith(
        primary: tigerFlame,
        onPrimary: textColourOn(tigerFlame),
        primaryContainer: tigerFlame,
        onPrimaryContainer: textColourOn(tigerFlame),
        secondary: azureBlue,
        onSecondary: textColourOn(azureBlue),
        secondaryContainer: azureBlue,
        onSecondaryContainer: textColourOn(azureBlue),
        tertiary: aquamarine,
        onTertiary: textColourOn(aquamarine),
      ),
);
