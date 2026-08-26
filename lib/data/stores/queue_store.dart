import 'package:flutter/foundation.dart';

import '../models/queue_entry.dart';

/// Today's patients, in the order they were registered.
///
/// Tokens run in one sequence per shift and are never reused, so the number
/// on someone's slip is always the number called. Emergencies are the one
/// thing that jumps the queue, and they do it without renumbering anyone:
/// the order changes, the tokens do not.
class QueueStore extends ChangeNotifier {
  final List<QueueEntry> _entries = [];
  int _lastToken = 0;

  List<QueueEntry> get entries => List.unmodifiable(_entries);

  /// Waiting and emergency, emergencies first, then in token order. This is
  /// the order people are actually seen in.
  List<QueueEntry> get waiting {
    final open = _entries.where((e) => e.status.isOpen).toList()
      ..sort((a, b) {
        final aUrgent = a.status == QueueStatus.emergency;
        final bUrgent = b.status == QueueStatus.emergency;
        if (aUrgent != bUrgent) return aUrgent ? -1 : 1;
        return a.registeredAt.compareTo(b.registeredAt);
      });
    return List.unmodifiable(open);
  }

  /// Who the van should be seeing right now.
  QueueEntry? get current => waiting.isEmpty ? null : waiting.first;

  int get registeredCount => _entries.length;
  int get waitingCount => waiting.length;
  int get completedCount =>
      _entries.where((e) => e.status == QueueStatus.completed).length;
  int get noShowCount =>
      _entries.where((e) => e.status == QueueStatus.noShow).length;
  int get emergencyCount =>
      _entries.where((e) => e.status == QueueStatus.emergency).length;

  /// The next token, shown before registering so the operator can read it out
  /// as they write the slip.
  String get nextToken => _format(_lastToken + 1);

  static String _format(int n) => 'A-${n.toString().padLeft(2, '0')}';

  /// Registers someone and returns the entry, so the screen can show the
  /// token that was just issued.
  QueueEntry register({
    required String name,
    required int age,
    required String gender,
    required String phone,
    required PatientType type,
    required String serviceId,
    required String serviceName,
    bool isEmergency = false,
  }) {
    _lastToken++;
    final entry = QueueEntry(
      token: _format(_lastToken),
      name: name,
      age: age,
      gender: gender,
      phone: phone,
      type: type,
      serviceId: serviceId,
      serviceName: serviceName,
      registeredAt: DateTime.now(),
      status: isEmergency ? QueueStatus.emergency : QueueStatus.waiting,
    );
    _entries.add(entry);
    notifyListeners();
    return entry;
  }

  void setStatus(String token, QueueStatus status) {
    final index = _entries.indexWhere((e) => e.token == token);
    if (index == -1 || _entries[index].status == status) return;
    _entries[index] = _entries[index].copyWith(status: status);
    notifyListeners();
  }

  /// Clears the day. Called when a shift ends.
  void reset() {
    _entries.clear();
    _lastToken = 0;
    notifyListeners();
  }
}
