import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/readiness_check.dart';

/// How the route is running right now.
enum RouteState {
  /// Duty has started but the operator has not begun moving yet.
  notStarted,

  /// Broadcasting position and working through the stops.
  running,

  /// Held at the current stop. The public app still shows the van, but it is
  /// not advancing.
  paused,

  /// Finished for the day. The van is no longer on the public map.
  ended,
}

/// The operator's shift, from the pre-duty check through to the final report.
///
/// Everything the operator does during a day lives here, because it all has
/// the same lifetime: it begins when duty starts and is cleared when the
/// shift is signed off. Location sharing is tied to duty and never runs in the
/// background, so ending duty is what stops it.
class DutyStore extends ChangeNotifier {
  // ------------------------------------------------------------ readiness
  final Set<String> _readinessDone = {};

  bool isReadinessChecked(String id) => _readinessDone.contains(id);

  int get readinessDoneCount => _readinessDone.length;
  int get readinessTotal => ReadinessItem.all.length;

  /// Duty cannot start until every line is confirmed. The whole point of the
  /// check is that it is not skippable.
  bool get isReady => _readinessDone.length == ReadinessItem.all.length;

  void toggleReadiness(String id) {
    if (!_readinessDone.remove(id)) _readinessDone.add(id);
    notifyListeners();
  }

  void setAllReadiness(bool done) {
    _readinessDone
      ..clear()
      ..addAll(done ? ReadinessItem.all.map((i) => i.id) : const <String>[]);
    notifyListeners();
  }

  // ----------------------------------------------------------------- duty
  bool _onDuty = false;
  DateTime? _startedAt;
  DateTime? _endedAt;
  Timer? _ticker;

  bool get onDuty => _onDuty;
  DateTime? get startedAt => _startedAt;
  DateTime? get endedAt => _endedAt;

  /// The van only appears on the public map while it is on duty and the route
  /// has not been ended.
  bool get sharingLocation => _onDuty && _routeState != RouteState.ended;

  Duration get elapsed {
    if (_startedAt == null) return Duration.zero;
    return (_endedAt ?? DateTime.now()).difference(_startedAt!);
  }

  String get elapsedLabel {
    final d = elapsed;
    final hours = d.inHours;
    final minutes = d.inMinutes.remainder(60);
    if (hours == 0) return '$minutes min';
    return '${hours}h ${minutes}m';
  }

  void startDuty() {
    if (_onDuty || !isReady) return;
    _onDuty = true;
    _startedAt = DateTime.now();
    _endedAt = null;
    _routeState = RouteState.running;
    // Keeps the elapsed time on screen honest without a rebuild storm.
    _ticker = Timer.periodic(const Duration(seconds: 30), (_) {
      if (_onDuty) notifyListeners();
    });
    notifyListeners();
  }

  void endDuty() {
    if (!_onDuty) return;
    _onDuty = false;
    _endedAt = DateTime.now();
    _routeState = RouteState.ended;
    _ticker?.cancel();
    _ticker = null;
    notifyListeners();
  }

  /// Clears the day so the next shift starts clean.
  void resetShift() {
    _onDuty = false;
    _startedAt = null;
    _endedAt = null;
    _routeState = RouteState.notStarted;
    _currentStopIndex = 0;
    _readinessDone.clear();
    _pausedServiceIds.clear();
    _serviceHours.clear();
    _serviceCapacity.clear();
    _publishedAt = null;
    _servicesDirty = false;
    _reportSubmitted = false;
    _reportNotes = '';
    _ticker?.cancel();
    _ticker = null;
    notifyListeners();
  }

  // ---------------------------------------------------------------- route
  RouteState _routeState = RouteState.notStarted;
  int _currentStopIndex = 0;
  int _stopCount = 0;

  RouteState get routeState => _routeState;
  int get currentStopIndex => _currentStopIndex;
  int get stopCount => _stopCount;
  bool get isRouteRunning => _routeState == RouteState.running;
  bool get isRoutePaused => _routeState == RouteState.paused;
  bool get isRouteEnded => _routeState == RouteState.ended;

  /// How far through today's stops, for the shift report.
  int get stopsCovered => _stopCount == 0 ? 0 : _currentStopIndex + 1;

  /// Tells the store how many stops today's route has, so it can clamp.
  void setRouteLength(int count) {
    if (_stopCount == count) return;
    _stopCount = count;
    if (_currentStopIndex >= count) _currentStopIndex = count - 1;
  }

  void pauseRoute() {
    if (_routeState != RouteState.running) return;
    _routeState = RouteState.paused;
    notifyListeners();
  }

  void resumeRoute() {
    if (_routeState != RouteState.paused) return;
    _routeState = RouteState.running;
    notifyListeners();
  }

  void endRoute() {
    if (_routeState == RouteState.ended) return;
    _routeState = RouteState.ended;
    notifyListeners();
  }

  void goToStop(int index) {
    if (index < 0 || (_stopCount > 0 && index >= _stopCount)) return;
    _currentStopIndex = index;
    notifyListeners();
  }

  void nextStop() => goToStop(_currentStopIndex + 1);

  // ------------------------------------------------------------- services
  /// Services the operator has marked as not running today.
  final Set<String> _pausedServiceIds = {};

  /// Operator overrides for today only, keyed by service id.
  final Map<String, (String start, String end)> _serviceHours = {};
  final Map<String, int> _serviceCapacity = {};

  DateTime? _publishedAt;

  Set<String> get pausedServiceIds => Set.unmodifiable(_pausedServiceIds);

  /// When today's list was last pushed to the public app.
  DateTime? get publishedAt => _publishedAt;

  /// Changes the operator has made but not published.
  bool _servicesDirty = false;
  bool get hasUnpublishedChanges => _servicesDirty;

  bool isServicePaused(String serviceId) =>
      _pausedServiceIds.contains(serviceId);

  void toggleService(String serviceId) {
    if (!_pausedServiceIds.remove(serviceId)) {
      _pausedServiceIds.add(serviceId);
    }
    _servicesDirty = true;
    notifyListeners();
  }

  /// Today's hours for a service, falling back to its scheduled ones.
  (String, String) hoursFor(String serviceId, String start, String end) =>
      _serviceHours[serviceId] ?? (start, end);

  void setHours(String serviceId, String start, String end) {
    _serviceHours[serviceId] = (start, end);
    _servicesDirty = true;
    notifyListeners();
  }

  /// Today's capacity for a service, falling back to its usual one.
  int capacityFor(String serviceId, int scheduled) =>
      _serviceCapacity[serviceId] ?? scheduled;

  void setCapacity(String serviceId, int capacity) {
    _serviceCapacity[serviceId] = capacity.clamp(0, 999);
    _servicesDirty = true;
    notifyListeners();
  }

  /// Pushes the list to the public app. Nothing leaves the phone yet, so this
  /// marks the moment the operator said the list was right.
  void publishServices() {
    _publishedAt = DateTime.now();
    _servicesDirty = false;
    notifyListeners();
  }

  /// Marks every service as not running, at the end of a shift.
  void closeAllServices(Iterable<String> serviceIds) {
    _pausedServiceIds.addAll(serviceIds);
    _servicesDirty = false;
    notifyListeners();
  }

  // --------------------------------------------------------------- report
  bool _reportSubmitted = false;
  String _reportNotes = '';

  bool get isReportSubmitted => _reportSubmitted;
  String get reportNotes => _reportNotes;

  void submitReport(String notes) {
    _reportNotes = notes;
    _reportSubmitted = true;
    notifyListeners();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }
}
