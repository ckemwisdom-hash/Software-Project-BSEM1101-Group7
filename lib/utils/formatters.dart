// Formatting helpers carried over from the Assignment 1 console prototype.

String two(int n) => n.toString().padLeft(2, '0');

String fmtDate(DateTime d) => '${d.year}-${two(d.month)}-${two(d.day)}';

String fmtTime(DateTime d) => '${two(d.hour)}:${two(d.minute)}';

String fmtDateTime(DateTime d) => '${fmtDate(d)} ${fmtTime(d)}';

String money(double v) => 'NLe ${v.toStringAsFixed(2)}';

/// Whole days from today until [d] (negative when [d] is in the past).
int daysUntil(DateTime d) {
  final now = DateTime.now();
  final today = DateTime.utc(now.year, now.month, now.day);
  final target = DateTime.utc(d.year, d.month, d.day);
  return target.difference(today).inDays;
}
