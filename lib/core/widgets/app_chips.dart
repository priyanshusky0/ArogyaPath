import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_typography.dart';

/// A small status marker. The dot pulses only when [live] is set, so a
/// glancing look tells you whether a van is actually broadcasting.
class StatusPill extends StatefulWidget {
  const StatusPill({
    super.key,
    required this.label,
    this.color,
    this.background,
    this.live = false,
    this.icon,
    this.useDataFont = false,
  });

  final String label;
  final Color? color;
  final Color? background;
  final bool live;
  final IconData? icon;

  /// Set for machine values such as a van ID, so they read in the mono face.
  final bool useDataFont;

  @override
  State<StatusPill> createState() => _StatusPillState();
}

class _StatusPillState extends State<StatusPill>
    with SingleTickerProviderStateMixin {
  /// Only exists while the pill is live.
  ///
  /// It used to be a `late final` built on first touch, which meant a pill
  /// that never pulsed built its controller inside `dispose()` — creating a
  /// Ticker against an element that was already deactivated. Most pills in
  /// the app are not live, so this fired on nearly every screen teardown.
  AnimationController? _controller;

  @override
  void initState() {
    super.initState();
    if (widget.live) {
      _controller = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 1700),
      )..repeat();
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Color colour = widget.color ?? AppColors.live;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: widget.background ?? colour.withValues(alpha: 0.10),
        borderRadius: AppRadius.chip,
        border: Border.all(color: colour.withValues(alpha: 0.22)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.icon != null)
            Icon(widget.icon, size: 13, color: colour)
          else
            _Dot(color: colour, controller: _controller),
          const SizedBox(width: 7),
          // Flexible so a pill placed in a constrained row ellipsises its
          // label rather than overflowing the card it sits in. With
          // MainAxisSize.min an unconstrained pill still takes its natural
          // width, so nothing else changes shape.
          Flexible(
            child: Text(
              widget.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: widget.useDataFont
                  ? AppTypography.dataMedium.copyWith(
                      color: colour,
                      fontWeight: FontWeight.w600,
                    )
                  : AppTypography.textTheme.labelMedium!.copyWith(
                      color: colour,
                      fontSize: 12,
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.color, this.controller});

  final Color color;
  final AnimationController? controller;

  @override
  Widget build(BuildContext context) {
    final dot = Container(
      width: 7,
      height: 7,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
    if (controller == null) return dot;

    return SizedBox(
      width: 7,
      height: 7,
      child: AnimatedBuilder(
        animation: controller!,
        builder: (context, child) {
          final double t = controller!.value;
          return Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              Container(
                width: 7 + t * 12,
                height: 7 + t * 12,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: color.withValues(alpha: 0.30 * (1 - t)),
                ),
              ),
              child!,
            ],
          );
        },
        child: dot,
      ),
    );
  }
}

/// An uppercase eyebrow that names a group of content.
class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key, this.trailing});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Flexible so a long label at a large text size ellipsises rather
        // than pushing the divider off the edge of the screen.
        Flexible(
          child: Text(
            text.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.eyebrow,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        const Expanded(child: Divider(color: AppColors.divider)),
        if (trailing != null) ...[
          const SizedBox(width: AppSpacing.sm),
          trailing!,
        ],
      ],
    );
  }
}
