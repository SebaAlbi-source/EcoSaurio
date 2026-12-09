import 'package:material_ui/material_ui.dart';

import 'eco_colors.dart';

abstract final class EcoTheme {
  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: EcoColors.turquoise,
      primary: EcoColors.turquoise,
      onPrimary: EcoColors.charcoal,
      secondary: EcoColors.lime,
      onSecondary: EcoColors.charcoal,
      surface: EcoColors.mintWhite,
      onSurface: EcoColors.charcoal,
    );
    return ThemeData(
      colorScheme: scheme,
      scaffoldBackgroundColor: EcoColors.mintLight,
    );
  }
}
