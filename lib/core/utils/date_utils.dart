class D {
  static String ymd(DateTime d) => d.toIso8601String().substring(0, 10);
  static DateTime startOfWeek(DateTime d) {
    final dow = d.weekday % 7; // 0=Sun
    return DateTime(d.year, d.month, d.day).subtract(Duration(days: dow));
  }
  static List<String> weekDays(DateTime start) =>
      List.generate(7, (i) => ymd(start.add(Duration(days: i))));
}