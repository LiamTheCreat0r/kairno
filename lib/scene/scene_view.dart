import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../day/day_controller.dart';
import '../theme.dart';
import 'scene_bridge.dart';

/// La montagne, dans une WebView. Se met en pause quand l'appli est masquée.
class SceneView extends StatefulWidget {
  const SceneView({super.key, required this.day});

  final DayController day;

  @override
  State<SceneView> createState() => _SceneViewState();
}

class _SceneViewState extends State<SceneView> {
  late final WebViewController _web;
  late final SceneBridge _bridge;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _web = WebViewController();
    _bridge = SceneBridge(widget.day, _runJs, measure: !kReleaseMode);
    _lifecycle = AppLifecycleListener(
      onHide: _bridge.pause,
      onShow: _bridge.resume,
    );
    _load();
  }

  Future<void> _load() async {
    await _web.setJavaScriptMode(JavaScriptMode.unrestricted);
    await _web.setBackgroundColor(KairnoColors.ink);
    // Avant le chargement : la page poste « ready » dès qu'elle s'exécute.
    await _web.addJavaScriptChannel(
      SceneBridge.channel,
      onMessageReceived: (message) {
        if (mounted) _bridge.handleMessage(message.message);
      },
    );
    await _web.loadFlutterAsset('assets/scene/index.html');
  }

  Future<void> _runJs(String js) async {
    try {
      await _web.runJavaScript(js);
    } on Object catch (e) {
      debugPrint('Scène : échec de « $js » : $e');
    }
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _bridge.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        WebViewWidget(controller: _web),
        ValueListenableBuilder(
          valueListenable: _bridge.error,
          builder: (context, error, _) => error == null
              ? const SizedBox.shrink()
              : const ColoredBox(
                  color: KairnoColors.ink,
                  child: Center(
                    child: Padding(
                      padding: EdgeInsets.all(32),
                      child: Text(
                        'La montagne ne peut pas s’afficher ici. '
                        'Tes objectifs restent disponibles.',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ),
        ),
        if (_bridge.measure)
          Positioned(
            right: 8,
            bottom: 8,
            child: ValueListenableBuilder(
              valueListenable: _bridge.stats,
              builder: (context, stats, _) => stats == null
                  ? const SizedBox.shrink()
                  : ColoredBox(
                      color: KairnoColors.ink,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        child: Text(
                          '${stats.fps.round()} i/s · '
                          '${stats.cpuMs.toStringAsFixed(1)} ms',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                    ),
            ),
          ),
      ],
    );
  }
}
