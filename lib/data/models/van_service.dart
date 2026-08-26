import 'service_category.dart';

/// One service a van is offering today, with the window it runs in and how
/// much of its capacity is already taken.
class VanService {
  const VanService({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.startTime,
    required this.endTime,
    required this.capacity,
    required this.seenToday,
    this.isFree = true,
    this.isConfidential = false,
  });

  final String id;
  final String name;
  final ServiceCategory category;
  final String description;

  /// 24-hour clock, e.g. `09:00`.
  final String startTime;
  final String endTime;

  /// How many people this service can see in a day, and how many it already
  /// has. This is operational information the operator updates — the app does
  /// not reserve places, it only reports what is left.
  final int capacity;
  final int seenToday;

  final bool isFree;

  /// Handled privately — HIV testing and counselling, for example.
  final bool isConfidential;

  int get remaining => (capacity - seenToday).clamp(0, capacity);
  bool get isFull => remaining == 0;

  /// `9:00 AM – 2:00 PM`
  String get timeWindow => '${formatTime(startTime)} – ${formatTime(endTime)}';

  /// Turns a 24-hour `HH:mm` into something readable — `14:00` to `2:00 PM`.
  static String formatTime(String time) {
    final parts = time.split(':');
    final int hour = int.tryParse(parts.first) ?? 0;
    final String minute = parts.length > 1 ? parts[1] : '00';
    final String suffix = hour >= 12 ? 'PM' : 'AM';
    final int shown = hour % 12 == 0 ? 12 : hour % 12;
    return '$shown:$minute $suffix';
  }
}
