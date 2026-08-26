import 'package:flutter/foundation.dart';

import '../mock/mock_notifications.dart';
import '../models/app_notification.dart';

/// The notification inbox for this session.
class NotificationStore extends ChangeNotifier {
  final List<AppNotification> _items = MockNotifications.seed();

  List<AppNotification> get items => List.unmodifiable(_items);
  int get unreadCount => _items.where((n) => !n.isRead).length;
  bool get hasUnread => unreadCount > 0;

  void markRead(String id) {
    final index = _items.indexWhere((n) => n.id == id);
    if (index == -1 || _items[index].isRead) return;
    _items[index] = _items[index].markRead();
    notifyListeners();
  }

  void markAllRead() {
    if (!hasUnread) return;
    for (var i = 0; i < _items.length; i++) {
      _items[i] = _items[i].markRead();
    }
    notifyListeners();
  }

  /// Puts a donor slot or a blood request in the inbox.
  ///
  /// The wording is built by the screen rather than here, because unlike the
  /// feedback acknowledgement below this one carries a reference number
  /// someone will read out at an AIIMS counter — and it has to be in the
  /// language they are reading the rest of the app in.
  void addBloodAcknowledgement({
    required String title,
    required String body,
  }) {
    _items.insert(
      0,
      AppNotification(
        id: 'blood-${DateTime.now().millisecondsSinceEpoch}',
        title: title,
        body: body,
        kind: NotificationKind.bloodBank,
        timeAgo: 'Just now',
      ),
    );
    notifyListeners();
  }

  /// Acknowledges feedback in the inbox, so a person can see it landed.
  void addFeedbackAcknowledgement({required String subject}) {
    _items.insert(
      0,
      AppNotification(
        id: 'fb-${DateTime.now().millisecondsSinceEpoch}',
        title: 'Thanks for your feedback',
        body:
            'Your feedback on $subject has been recorded and will be shared '
            'with the organisation running it.',
        kind: NotificationKind.feedback,
        timeAgo: 'Just now',
      ),
    );
    notifyListeners();
  }
}
