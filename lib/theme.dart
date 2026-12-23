import 'package:material_ui/material_ui.dart';

import 'ui/stair_border.dart';

/// Bleus froids partout ; l'orange est réservé à ce qui vit.
abstract final class KairnoColors {
  static const ink = Color(0xFF0D1620);
  static const deep = Color(0xFF22384A);
  static const steel = Color(0xFF4C6C80);
  static const mid = Color(0xFF8FABB8);
  static const soft = Color(0xFFC9D8DC);
  static const snow = Color(0xFFF1F3EE);

  /// Action principale et habitudes tenues. Texte toujours foncé dessus.
  static const fire = Color(0xFFFF7A35);

  /// L'orange n'est pas lisible sur fond clair : l'onglet actif prend celui-ci.
  static const ember = Color(0xFFA63A14);
}

/// Altitudes, minuteur et titres d'onglets.
const altitudeFont = 'DotGothic16';

/// Écrans de montagne : fond sombre.
final mountainTheme = _theme(
  const ColorScheme.dark(
    surface: KairnoColors.ink,
    onSurface: KairnoColors.snow,
    onSurfaceVariant: KairnoColors.soft,
    primary: KairnoColors.fire,
    onPrimary: KairnoColors.ink,
    secondaryContainer: KairnoColors.deep,
    onSecondaryContainer: KairnoColors.snow,
    outline: KairnoColors.steel,
    outlineVariant: KairnoColors.deep,
  ),
);

/// Écrans de gestion (Carnet, Sac) : fond clair.
final paperTheme = _theme(
  const ColorScheme.light(
    surface: KairnoColors.snow,
    onSurface: KairnoColors.ink,
    onSurfaceVariant: KairnoColors.deep,
    primary: KairnoColors.fire,
    onPrimary: KairnoColors.ink,
    secondaryContainer: KairnoColors.ink,
    onSecondaryContainer: KairnoColors.snow,
    outline: KairnoColors.steel,
    outlineVariant: KairnoColors.soft,
  ),
);

/// `FilledButton` est l'action principale, `FilledButton.tonal` la secondaire.
ThemeData _theme(ColorScheme colors) => ThemeData(
  colorScheme: colors,
  fontFamily: 'IBM Plex Sans',
  scaffoldBackgroundColor: colors.surface,
  dividerTheme: DividerThemeData(
    color: colors.outlineVariant,
    thickness: 2,
    space: 2,
  ),
  timePickerTheme: TimePickerThemeData(
    backgroundColor: colors.surface,
    shape: const StairBorder(),
    hourMinuteShape: const StairBorder.small(),
    hourMinuteColor: WidgetStateColor.resolveWith(
      (states) => states.contains(WidgetState.selected)
          ? colors.secondaryContainer
          : colors.outlineVariant,
    ),
    hourMinuteTextColor: WidgetStateColor.resolveWith(
      (states) => states.contains(WidgetState.selected)
          ? colors.onSecondaryContainer
          : colors.onSurface,
    ),
    hourMinuteTextStyle: const TextStyle(
      fontFamily: altitudeFont,
      fontSize: 48,
    ),
    dialBackgroundColor: colors.outlineVariant,
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      minimumSize: const Size(64, 58),
      shape: const StairBorder(),
      textStyle: const TextStyle(
        fontFamily: 'IBM Plex Sans',
        fontSize: 17,
        fontWeight: FontWeight.w600,
      ),
    ),
  ),
  textButtonTheme: TextButtonThemeData(
    style: TextButton.styleFrom(
      foregroundColor: colors.onSurfaceVariant,
      minimumSize: const Size(44, 44),
      shape: const StairBorder.small(),
      textStyle: const TextStyle(fontFamily: 'IBM Plex Sans', fontSize: 15),
    ),
  ),
);
