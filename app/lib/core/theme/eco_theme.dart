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
    // El turquesa no tiene contraste suficiente como color de texto sobre
    // fondos claros (UX_UI_GUIDELINES: texto oscuro con contraste suficiente).
    // Los botones de texto y con borde usan texto oscuro; el turquesa queda
    // de fondo en la acción principal y como borde.
    final dark = ButtonStyle(
      foregroundColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.disabled)
            ? EcoColors.charcoal.withValues(alpha: 0.38)
            : EcoColors.charcoal,
      ),
    );
    return ThemeData(
      colorScheme: scheme,
      scaffoldBackgroundColor: EcoColors.mintLight,
      textButtonTheme: TextButtonThemeData(style: dark),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: dark.copyWith(
          side: WidgetStateProperty.resolveWith(
            (states) => BorderSide(
              color: states.contains(WidgetState.disabled)
                  ? EcoColors.charcoal.withValues(alpha: 0.12)
                  : EcoColors.turquoise,
            ),
          ),
        ),
      ),
    );
  }
}
