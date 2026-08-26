import '../models/app_notification.dart';

/// The notification inbox.
///
/// These are the messages ArogyaPath would push once a backend exists:
/// a van arriving nearby, a service running today, a booking reminder and
/// the occasional health prompt.
class MockNotifications {
  const MockNotifications._();

  static List<AppNotification> seed() => List.of(_seed);

  static const List<AppNotification> _seed = [
    AppNotification(
      id: 'n1',
      title: 'A healthcare van is near you',
      body:
          'Mobile Health Unit 14 is at Seelampur Metro Gate 2 until 2:00 PM. '
          'Free HIV testing and general check-up.',
      kind: NotificationKind.vanNearby,
      timeAgo: '12 min ago',
      vanId: 'DL-MHV-014',
    ),
    AppNotification(
      id: 'n2',
      title: 'Free HIV testing tomorrow',
      body:
          'A testing van comes to Jamia Nagar tomorrow, 10:00 AM to 5:00 PM. '
          'No appointment or ID needed.',
      kind: NotificationKind.serviceReminder,
      timeAgo: '2 hours ago',
      vanId: 'DL-MHV-021',
    ),
    AppNotification(
      id: 'n3',
      title: 'Child immunisation day',
      body:
          'Mobile Health Unit 02 is running routine vaccines at Karol Bagh '
          'until 1:00 PM. Bring your child\'s card.',
      kind: NotificationKind.serviceReminder,
      timeAgo: '5 hours ago',
      isRead: true,
      vanId: 'DL-MHV-002',
    ),
    AppNotification(
      id: 'n4',
      title: 'Get your blood pressure checked',
      body:
          'High blood pressure has no symptoms until it does damage. Every van '
          'checks it free, in two minutes.',
      kind: NotificationKind.healthTip,
      timeAgo: 'Yesterday',
      isRead: true,
    ),
    AppNotification(
      id: 'n5',
      title: 'A van is coming to Vaishali',
      body:
          'Mobile Health Unit 203 will be at Sector 4 Community Centre on '
          'Thursday from 11:30 AM.',
      kind: NotificationKind.serviceReminder,
      timeAgo: 'Yesterday',
      isRead: true,
      vanId: 'UP-MHV-203',
    ),
  ];
}
