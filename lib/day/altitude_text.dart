import 'package:flutter/widgets.dart';

import '../theme.dart';

/// 1860 -> « 1 860 », avec une espace insécable.
String formatMeters(int meters) => meters.toString().replaceAllMapped(
  RegExp(r'\B(?=(\d{3})+$)'),
  (_) => '\u00A0',
);

/// L'altitude, qui défile au rythme du randonneur.
class AltitudeText extends StatefulWidget {
  const AltitudeText(this.meters, {super.key});

  final int meters;

  @override
  State<AltitudeText> createState() => _AltitudeTextState();
}

class _AltitudeTextState extends State<AltitudeText>
    with SingleTickerProviderStateMixin {
  static const _upPerSecond = 9, _downPerSecond = 22;

  late final _shown = AnimationController.unbounded(
    vsync: this,
    value: widget.meters.toDouble(),
  );

  @override
  void didUpdateWidget(AltitudeText old) {
    super.didUpdateWidget(old);
    if (old.meters == widget.meters) return;
    final target = widget.meters.toDouble();
    if (MediaQuery.disableAnimationsOf(context)) {
      _shown.value = target;
      return;
    }
    final gap = target - _shown.value;
    final speed = gap > 0 ? _upPerSecond : _downPerSecond;
    _shown.animateTo(
      target,
      duration: Duration(milliseconds: (gap.abs() * 1000 / speed).round()),
    );
  }

  @override
  void dispose() {
    _shown.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '${widget.meters} mètres',
      excludeSemantics: true,
      child: AnimatedBuilder(
        animation: _shown,
        builder: (context, _) => Text.rich(
          TextSpan(
            text: formatMeters(_shown.value.round()),
            children: const [
              TextSpan(text: ' m', style: TextStyle(fontSize: 22)),
            ],
          ),
          // Déjà très grand : agrandi sans limite, il cacherait la montagne.
          textScaler: MediaQuery.textScalerOf(context)
              .clamp(maxScaleFactor: 1.3),
          style: const TextStyle(
            fontFamily: altitudeFont,
            fontSize: 44,
            height: 1,
          ),
        ),
      ),
    );
  }
}
