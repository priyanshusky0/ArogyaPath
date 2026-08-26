import '../mock/mock_awareness.dart';
import '../mock/mock_emergency_contacts.dart';
import '../models/awareness_topic.dart';
import '../models/emergency_contact.dart';

/// Awareness articles and helpline numbers.
///
/// This content is static and ships with the app on purpose: someone looking
/// up HIV information may be doing it on a borrowed phone, on a weak
/// connection, and would rather not leave a trail of network requests.
class ContentRepository {
  const ContentRepository();

  List<AwarenessTopic> awarenessTopics() => MockAwareness.all();

  List<AwarenessTopic> hivJourney() => MockAwareness.hivJourney();

  AwarenessTopic? topicById(String id) => MockAwareness.byId(id);

  List<EmergencyContact> emergencyContacts() => MockEmergencyContacts.all();

  /// Helplines grouped the way the emergency screen shows them.
  Map<EmergencyKind, List<EmergencyContact>> emergencyByKind() {
    final map = <EmergencyKind, List<EmergencyContact>>{};
    for (final contact in MockEmergencyContacts.all()) {
      map.putIfAbsent(contact.kind, () => []).add(contact);
    }
    return map;
  }
}
