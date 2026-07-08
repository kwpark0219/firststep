const monthNames = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

const weekdayAbbreviations = [
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

String formatLongDate(DateTime date) {
  return '${monthNames[date.month - 1]} ${date.day}, ${date.year}';
}

String formatShortDate(DateTime date) {
  final weekday = weekdayAbbreviations[date.weekday - 1];
  final month = monthNames[date.month - 1].substring(0, 3);
  return '$weekday, $month ${date.day}';
}
