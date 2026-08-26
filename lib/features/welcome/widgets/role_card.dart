import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/models/user_role.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_typography.dart';
import '../../../l10n/app_localizations.dart';

/// A door into the app.
///
/// The public card is the wide one because the public is who the network is
/// for; operator and admin are staff entrances and are sized accordingly.
class RoleCard extends StatefulWidget {
  const RoleCard({
    super.key,
    required this.role,
    required this.description,
    this.title,
    required this.onTap,
    this.badge,
    this.featured = false,
  });

  final UserRole role;
  final String description;

  /// Overrides the role's own English label, so the card can be translated.
  final String? title;
  final VoidCallback onTap;

  /// Short qualifier shown under a featured card, e.g. "No sign-in needed".
  final String? badge;
  final bool featured;

  @override
  State<RoleCard> createState() => _RoleCardState();
}

class _RoleCardState extends State<RoleCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final Color accent = widget.role.accent;

    return Semantics(
      button: true,
      label: '${widget.title ?? widget.role.label}. ${widget.description}',
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        onTap: () {
          HapticFeedback.selectionClick();
          widget.onTap();
        },
        child: AnimatedScale(
          scale: _pressed ? 0.982 : 1,
          duration: AppMotion.fast,
          curve: AppMotion.standard,
          child: AnimatedContainer(
            duration: AppMotion.fast,
            padding: EdgeInsets.all(
              widget.featured ? AppSpacing.md + 2 : AppSpacing.md,
            ),
            decoration: BoxDecoration(
              color: widget.featured
                  ? Color.lerp(AppColors.surface, accent, 0.05)
                  : AppColors.surface,
              borderRadius: AppRadius.card,
              border: Border.all(
                color: _pressed
                    ? accent.withValues(alpha: 0.45)
                    : widget.featured
                    ? accent.withValues(alpha: 0.28)
                    : AppColors.border,
                width: widget.featured ? 1.4 : 1.2,
              ),
              boxShadow: widget.featured
                  ? AppShadows.raised
                  : (_pressed ? null : AppShadows.card),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    _IconBadge(
                      icon: widget.role.icon,
                      accent: accent,
                      size: widget.featured ? 52 : 44,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.title ??
                                widget.role.label(AppText.of(context)),
                            style: widget.featured
                                ? AppTypography.textTheme.headlineMedium!
                                      .copyWith(fontSize: 18)
                                : AppTypography.textTheme.titleLarge,
                          ),
                          const SizedBox(height: 3),
                          Text(
                            widget.description,
                            style: AppTypography.textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    _GoChevron(accent: accent, filled: widget.featured),
                  ],
                ),
                if (widget.badge != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  const Divider(height: 1, color: AppColors.divider),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      Icon(
                        Icons.lock_open_rounded,
                        size: 14,
                        color: accent.withValues(alpha: 0.85),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        widget.badge!,
                        style: AppTypography.textTheme.labelMedium!.copyWith(
                          color: AppColors.tealDeep,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _IconBadge extends StatelessWidget {
  const _IconBadge({
    required this.icon,
    required this.accent,
    required this.size,
  });

  final IconData icon;
  final Color accent;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            accent.withValues(alpha: 0.16),
            accent.withValues(alpha: 0.07),
          ],
        ),
        borderRadius: BorderRadius.circular(size * 0.32),
        border: Border.all(color: accent.withValues(alpha: 0.16)),
      ),
      child: Icon(icon, size: size * 0.48, color: accent),
    );
  }
}

class _GoChevron extends StatelessWidget {
  const _GoChevron({required this.accent, required this.filled});

  final Color accent;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        color: filled ? accent : accent.withValues(alpha: 0.09),
        shape: BoxShape.circle,
      ),
      child: Icon(
        Icons.arrow_forward_rounded,
        size: 17,
        color: filled ? Colors.white : accent,
      ),
    );
  }
}
