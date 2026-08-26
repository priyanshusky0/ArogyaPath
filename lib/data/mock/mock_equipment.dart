import '../models/equipment_item.dart';

/// The kit a mobile healthcare van carries.
///
/// Local mock data standing in for what an organisation would hold against
/// each van. Replacing this with a call to a real inventory later means
/// changing this file and nothing else.
class MockEquipment {
  const MockEquipment._();

  static List<EquipmentItem> all() => const [
    // ------------------------------------------------------- diagnostic
    EquipmentItem(
      id: 'eq-bp',
      name: 'BP monitor',
      group: EquipmentGroup.diagnostic,
    ),
    EquipmentItem(
      id: 'eq-glucometer',
      name: 'Glucometer',
      group: EquipmentGroup.diagnostic,
    ),
    EquipmentItem(
      id: 'eq-thermometer',
      name: 'Digital thermometer',
      group: EquipmentGroup.diagnostic,
    ),
    EquipmentItem(
      id: 'eq-pulse',
      name: 'Pulse oximeter',
      group: EquipmentGroup.diagnostic,
    ),
    EquipmentItem(
      id: 'eq-weighing',
      name: 'Weighing scale',
      group: EquipmentGroup.diagnostic,
    ),
    EquipmentItem(
      id: 'eq-hb',
      name: 'Haemoglobin test kit',
      group: EquipmentGroup.diagnostic,
    ),

    // -------------------------------------------------------- medicines
    EquipmentItem(
      id: 'eq-antibiotics',
      name: 'Antibiotics',
      group: EquipmentGroup.medicines,
    ),
    EquipmentItem(
      id: 'eq-antipyretics',
      name: 'Fever and pain relief',
      group: EquipmentGroup.medicines,
    ),
    EquipmentItem(
      id: 'eq-ors',
      name: 'ORS sachets',
      group: EquipmentGroup.medicines,
    ),
    EquipmentItem(
      id: 'eq-iron',
      name: 'Iron and folic acid',
      group: EquipmentGroup.medicines,
    ),
    EquipmentItem(
      id: 'eq-vaccines',
      name: 'Vaccines (cold chain)',
      group: EquipmentGroup.medicines,
    ),

    // ------------------------------------------------------ consumables
    EquipmentItem(
      id: 'eq-gloves',
      name: 'Gloves',
      group: EquipmentGroup.consumables,
    ),
    EquipmentItem(
      id: 'eq-syringes',
      name: 'Syringes and needles',
      group: EquipmentGroup.consumables,
    ),
    EquipmentItem(
      id: 'eq-dressing',
      name: 'Dressing and bandages',
      group: EquipmentGroup.consumables,
    ),
    EquipmentItem(
      id: 'eq-hiv-kits',
      name: 'HIV test kits',
      group: EquipmentGroup.consumables,
    ),
    EquipmentItem(
      id: 'eq-sanitiser',
      name: 'Sanitiser and disinfectant',
      group: EquipmentGroup.consumables,
    ),

    // ----------------------------------------------------- connectivity
    EquipmentItem(
      id: 'eq-internet',
      name: 'Mobile internet',
      group: EquipmentGroup.connectivity,
    ),
    EquipmentItem(
      id: 'eq-gps',
      name: 'GPS unit',
      group: EquipmentGroup.connectivity,
    ),
  ];
}
