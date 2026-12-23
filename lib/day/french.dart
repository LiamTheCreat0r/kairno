/// Dates, heures et nombres écrits comme on les dit.
library;

const _weekdays = [
  'Lundi', 'Mardi', 'Mercredi', 'Jeudi', 'Vendredi', 'Samedi', 'Dimanche', //
];

const _months = [
  'janvier', 'février', 'mars', 'avril', 'mai', 'juin', 'juillet', //
  'août', 'septembre', 'octobre', 'novembre', 'décembre',
];

const _numbers = ['zéro', 'une', 'deux', 'trois', 'quatre', 'cinq'];

/// « Mardi 22 décembre », « Vendredi 1er janvier », ou sans le jour de la
/// semaine : « 22 décembre ».
String formatDate(DateTime date, {bool weekday = true}) =>
    '${weekday ? '${_weekdays[date.weekday - 1]} ' : ''}'
    '${date.day == 1 ? '1er' : date.day} ${_months[date.month - 1]}';

/// « mar. »
String formatShortWeekday(DateTime date) =>
    '${_weekdays[date.weekday - 1].substring(0, 3).toLowerCase()}.';

/// « 6 h 52 », « 21 h ».
String formatTime(DateTime time) => time.minute == 0
    ? '${time.hour}\u00A0h'
    : '${time.hour}\u00A0h\u00A0${time.minute.toString().padLeft(2, '0')}';

/// Des minutes depuis minuit : « 22 h ».
String formatMinutes(int minutes) => formatTime(DateTime(1, 1, 1, 0, minutes));

/// « 12:48 », « 1:05:00 ». Arrondi à la seconde du dessus : un minuteur de
/// 20 minutes commence à 20:00.
String formatCountdown(Duration left) {
  final seconds = (left.inMilliseconds / 1000).ceil();
  String two(int n) => n.toString().padLeft(2, '0');
  final hours = seconds ~/ 3600, minutes = seconds ~/ 60 % 60;
  return '${hours > 0 ? '$hours:${two(minutes)}' : minutes}'
      ':${two(seconds % 60)}';
}

/// Un nombre d'habitudes : « quatre », ou « 6 » au-delà de cinq.
String formatCount(int count) =>
    count < _numbers.length ? _numbers[count] : '$count';

/// « Tous les jours », « Lundi, jeudi ».
String formatWeekdays(Set<int> days) {
  if (days.length == 7) return 'Tous les jours';
  final names = [
    for (var day = 1; day <= 7; day++)
      if (days.contains(day)) _weekdays[day - 1].toLowerCase(),
  ];
  return capitalize(names.join(', '));
}

String capitalize(String text) =>
    text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);
