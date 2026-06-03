import 'package:dio/dio.dart';
import '../network/api_client.dart';
import '../constants/api_constants.dart';

class CalendarEvent {
  final String type; // 'task' | 'mentoring'
  final String id;
  final String title;
  final String date; // yyyy-MM-dd

  const CalendarEvent({
    required this.type,
    required this.id,
    required this.title,
    required this.date,
  });

  factory CalendarEvent.fromJson(Map<String, dynamic> json) => CalendarEvent(
        type: json['type'] ?? '',
        id: json['id']?.toString() ?? '',
        title: json['title'] ?? '',
        date: (json['date'] ?? '').toString().length >= 10
            ? (json['date'] ?? '').toString().substring(0, 10)
            : (json['date'] ?? '').toString(),
      );

  /// Human-readable date: "13 November 2026"
  String get formattedDate {
    if (date.isEmpty) return '';
    try {
      final dt = DateTime.parse(date);
      const months = [
        '', 'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
        'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
      ];
      return '${dt.day} ${months[dt.month]} ${dt.year}';
    } catch (_) {
      return date;
    }
  }

  /// Parsed DateTime (UTC midnight). Returns epoch on parse failure.
  DateTime get dateTime {
    try {
      return DateTime.parse(date);
    } catch (_) {
      return DateTime.fromMillisecondsSinceEpoch(0);
    }
  }
}

class CalendarService {
  final _client = ApiClient();

  /// Returns events for the given [year] and [month].
  Future<List<CalendarEvent>> getEvents(int year, int month) async {
    try {
      final res = await _client.get(
        ApiConstants.calendar,
        queryParams: {
          'year': year.toString(),
          'month': month.toString().padLeft(2, '0'),
        },
      );
      final list = res.data as List? ?? [];
      return list.map((e) => CalendarEvent.fromJson(e)).toList();
    } on DioException {
      return [];
    }
  }

  /// Converts a list of events to a map: 'yyyy-MM-dd' → types (for dot display)
  static Map<String, List<String>> toEventMap(List<CalendarEvent> events) {
    final map = <String, List<String>>{};
    for (final e in events) {
      map.putIfAbsent(e.date, () => []).add(e.type);
    }
    return map;
  }
}
