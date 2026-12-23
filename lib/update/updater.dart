import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show AppLifecycleListener;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../day/day_controller.dart';
import 'android_updates.dart';
import 'release.dart';

enum UpdateStep {
  /// Rien à proposer.
  none,
  ready,

  /// Android veut d'abord un accord, à donner dans ses réglages.
  needsPermission,
  downloading,

  /// Android affiche sa demande. S'il installe, il ferme l'appli.
  confirming,
  downloadFailed,
  installFailed,
}

/// Ce que l'appli demande au téléphone et à GitHub.
abstract class Updates {
  /// L'architecture, telle qu'Android la nomme.
  String get abi;

  /// La dernière réponse de GitHub, et quand elle est arrivée.
  Future<(String body, DateTime at)?> remembered();

  /// Interroge GitHub et retient la réponse.
  Future<String> fetch();

  /// Efface les APK qui ne servent plus.
  Future<void> clean({Release? keep});

  Future<bool> canInstall();
  Future<void> openSettings();

  Future<void> download(
    Release release, {
    required void Function(double progress) onProgress,
  });

  /// Faux si l'utilisateur a renoncé. Une installation réussie ferme l'appli.
  Future<bool> install(Release release);
}

/// Le numéro donné par l'action GitHub. Absent d'un APK compilé à la main :
/// celui-là ne propose rien, pour ne pas écraser un travail en cours.
const _build = int.fromEnvironment('KAIRNO_BUILD');

/// Null quand l'appli ne se met pas à jour seule. Jamais en release : Google Play
/// l'interdit aux applis qu'il distribue.
final updaterProvider = Provider<Updater?>((ref) {
  if (!kProfileMode || _build == 0) return null;
  final updates = AndroidUpdates.forThisPhone();
  if (updates == null) return null;
  final updater = Updater(updates, build: _build, now: ref.watch(clockProvider))
    ..check();
  ref.onDispose(updater.dispose);
  return updater;
});

/// Cherche une version plus récente, et l'installe si on le demande.
class Updater extends ChangeNotifier {
  Updater(this._updates, {required this.build, required this._now}) {
    _lifecycle = AppLifecycleListener(onResume: _resumed);
  }

  static const _patience = Duration(hours: 6);

  final Updates _updates;
  final int build;
  final DateTime Function() _now;
  late final AppLifecycleListener _lifecycle;

  Release? _release;
  bool _checking = false;
  bool _disposed = false;

  /// Change à chaque essai : la fin d'un essai abandonné ne compte plus.
  int _attempt = 0;

  UpdateStep get step => _step;
  UpdateStep _step = UpdateStep.none;

  /// De 0 à 1, pendant le téléchargement.
  double get progress => _progress;
  double _progress = 0;

  bool get _busy =>
      _step == UpdateStep.downloading || _step == UpdateStep.confirming;

  /// Au plus une question à GitHub toutes les six heures. Sans réseau, on n'en
  /// dit rien : l'appli marche très bien sans.
  Future<void> check() async {
    if (_checking || _busy) return;
    _checking = true;
    try {
      final body = await _recentAnswer() ?? await _updates.fetch();
      if (_disposed || _busy) return;
      final release = readRelease(body, abi: _updates.abi);
      final newer = release != null && release.build > build;
      _release = newer ? release : null;
      if (!newer) {
        _go(UpdateStep.none);
      } else if (_step == UpdateStep.none) {
        _go(UpdateStep.ready);
      }
      await _updates.clean(keep: _release);
    } catch (_) {
      // On réessaiera à la prochaine ouverture.
    } finally {
      _checking = false;
    }
  }

  Future<String?> _recentAnswer() async {
    final last = await _updates.remembered();
    if (last == null) return null;
    final age = _now().difference(last.$2);
    return !age.isNegative && age < _patience ? last.$1 : null;
  }

  /// Télécharge, puis laisse Android demander confirmation.
  Future<void> start() async {
    final release = _release;
    if (release == null || _step == UpdateStep.downloading) return;
    final attempt = ++_attempt;
    bool current() => !_disposed && attempt == _attempt;

    var failure = UpdateStep.installFailed;
    try {
      final allowed = await _updates.canInstall();
      if (!current()) return;
      if (!allowed) return _go(UpdateStep.needsPermission);

      failure = UpdateStep.downloadFailed;
      _progress = 0;
      _go(UpdateStep.downloading);
      await _updates.download(
        release,
        onProgress: (progress) {
          // Une image par centième suffit.
          if (!current() || progress - _progress < 0.01) return;
          _progress = progress;
          notifyListeners();
        },
      );
      if (!current()) return;

      failure = UpdateStep.installFailed;
      _go(UpdateStep.confirming);
      final accepted = await _updates.install(release);
      if (current() && !accepted) _go(UpdateStep.ready);
    } catch (_) {
      if (current()) _go(failure);
    }
  }

  Future<void> openSettings() async {
    try {
      await _updates.openSettings();
    } catch (_) {
      if (!_disposed) _go(UpdateStep.installFailed);
    }
  }

  Future<void> _resumed() async {
    if (_step != UpdateStep.needsPermission) return check();
    // De retour des réglages : si c'est accordé, on continue.
    try {
      if (await _updates.canInstall() && !_disposed) await start();
    } catch (_) {
      // La ligne reste là, avec son bouton.
    }
  }

  void _go(UpdateStep step) {
    if (_step == step) return;
    _step = step;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _lifecycle.dispose();
    super.dispose();
  }
}
