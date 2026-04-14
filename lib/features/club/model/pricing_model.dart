// ─── Weekday Pricing ──────────────────────────────────────────────────────────

class WeekdayPricing {
  final String id;
  final int dayOfWeek; // 0 = Saturday, 1 = Sunday … 6 = Friday
  final String startTime;
  final String endTime;
  final double percent; // 1.0 = 100%  |  0.5 = 50%

  const WeekdayPricing({
    required this.id,
    required this.dayOfWeek,
    required this.startTime,
    required this.endTime,
    required this.percent,
  });

  factory WeekdayPricing.fromJson(Map<String, dynamic> j) => WeekdayPricing(
    id: j['id'] as String,
    dayOfWeek: j['day_of_week'] as int,
    startTime: j['start_time'] as String,
    endTime: j['end_time'] as String,
    percent: double.parse(j['percent'].toString()),
  );

  // 0 = Saturday per API convention
  static const _dayNames = [
    'Saturday', // 0
    'Sunday', // 1
    'Monday', // 2
    'Tuesday', // 3
    'Wednesday', // 4
    'Thursday', // 5
    'Friday', // 6
  ];

  String get dayName => _dayNames[dayOfWeek.clamp(0, 6)];
  String get timeRange =>
      '${startTime.substring(0, 5)} – ${endTime.substring(0, 5)}';
  String get displayPercent => '+${(percent * 100).toStringAsFixed(0)}%';
}

// ─── Date Pricing ─────────────────────────────────────────────────────────────

class DatePricing {
  final String id;
  final String date; // "2026-03-28"
  final String startTime;
  final String endTime;
  final double percent;

  const DatePricing({
    required this.id,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.percent,
  });

  factory DatePricing.fromJson(Map<String, dynamic> j) => DatePricing(
    id: j['id'] as String,
    date: j['date'] as String,
    startTime: j['start_time'] as String,
    endTime: j['end_time'] as String,
    percent: double.parse(j['percent'].toString()),
  );

  String get timeRange =>
      '${startTime.substring(0, 5)} – ${endTime.substring(0, 5)}';
  String get displayPercent => '+${(percent * 100).toStringAsFixed(0)}%';

  String get displayDate {
    try {
      final parts = date.split('-');
      const months = [
        '',
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec',
      ];
      return '${parts[2]} ${months[int.parse(parts[1])]} ${parts[0]}';
    } catch (_) {
      return date;
    }
  }
}
