import '../../l10n/app_localizations.dart';

/// Where a stop sits relative to the van right now.
enum RouteStopState { completed, current, upcoming }

/// A scheduled halt on a van's route for the day.
class RouteStop {
  const RouteStop({
    required this.name,
    required this.area,
    required this.latitude,
    required this.longitude,
    required this.arrivalTime,
    required this.departureTime,
    required this.state,
  });

  final String name;
  final String area;
  final double latitude;
  final double longitude;

  /// 24-hour clock, e.g. `11:30`.
  final String arrivalTime;
  final String departureTime;

  final RouteStopState state;
}

extension RouteStopStateX on RouteStopState {
  String label(AppText t) => switch (this) {
    RouteStopState.completed => t.stopDone,
    RouteStopState.current => t.stopHereNow,
    RouteStopState.upcoming => t.stopNext,
  };
}
