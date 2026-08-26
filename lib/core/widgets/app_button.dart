import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_typography.dart';

enum AppButtonVariant {
  /// Deep navy. The main action on a screen.
  primary,

  /// Brand teal. Reserved for actions that move a person toward care.
  accent,

  /// Outlined. Secondary actions that sit beside a filled button.
  outline,

  /// Outlined for use on a dark card, where [outline]'s navy text would
  /// disappear into the background.
  outlineOnDark,

  /// Alert red. For the action that ends or undoes something, where the
  /// colour is the warning: closing a shift takes a van off the public map.
  danger,

  /// Text only. Tertiary actions.
  ghost,
}

enum AppButtonSize { large, medium }

/// The button used across ArogyaPath.
///
/// Presses respond immediately — the surface dips before any work starts —
/// because on a slow connection the tap feedback is the only thing telling
/// someone the app heard them.
class AppButton extends StatefulWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.large,
    this.icon,
    this.trailingIcon,
    this.isLoading = false,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final IconData? icon;
  final IconData? trailingIcon;
  final bool isLoading;
  final bool expand;

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> {
  bool _pressed = false;

  bool get _enabled => widget.onPressed != null && !widget.isLoading;

  @override
  Widget build(BuildContext context) {
    final double height = widget.size == AppButtonSize.large ? 56 : 48;
    final _ButtonPalette palette = _paletteFor(widget.variant, _enabled);

    final Widget content = widget.isLoading
        ? SizedBox(
            height: 20,
            width: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2.2,
              valueColor: AlwaysStoppedAnimation(palette.foreground),
            ),
          )
        : Row(
            mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (widget.icon != null) ...[
                Icon(widget.icon, size: 19, color: palette.foreground),
                const SizedBox(width: AppSpacing.xs),
              ],
              Flexible(
                child: Text(
                  widget.label,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: AppTypography.display,
                    fontSize: widget.size == AppButtonSize.large ? 15.5 : 14.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.1,
                    color: palette.foreground,
                  ),
                ),
              ),
              if (widget.trailingIcon != null) ...[
                const SizedBox(width: AppSpacing.xs),
                Icon(widget.trailingIcon, size: 19, color: palette.foreground),
              ],
            ],
          );

    return Semantics(
      button: true,
      enabled: _enabled,
      label: widget.label,
      child: GestureDetector(
        onTapDown: _enabled ? (_) => setState(() => _pressed = true) : null,
        onTapUp: _enabled ? (_) => setState(() => _pressed = false) : null,
        onTapCancel: _enabled ? () => setState(() => _pressed = false) : null,
        onTap: _enabled
            ? () {
                HapticFeedback.lightImpact();
                widget.onPressed!.call();
              }
            : null,
        child: AnimatedScale(
          scale: _pressed ? 0.975 : 1,
          duration: AppMotion.fast,
          curve: AppMotion.standard,
          child: AnimatedContainer(
            duration: AppMotion.fast,
            height: height,
            width: widget.expand ? double.infinity : null,
            padding: EdgeInsets.symmetric(
              horizontal: widget.expand ? AppSpacing.md : AppSpacing.lg,
            ),
            decoration: BoxDecoration(
              color: palette.background,
              borderRadius: AppRadius.field,
              border: palette.border == null
                  ? null
                  : Border.all(color: palette.border!, width: 1.4),
              boxShadow: _enabled && palette.glow != null && !_pressed
                  ? AppShadows.button(palette.glow!)
                  : null,
            ),
            alignment: Alignment.center,
            child: content,
          ),
        ),
      ),
    );
  }

  _ButtonPalette _paletteFor(AppButtonVariant variant, bool enabled) {
    if (!enabled && variant != AppButtonVariant.ghost) {
      return const _ButtonPalette(
        background: AppColors.surfaceMuted,
        foreground: AppColors.textTertiary,
      );
    }
    switch (variant) {
      case AppButtonVariant.primary:
        return const _ButtonPalette(
          background: AppColors.navy,
          foreground: AppColors.textOnDark,
          glow: AppColors.navy,
        );
      case AppButtonVariant.accent:
        return const _ButtonPalette(
          background: AppColors.teal,
          foreground: Colors.white,
          glow: AppColors.teal,
        );
      case AppButtonVariant.outline:
        return const _ButtonPalette(
          background: Colors.transparent,
          foreground: AppColors.navy,
          border: AppColors.borderStrong,
        );
      case AppButtonVariant.outlineOnDark:
        return _ButtonPalette(
          background: Colors.white.withValues(alpha: 0.10),
          foreground: Colors.white,
          border: Colors.white.withValues(alpha: 0.45),
        );
      case AppButtonVariant.danger:
        return const _ButtonPalette(
          background: AppColors.alert,
          foreground: Colors.white,
          glow: AppColors.alert,
        );
      case AppButtonVariant.ghost:
        return _ButtonPalette(
          background: Colors.transparent,
          foreground: enabled ? AppColors.navy : AppColors.textTertiary,
        );
    }
  }
}

class _ButtonPalette {
  const _ButtonPalette({
    required this.background,
    required this.foreground,
    this.border,
    this.glow,
  });

  final Color background;
  final Color foreground;
  final Color? border;
  final Color? glow;
}
