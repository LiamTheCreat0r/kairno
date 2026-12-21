import 'package:material_ui/material_ui.dart';

/// Bleus froids partout ; l'orange est réservé à ce qui vit.
abstract final class KairnoColors {
  static const ink = Color(0xFF0D1620);
  static const deep = Color(0xFF22384A);
  static const mid = Color(0xFF8FABB8);
  static const soft = Color(0xFFC5D5DB);
  static const snow = Color(0xFFF1F3EE);
  static const fire = Color(0xFFFF7A35);
}

const altitudeFont = 'DotGothic16';

ThemeData kairnoTheme() => ThemeData(
  brightness: Brightness.dark,
  fontFamily: 'IBM Plex Sans',
  scaffoldBackgroundColor: KairnoColors.ink,
  colorScheme: const ColorScheme.dark(
    surface: KairnoColors.ink,
    onSurface: KairnoColors.snow,
    primary: KairnoColors.fire,
    onPrimary: KairnoColors.ink,
  ),
);
