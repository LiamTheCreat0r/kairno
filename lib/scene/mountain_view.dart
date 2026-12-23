import 'dart:async';
import 'dart:ui' show FramePhase, FrameTiming;

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_scene/scene.dart' show SceneCanvasRendering;

import '../day/day_controller.dart';
import '../theme.dart';
import 'daylight.dart';
import 'mountain.dart';

/// Grain fin : pixels logiques par pixel tramé.
const _grain = 1.25;

/// La montagne, à 30 images/s. S'arrête d'elle-même quand elle est masquée.
class MountainView extends StatefulWidget {
  const MountainView({super.key, required this.day});

  final DayController day;

  @override
  State<MountainView> createState() => _MountainViewState();
}

class _MountainViewState extends State<MountainView> {
  static const _period = Duration(microseconds: 1000000 ~/ 30);

  // Réveil un peu avant l'image voulue, pour tomber sur le bon
  // rafraîchissement à 60, 90 et 120 Hz.
  static const _wakeUpEarly = Duration(milliseconds: 5);

  final _repaint = _Repaint();
  Mountain? _mountain;
  Object? _error;

  /// Il fait nuit : l'heure et la batterie du téléphone s'écrivent en clair.
  bool _dark = true;

  bool _visible = true;
  Timer? _sleep;
  int? _frame;
  Duration? _last;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final mountain = await Mountain.load();
      if (!mounted) return;
      mountain
        ..onArrived = widget.day.campReached
        ..darkness = nightAt(widget.day.now)
        ..centered = widget.day.walking != null
        ..still = MediaQuery.disableAnimationsOf(context)
        ..show(widget.day.state);
      widget.day.addListener(_show);
      setState(() => _mountain = mountain);
      _schedule();
    } on Object catch (error, stack) {
      debugPrint('Montagne : $error\n$stack');
      if (!mounted) return;
      setState(() => _error = error);
      widget.day.sceneLost();
    }
  }

  void _show() => _mountain?.show(widget.day.state);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _mountain?.still = MediaQuery.disableAnimationsOf(context);
    _visible = TickerMode.valuesOf(context).enabled;
    _visible ? _schedule() : _stop();
  }

  // Entre deux images, rien ne réveille Flutter : un Ticker, lui, demanderait
  // une image à chaque rafraîchissement de l'écran. En arrière-plan, Flutter
  // ne produit plus d'images et la boucle attend.
  void _schedule() {
    if (_mountain == null || !_visible || _frame != null) return;
    if (_sleep?.isActive ?? false) return;
    _frame = SchedulerBinding.instance.scheduleFrameCallback(_onFrame);
  }

  void _stop() {
    _sleep?.cancel();
    final frame = _frame;
    if (frame != null) {
      SchedulerBinding.instance.cancelFrameCallbackWithId(frame);
    }
    _frame = null;
    _last = null;
  }

  void _onFrame(Duration now) {
    _frame = null;
    final last = _last ?? now - _period;
    _last = now;
    final dt = (now - last).inMicroseconds / 1e6;
    final darkness = nightAt(widget.day.now);
    _mountain!
      ..darkness = darkness
      ..centered = widget.day.walking != null
      ..update(dt.clamp(0, .05));
    if (darkness > .5 != _dark) setState(() => _dark = darkness > .5);
    _repaint.now();
    _sleep = Timer(_period - _wakeUpEarly, _schedule);
  }

  @override
  void dispose() {
    _stop();
    widget.day.removeListener(_show);
    _repaint.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: _dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
    child: _scene(),
  );

  Widget _scene() {
    final mountain = _mountain;
    if (_error != null) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Text(
            'La montagne ne peut pas s’afficher ici. '
            'Tes habitudes restent disponibles.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    if (mountain == null) return const SizedBox.expand();
    return Semantics(
      label:
          'Randonneur sur une grande pente de montagne. '
          'Glisse pour tourner autour.',
      child: GestureDetector(
        onHorizontalDragUpdate: (d) => mountain.turn(d.delta.dx),
        child: Stack(
          fit: StackFit.expand,
          children: [
            RepaintBoundary(
              child: CustomPaint(painter: _MountainPainter(mountain, _repaint)),
            ),
            if (!kReleaseMode)
              const Positioned(right: 8, bottom: 8, child: _FrameStats()),
          ],
        ),
      ),
    );
  }
}

class _Repaint extends ChangeNotifier {
  void now() => notifyListeners();
}

class _MountainPainter extends CustomPainter {
  _MountainPainter(this.mountain, Listenable repaint) : super(repaint: repaint);

  final Mountain mountain;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    mountain
      ..resize(size.width / _grain, size.height / _grain)
      ..scene.render(
        mountain.camera,
        canvas,
        viewport: Offset.zero & size,
        pixelRatio: 1 / _grain,
      );
  }

  @override
  bool shouldRepaint(_MountainPainter old) => old.mountain != mountain;
}

/// Images par seconde, puis temps de calcul et de dessin d'une image.
/// Absent en release.
class _FrameStats extends StatefulWidget {
  const _FrameStats();

  @override
  State<_FrameStats> createState() => _FrameStatsState();
}

class _FrameStatsState extends State<_FrameStats> {
  final _timings = <FrameTiming>[];
  String _text = '';

  @override
  void initState() {
    super.initState();
    SchedulerBinding.instance.addTimingsCallback(_onTimings);
  }

  void _onTimings(List<FrameTiming> timings) {
    _timings.addAll(timings);
    final span =
        _timings.last.timestampInMicroseconds(FramePhase.vsyncStart) -
        _timings.first.timestampInMicroseconds(FramePhase.vsyncStart);
    if (span < 2000000) return;
    double mean(Duration Function(FrameTiming) of) =>
        _timings.fold(0, (sum, t) => sum + of(t).inMicroseconds) /
        _timings.length /
        1000;
    final fps = (_timings.length - 1) * 1e6 / span;
    final build = mean((t) => t.buildDuration),
        raster = mean((t) => t.rasterDuration);
    _timings.clear();
    setState(
      () => _text =
          '${fps.round()} i/s · ${build.toStringAsFixed(1)} + '
          '${raster.toStringAsFixed(1)} ms',
    );
  }

  @override
  void dispose() {
    SchedulerBinding.instance.removeTimingsCallback(_onTimings);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: KairnoColors.ink,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      child: Text(_text, style: const TextStyle(fontSize: 12)),
    ),
  );
}
