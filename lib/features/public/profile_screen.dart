import 'package:flutter/material.dart';

import '../../app/app_routes.dart';
import '../../app/app_scope.dart';
import '../../app/app_services.dart';
import '../../l10n/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/language_picker.dart';
import '../../data/stores/user_profile_store.dart';
import 'widgets/edit_profile_sheet.dart';
import 'widgets/profile_avatar.dart';

/// The "Me" tab.
///
/// Public users have no account, so this is not a profile page — it is where
/// the things that belong to *you* live: the feedback you have sent, your
/// notifications, and the way back out to a staff sign-in.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final services = AppServices.of(context);

    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.gutter,
            AppSpacing.lg,
            AppSpacing.gutter,
            AppSpacing.huge,
          ),
          children: [
            _GuestHeader(store: services.profile),
            const SizedBox(height: AppSpacing.xl),

            _Group(
              children: [
                ListenableBuilder(
                  listenable: services.feedback,
                  builder: (context, _) => _Row(
                    icon: Icons.rate_review_outlined,
                    label: 'Send feedback',
                    trailing: services.feedback.isEmpty
                        ? null
                        : '${services.feedback.count} sent',
                    onTap: () =>
                        Navigator.of(context).pushNamed(AppRoutes.feedback),
                  ),
                ),
                ListenableBuilder(
                  listenable: services.notifications,
                  builder: (context, _) => _Row(
                    icon: Icons.notifications_none_rounded,
                    label: 'Notifications',
                    trailing: services.notifications.hasUnread
                        ? '${services.notifications.unreadCount} new'
                        : null,
                    onTap: () => Navigator.of(
                      context,
                    ).pushNamed(AppRoutes.notifications),
                  ),
                ),
                _Row(
                  icon: Icons.event_available_outlined,
                  label: 'Today\'s services',
                  onTap: () =>
                      Navigator.of(context).pushNamed(AppRoutes.todaysServices),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),

            _Group(
              children: [
                _Row(
                  icon: Icons.emergency_outlined,
                  label: 'Emergency contacts',
                  onTap: () => Navigator.of(
                    context,
                  ).pushNamed(AppRoutes.emergencyContacts),
                ),
                _Row(
                  icon: Icons.help_outline_rounded,
                  label: 'Help',
                  onTap: () => Navigator.of(context).pushNamed(AppRoutes.help),
                ),
                _Row(
                  icon: Icons.translate_rounded,
                  label: AppText.of(context).language,
                  trailing:
                      AppServices.of(context).locale.languageCode(context) ==
                          'hi'
                      ? AppText.of(context).languageHindi
                      : AppText.of(context).languageEnglish,
                  onTap: () => showLanguagePicker(context),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),

            _Group(
              children: [
                _Row(
                  icon: Icons.badge_outlined,
                  label: 'Staff sign-in',
                  onTap: () {
                    AppScope.read(context).end();
                    Navigator.of(context).popUntil((route) => route.isFirst);
                  },
                ),
              ],
            ),

            const SizedBox(height: AppSpacing.xl),
            const _Footer(),
          ],
        ),
      ),
    );
  }
}

class _GuestHeader extends StatelessWidget {
  const _GuestHeader({required this.store});

  final UserProfileStore store;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) => GestureDetector(
        onTap: () => EditProfileSheet.show(context, store),
        behavior: HitTestBehavior.opaque,
        child: Row(
          children: [
            ProfileAvatar(
              store: store,
              size: 62,
              onTap: () => EditProfileSheet.show(context, store),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    store.displayName,
                    style: AppTypography.textTheme.headlineMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    store.hasName
                        ? 'Saved on this phone only'
                        : 'Add your name and photo',
                    style: AppTypography.textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.edit_outlined,
              size: 19,
              color: AppColors.textTertiary,
            ),
          ],
        ),
      ),
    );
  }
}

/// A rounded white block of rows, the way settings lists are built.
class _Group extends StatelessWidget {
  const _Group({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.card,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            children[i],
            if (i != children.length - 1)
              const Padding(
                padding: EdgeInsets.only(left: 56),
                child: Divider(height: 1, color: AppColors.divider),
              ),
          ],
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.icon,
    required this.label,
    required this.onTap,
    this.trailing,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.md,
        ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: AppColors.navySoft),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(label, style: AppTypography.textTheme.titleMedium),
            ),
            if (trailing != null)
              Text(
                trailing!,
                style: AppTypography.textTheme.bodySmall!.copyWith(
                  color: AppColors.textTertiary,
                ),
              ),
            const SizedBox(width: 4),
            const Icon(
              Icons.chevron_right_rounded,
              size: 18,
              color: AppColors.textTertiary,
            ),
          ],
        ),
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          'ArogyaPath',
          style: AppTypography.textTheme.titleMedium!.copyWith(
            color: AppColors.textTertiary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          'Mobile healthcare vans across Delhi NCR',
          style: AppTypography.textTheme.bodySmall,
        ),
      ],
    );
  }
}
