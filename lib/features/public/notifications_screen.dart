import 'package:flutter/material.dart';

import '../../app/app_routes.dart';
import '../../app/app_services.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/skeleton.dart';
import '../../data/models/app_notification.dart';
import '../../core/widgets/app_page_scaffold.dart';

/// The notification inbox.
///
/// Delivery needs a backend; the inbox does not, so it ships now and starts
/// receiving the moment push is connected.
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = AppServices.of(context).notifications;

    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final items = store.items;

        return AppPageScaffold(
          title: 'Notifications',
          subtitle: store.hasUnread
              ? '${store.unreadCount} new since you last looked.'
              : 'Service reminders and health information.',
          trailing: store.hasUnread
              ? TextButton(
                  onPressed: store.markAllRead,
                  child: Text(
                    'Mark all read',
                    style: AppTypography.textTheme.labelMedium!.copyWith(
                      color: AppColors.tealDeep,
                    ),
                  ),
                )
              : null,
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.gutter,
                AppSpacing.md,
                AppSpacing.gutter,
                AppSpacing.xxl,
              ),
              sliver: items.isEmpty
                  ? const SliverToBoxAdapter(
                      child: EmptyState(
                        icon: Icons.notifications_none_rounded,
                        title: 'Nothing yet',
                        message:
                            'You will hear from us when a van comes to your '
                            'area or a service you follow is running.',
                      ),
                    )
                  : SliverList.separated(
                      itemCount: items.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppSpacing.xs),
                      itemBuilder: (context, index) => _NotificationTile(
                        notification: items[index],
                        onTap: () {
                          store.markRead(items[index].id);
                          final vanId = items[index].vanId;
                          if (vanId != null) {
                            Navigator.of(
                              context,
                            ).pushNamed(AppRoutes.vanDetail, arguments: vanId);
                          }
                        },
                      ),
                    ),
            ),
          ],
        );
      },
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({required this.notification, required this.onTap});

  final AppNotification notification;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bool unread = !notification.isRead;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppMotion.base,
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: unread
              ? Color.lerp(AppColors.surface, notification.kind.color, 0.05)
              : AppColors.surface,
          borderRadius: AppRadius.card,
          border: Border.all(
            color: unread
                ? notification.kind.color.withValues(alpha: 0.26)
                : AppColors.border,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 38,
              height: 38,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: notification.kind.color.withValues(alpha: 0.12),
                borderRadius: AppRadius.iconTile,
              ),
              child: Icon(
                notification.kind.icon,
                size: 18,
                color: notification.kind.color,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          notification.title,
                          style: AppTypography.textTheme.titleMedium!.copyWith(
                            fontWeight: unread
                                ? FontWeight.w700
                                : FontWeight.w600,
                          ),
                        ),
                      ),
                      if (unread)
                        Container(
                          width: 7,
                          height: 7,
                          margin: const EdgeInsets.only(left: 6, top: 4),
                          decoration: BoxDecoration(
                            color: notification.kind.color,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    notification.body,
                    style: AppTypography.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 5),
                  Text(
                    notification.timeAgo,
                    style: AppTypography.textTheme.bodySmall!.copyWith(
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
