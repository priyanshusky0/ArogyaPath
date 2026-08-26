import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_typography.dart';
import '../../../data/models/healthcare_van.dart';
import '../../../data/models/service_category.dart';
import '../../../data/models/van_service.dart';

/// A van in a list.
///
/// Three lines, in the order someone standing on a street needs them: which
/// van, where and whether it is open, then what it does. Services are set as
/// running text rather than coloured chips — a row of tags on every card
/// turns a list into noise.
class VanCard extends StatefulWidget {
  const VanCard({
    super.key,
    required this.van,
    required this.onTap,
    this.distanceKm,
    this.highlightCategory,
  });

  final HealthcareVan van;
  final VoidCallback onTap;
  final double? distanceKm;

  /// When arriving from a search, the matching service is named first.
  final ServiceCategory? highlightCategory;

  @override
  State<VanCard> createState() => _VanCardState();
}

class _VanCardState extends State<VanCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final van = widget.van;

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: () {
        HapticFeedback.selectionClick();
        widget.onTap();
      },
      child: AnimatedContainer(
        duration: AppMotion.fast,
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: _pressed ? AppColors.surfaceMuted : AppColors.surface,
          borderRadius: AppRadius.card,
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 42,
              height: 42,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: AppColors.surfaceMuted,
                borderRadius: AppRadius.iconTile,
              ),
              child: const Icon(
                Icons.local_shipping_rounded,
                size: 20,
                color: AppColors.navySoft,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    van.name,
                    style: AppTypography.textTheme.titleLarge!.copyWith(
                      fontSize: 15.5,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        margin: const EdgeInsets.only(right: 6),
                        decoration: BoxDecoration(
                          color: van.status.color,
                          shape: BoxShape.circle,
                        ),
                      ),
                      Flexible(
                        child: Text(
                          '${van.area} · ${_statusLine(van)}',
                          style: AppTypography.textTheme.bodyMedium,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    _serviceLine(),
                    style: AppTypography.textTheme.bodySmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (widget.distanceKm != null) ...[
              const SizedBox(width: AppSpacing.xs),
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  _distance(widget.distanceKm!),
                  style: AppTypography.dataMedium.copyWith(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _serviceLine() {
    final categories = widget.van.categories.toList();
    final highlight = widget.highlightCategory;
    if (highlight != null && categories.remove(highlight)) {
      categories.insert(0, highlight);
    }
    final names = categories.take(2).map((c) => c.label).join(' · ');
    final int extra = categories.length - 2;
    return extra > 0 ? '$names · +$extra more' : names;
  }

  static String _distance(double km) =>
      km < 1 ? '${(km * 1000).round()} m' : '${km.toStringAsFixed(1)} km';

  static String _statusLine(HealthcareVan van) {
    return switch (van.status) {
      VanStatus.onDuty => 'Open to ${VanService.formatTime(van.serviceEnd)}',
      VanStatus.enRoute => 'On the way',
      VanStatus.onBreak => 'On a break',
      VanStatus.offDuty => 'Closed today',
    };
  }
}
