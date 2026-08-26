/// The state of one piece of kit on the van.
///
/// Four states rather than a tick box, because "we have it" and "we have
/// almost none left" lead to very different decisions at the next stop.
enum EquipmentStatus {
  available('Available'),
  lowStock('Low stock'),
  notAvailable('Not available'),
  underMaintenance('Under maintenance');

  const EquipmentStatus(this.label);

  final String label;

  /// Whether the van can still offer services that depend on this.
  bool get isUsable =>
      this == EquipmentStatus.available || this == EquipmentStatus.lowStock;
}

/// What the equipment belongs to, used to group the list on screen.
enum EquipmentGroup {
  diagnostic('Diagnostic equipment'),
  medicines('Medicines'),
  consumables('Consumables'),
  connectivity('Connectivity');

  const EquipmentGroup(this.label);

  final String label;
}

/// One item the operator confirms before and during a shift.
class EquipmentItem {
  const EquipmentItem({
    required this.id,
    required this.name,
    required this.group,
    this.status = EquipmentStatus.available,
  });

  final String id;
  final String name;
  final EquipmentGroup group;
  final EquipmentStatus status;

  EquipmentItem copyWith({EquipmentStatus? status}) => EquipmentItem(
    id: id,
    name: name,
    group: group,
    status: status ?? this.status,
  );
}
