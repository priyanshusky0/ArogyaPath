import '../models/emergency_contact.dart';

/// National helplines. These are the real, published numbers — the one place
/// in the MVP where mock data would be actively harmful.
class MockEmergencyContacts {
  const MockEmergencyContacts._();

  static List<EmergencyContact> all() => List.unmodifiable(_contacts);

  static List<EmergencyContact> byKind(EmergencyKind kind) =>
      _contacts.where((c) => c.kind == kind).toList();

  static const List<EmergencyContact> _contacts = [
    EmergencyContact(
      name: 'National emergency',
      number: '112',
      description: 'Police, fire and medical emergency, all in one number.',
      kind: EmergencyKind.emergency,
    ),
    EmergencyContact(
      name: 'Ambulance',
      number: '108',
      description: 'Free emergency ambulance across most of India.',
      kind: EmergencyKind.emergency,
    ),
    EmergencyContact(
      name: 'Pregnancy & newborn ambulance',
      number: '102',
      description: 'Free transport for pregnant women and newborn babies.',
      kind: EmergencyKind.women,
    ),
    EmergencyContact(
      name: 'National health helpline',
      number: '1075',
      description: 'Health advice, disease information and guidance.',
      kind: EmergencyKind.health,
    ),
    EmergencyContact(
      name: 'Medical advice helpline',
      number: '104',
      description: 'Talk to a health professional about symptoms and care.',
      kind: EmergencyKind.health,
    ),
    EmergencyContact(
      name: 'National AIDS helpline',
      number: '1097',
      description:
          'Free and confidential help on HIV: testing, treatment and support.',
      kind: EmergencyKind.hiv,
    ),
    EmergencyContact(
      name: 'Women helpline',
      number: '1091',
      description: 'Emergency support for women in distress.',
      kind: EmergencyKind.women,
    ),
    EmergencyContact(
      name: 'Childline',
      number: '1098',
      description: 'Help for children in need of care and protection.',
      kind: EmergencyKind.child,
    ),
    EmergencyContact(
      name: 'Tele-MANAS mental health',
      number: '14416',
      description: 'Free counselling for stress, anxiety and low mood.',
      kind: EmergencyKind.mental,
    ),
  ];
}
