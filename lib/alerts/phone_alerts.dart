import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show AppLifecycleListener;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../theme.dart';
import 'alerts.dart';

/// Les notifications d'Android et d'iPhone. C'est le téléphone qui les garde et
/// les montre à l'heure : l'appli peut être fermée.
class PhoneAlerts extends Alerts {
  PhoneAlerts() {
    _lifecycle = AppLifecycleListener(onResume: _check);
  }

  static bool get isSupported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  final _plugin = FlutterLocalNotificationsPlugin();
  late final AppLifecycleListener _lifecycle;
  late final Future<void> _ready = _start();
  void Function(AlertKind kind)? _open;
  bool _disposed = false;

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation();
  IOSFlutterLocalNotificationsPlugin? get _ios =>
      _plugin.resolvePlatformSpecificImplementation();

  Future<void> _start() async {
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_notification'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
      onDidReceiveNotificationResponse: _opened,
    );
    await _check();
  }

  Future<void> _check() async {
    final allowed =
        await _android?.areNotificationsEnabled() ??
        (await _ios?.checkPermissions())?.isEnabled ??
        true;
    if (!_disposed) this.allowed.value = allowed;
  }

  @override
  Future<bool> ask() async {
    await _ready;
    await _android?.requestNotificationsPermission();
    await _ios?.requestPermissions(alert: true, sound: true);
    await _check();
    return allowed.value;
  }

  @override
  Future<void> openSettings() async {
    await _ready;
    await _plugin.openAppNotificationSettings();
  }

  @override
  Future<void> onOpen(void Function(AlertKind kind) open) async {
    _open = open;
    await _ready;
    final launch = await _plugin.getNotificationAppLaunchDetails();
    final response = launch?.notificationResponse;
    if ((launch?.didNotificationLaunchApp ?? false) && response != null) {
      _opened(response);
    }
  }

  void _opened(NotificationResponse response) {
    final kind = AlertKind.values.asNameMap()[response.payload];
    if (kind != null) _open?.call(kind);
  }

  @override
  Future<void> clear() async {
    await _ready;
    await _plugin.cancelAllPendingNotifications();
  }

  @override
  Future<void> schedule(Alert alert) async {
    await _ready;
    // L'heure a pu passer pendant que l'appli s'ouvrait.
    if (!alert.at.isAfter(DateTime.now())) return;
    final timer = alert.kind == AlertKind.timer;
    if (timer) await _showCountdown(alert);
    await _plugin.zonedSchedule(
      id: alert.id,
      title: alert.title,
      body: alert.body,
      payload: alert.kind.name,
      // Un instant précis : pas besoin de connaître le fuseau.
      scheduledDate: tz.TZDateTime.from(alert.at, tz.UTC),
      androidScheduleMode: timer
          ? AndroidScheduleMode.alarmClock
          : AndroidScheduleMode.exactAllowWhileIdle,
      notificationDetails: NotificationDetails(
        android: timer ? _timerDetails : _reminderDetails,
        iOS: const DarwinNotificationDetails(presentSound: true),
      ),
    );
  }

  static const _reminderDetails = AndroidNotificationDetails(
    'rappels',
    'Rappels',
    channelDescription: 'À l’heure choisie pour chaque habitude',
    importance: Importance.high,
    priority: Priority.high,
    category: AndroidNotificationCategory.reminder,
    color: KairnoColors.fire,
  );

  /// Avec la sonnerie et le volume du réveil : s'entend dans une poche.
  static const _timerDetails = AndroidNotificationDetails(
    'minuteur',
    'Fin du minuteur',
    channelDescription: 'Sonne quand le temps est écoulé',
    importance: Importance.max,
    priority: Priority.max,
    category: AndroidNotificationCategory.alarm,
    audioAttributesUsage: AudioAttributesUsage.alarm,
    sound: UriAndroidNotificationSound('content://settings/system/alarm_alert'),
    color: KairnoColors.fire,
  );

  /// Le compte à rebours, visible écran verrouillé. Android le fait défiler
  /// lui-même, puis le retire.
  Future<void> _showCountdown(Alert alert) async {
    if (_android == null) return;
    await _plugin.show(
      id: alert.id + 1,
      title: alert.title,
      body: 'Range ton téléphone, il grimpe sans toi.',
      payload: alert.kind.name,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          'marche',
          'Minuteur en cours',
          channelDescription: 'Le temps qui reste',
          importance: Importance.low,
          priority: Priority.low,
          category: AndroidNotificationCategory.stopwatch,
          ongoing: true,
          autoCancel: false,
          onlyAlertOnce: true,
          when: alert.at.millisecondsSinceEpoch,
          usesChronometer: true,
          chronometerCountDown: true,
          timeoutAfter: alert.at.difference(DateTime.now()).inMilliseconds,
          color: KairnoColors.fire,
        ),
      ),
    );
  }

  @override
  Future<void> cancel(Alert alert, {required bool rung}) async {
    await _ready;
    if (!rung) await _plugin.cancel(id: alert.id);
    if (alert.kind == AlertKind.timer) await _plugin.cancel(id: alert.id + 1);
  }

  @override
  void dispose() {
    _disposed = true;
    _lifecycle.dispose();
    super.dispose();
  }
}
