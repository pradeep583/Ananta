// Calendar helpers. Pure Dart. A "day" is the local date, written yyyy-mm-dd.
String dayKey(DateTime time) =>
    '${time.year.toString().padLeft(4, '0')}-${time.month.toString().padLeft(2, '0')}-${time.day.toString().padLeft(2, '0')}';

DateTime parseDay(String key) => DateTime.parse(key);

/// Weeks start on Monday.
String weekStartKey(DateTime time) => dayKey(DateTime(time.year, time.month, time.day - (time.weekday - 1)));

bool inSameWeek(String day, DateTime now) => weekStartKey(parseDay(day)) == weekStartKey(now);

const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

/// "Fri 11 Dec", with the year added when it is not this year.
String dayName(String day, DateTime now) {
  final d = parseDay(day);
  final text = '${_weekdays[d.weekday - 1]} ${d.day} ${_months[d.month - 1]}';
  return d.year == now.year ? text : '$text ${d.year}';
}
