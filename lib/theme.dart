import 'package:flutter/material.dart';

import 'palette.dart';

/// The app's dark theme: neutral grey surfaces, with accents taken straight
/// from the palette.
final ThemeData appTheme = ThemeData(
  brightness: Brightness.dark,
  colorScheme:
      ColorScheme.fromSeed(
        seedColor: tigerFlame,
        brightness: Brightness.dark,
        // Monochrome keeps the seed's orange out of the backgrounds.
        dynamicSchemeVariant: DynamicSchemeVariant.monochrome,
      ).copyWith(
        primary: azureBlue,
        onPrimary: textColourOn(azureBlue),
        primaryContainer: azureBlue,
        onPrimaryContainer: textColourOn(azureBlue),
        secondary: azureBlue,
        onSecondary: textColourOn(azureBlue),
        secondaryContainer: azureBlue,
        onSecondaryContainer: textColourOn(azureBlue),
        tertiary: aquamarine,
        onTertiary: textColourOn(aquamarine),
      ),
);
