/// The sections of the pre-duty check, in the order they are worked through.
enum ReadinessGroup {
  staff('Staff available', 'Who is on the van today'),
  equipment('Medical equipment', 'Kit needed to run today\'s services'),
  supplies('Medicines and consumables', 'Enough stock to see the day out'),
  connectivity('Internet and GPS', 'What the public app needs to see you'),
  confirm('Van ready', 'The last word before the shift starts');

  const ReadinessGroup(this.label, this.hint);

  final String label;
  final String hint;
}

/// One line the operator confirms before duty can start.
class ReadinessItem {
  const ReadinessItem({
    required this.id,
    required this.label,
    required this.group,
  });

  final String id;
  final String label;
  final ReadinessGroup group;

  /// The full checklist, grouped exactly as the operator workflow sets it out.
  ///
  /// Everything here has to be true before the van can accept anyone, so the
  /// list is deliberately short: each line is a thing that stops the van
  /// working if it is missing, not paperwork.
  static const List<ReadinessItem> all = [
    ReadinessItem(
      id: 'doctor',
      label: 'Doctor available',
      group: ReadinessGroup.staff,
    ),
    ReadinessItem(
      id: 'nurse',
      label: 'Nurse or health worker available',
      group: ReadinessGroup.staff,
    ),
    ReadinessItem(
      id: 'equipment',
      label: 'Equipment checked and working',
      group: ReadinessGroup.equipment,
    ),
    ReadinessItem(
      id: 'medicines',
      label: 'Medicines in stock',
      group: ReadinessGroup.supplies,
    ),
    ReadinessItem(
      id: 'consumables',
      label: 'Consumables in stock',
      group: ReadinessGroup.supplies,
    ),
    ReadinessItem(
      id: 'internet',
      label: 'Internet available',
      group: ReadinessGroup.connectivity,
    ),
    ReadinessItem(
      id: 'gps',
      label: 'GPS working',
      group: ReadinessGroup.connectivity,
    ),
    ReadinessItem(
      id: 'ready',
      label: 'Van ready to start services',
      group: ReadinessGroup.confirm,
    ),
  ];
}
