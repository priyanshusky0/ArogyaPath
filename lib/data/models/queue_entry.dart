/// How the person reached the van.
enum PatientType {
  walkIn('Walk-in'),
  booked('Booked');

  const PatientType(this.label);

  final String label;
}

/// Where someone is in today's queue.
enum QueueStatus {
  waiting('Waiting'),
  completed('Completed'),
  noShow('No show'),
  emergency('Emergency');

  const QueueStatus(this.label);

  final String label;

  /// Whether this person is still expected to be seen.
  bool get isOpen =>
      this == QueueStatus.waiting || this == QueueStatus.emergency;
}

/// One registered patient and the token they were given.
///
/// Tokens are issued in order per shift and never reused, so the number on
/// someone's slip always matches the number called out.
class QueueEntry {
  const QueueEntry({
    required this.token,
    required this.name,
    required this.age,
    required this.gender,
    required this.phone,
    required this.type,
    required this.serviceId,
    required this.serviceName,
    required this.registeredAt,
    this.status = QueueStatus.waiting,
  });

  /// Displayed on the slip, e.g. `A-07`.
  final String token;

  final String name;
  final int age;
  final String gender;
  final String phone;
  final PatientType type;
  final String serviceId;
  final String serviceName;
  final DateTime registeredAt;
  final QueueStatus status;

  QueueEntry copyWith({QueueStatus? status}) => QueueEntry(
    token: token,
    name: name,
    age: age,
    gender: gender,
    phone: phone,
    type: type,
    serviceId: serviceId,
    serviceName: serviceName,
    registeredAt: registeredAt,
    status: status ?? this.status,
  );

  /// `28 years, Female`
  String get personLine => '$age years, $gender';
}
