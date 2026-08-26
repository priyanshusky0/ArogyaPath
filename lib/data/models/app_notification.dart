import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// The kinds of message the proposal names: service notifications and health
/// advice, plus an acknowledgement when feedback is received or a slot is
/// taken at an AIIMS blood centre.
enum NotificationKind {
  vanNearby,
  serviceReminder,
  healthTip,
  feedback,
  bloodBank,
}

/// A message the app would push. The MVP shows the inbox; delivery arrives
/// with the backend.
class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.kind,
    required this.timeAgo,
    this.isRead = false,
    this.vanId,
  });

  final String id;
  final String title;
  final String body;
  final NotificationKind kind;

  /// Human-readable age, e.g. `20 min ago`.
  final String timeAgo;
  final bool isRead;

  /// Set when tapping the notification should open a van.
  final String? vanId;

  AppNotification markRead() => AppNotification(
    id: id,
    title: title,
    body: body,
    kind: kind,
    timeAgo: timeAgo,
    isRead: true,
    vanId: vanId,
  );
}

extension NotificationKindX on NotificationKind {
  IconData get icon => switch (this) {
    NotificationKind.vanNearby => Icons.near_me_rounded,
    NotificationKind.serviceReminder => Icons.event_available_rounded,
    NotificationKind.healthTip => Icons.favorite_rounded,
    NotificationKind.feedback => Icons.rate_review_rounded,
    NotificationKind.bloodBank => Icons.bloodtype_rounded,
  };

  Color get color => switch (this) {
    NotificationKind.vanNearby => AppColors.teal,
    NotificationKind.serviceReminder => AppColors.info,
    NotificationKind.healthTip => const Color(0xFFC2568B),
    NotificationKind.feedback => AppColors.live,
    NotificationKind.bloodBank => AppColors.blood,
  };
}
