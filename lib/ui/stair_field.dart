import 'package:material_ui/material_ui.dart';

import 'stair_border.dart';

/// Un champ de texte aux coins en escalier, sans trait autour.
class StairField extends StatelessWidget {
  const StairField({
    super.key,
    required this.label,
    this.controller,
    this.onChanged,
    this.hint,
    this.lines = 1,
    this.autofocus = false,
    this.number = false,
    this.maxLength,
    this.action,
  });

  /// Lu par le lecteur d'écran : le libellé visible est à côté du champ.
  final String label;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final String? hint;
  final int lines;
  final bool autofocus;
  final bool number;
  final int? maxLength;
  final TextInputAction? action;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      label: label,
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        minLines: lines,
        maxLines: lines,
        autofocus: autofocus,
        maxLength: maxLength,
        textInputAction: action,
        keyboardType: number ? TextInputType.number : null,
        textCapitalization: number
            ? TextCapitalization.none
            : TextCapitalization.sentences,
        style: const TextStyle(fontSize: 17, height: 1.35),
        decoration: InputDecoration(
          filled: true,
          fillColor: colors.outlineVariant,
          hintText: hint,
          hintStyle: TextStyle(color: colors.outline),
          counterText: '',
          contentPadding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
          border: const _StairInputBorder(),
        ),
      ),
    );
  }
}

class _StairInputBorder extends InputBorder {
  const _StairInputBorder({super.borderSide = BorderSide.none});

  static const _shape = StairBorder();

  @override
  bool get isOutline => true;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  _StairInputBorder copyWith({BorderSide? borderSide}) =>
      _StairInputBorder(borderSide: borderSide ?? this.borderSide);

  @override
  _StairInputBorder scale(double t) =>
      _StairInputBorder(borderSide: borderSide.scale(t));

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      _shape.getInnerPath(rect);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      _shape.getOuterPath(rect);

  @override
  void paint(
    Canvas canvas,
    Rect rect, {
    double? gapStart,
    double gapExtent = 0,
    double gapPercentage = 0,
    TextDirection? textDirection,
  }) {}
}
