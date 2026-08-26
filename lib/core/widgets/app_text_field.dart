import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_typography.dart';

/// A labelled input.
///
/// The label sits above the field rather than floating inside it: operators
/// fill these in one-handed, in daylight, often on a low-end phone, and a
/// label that never moves is faster to scan than one that animates.
class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.helper,
    this.prefixIcon,
    this.prefixText,
    this.keyboardType,
    this.textInputAction,
    this.obscure = false,
    this.enabled = true,
    this.maxLength,
    this.autofillHints,
    this.inputFormatters,
    this.validator,
    this.onSubmitted,
    this.useDataFont = false,
    this.focusNode,
  });

  final String label;
  final TextEditingController controller;
  final String? hint;
  final String? helper;
  final IconData? prefixIcon;

  /// Fixed leading text, e.g. the `+91` on a mobile number.
  final String? prefixText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final bool obscure;
  final bool enabled;
  final int? maxLength;
  final List<String>? autofillHints;
  final List<TextInputFormatter>? inputFormatters;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onSubmitted;

  /// Use the mono face — for van IDs, PINs and other machine values.
  final bool useDataFont;
  final FocusNode? focusNode;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  late final FocusNode _focusNode = widget.focusNode ?? FocusNode();
  bool _focused = false;
  bool _hidden = true;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChange);
  }

  void _onFocusChange() {
    if (mounted) setState(() => _focused = _focusNode.hasFocus);
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChange);
    if (widget.focusNode == null) _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool obscured = widget.obscure && _hidden;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: AppTypography.textTheme.labelMedium!.copyWith(
            color: _focused ? AppColors.tealDeep : AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        TextFormField(
          controller: widget.controller,
          focusNode: _focusNode,
          enabled: widget.enabled,
          obscureText: obscured,
          keyboardType: widget.keyboardType,
          textInputAction: widget.textInputAction,
          maxLength: widget.maxLength,
          autofillHints: widget.autofillHints,
          inputFormatters: widget.inputFormatters,
          validator: widget.validator,
          onFieldSubmitted: widget.onSubmitted,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          cursorColor: AppColors.teal,
          cursorRadius: const Radius.circular(2),
          style: widget.useDataFont
              ? AppTypography.dataLarge.copyWith(fontSize: 16, letterSpacing: 2)
              : const TextStyle(
                  fontFamily: AppTypography.display,
                  fontSize: 15.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
          decoration: InputDecoration(
            hintText: widget.hint,
            counterText: '',
            fillColor: _focused ? AppColors.surface : AppColors.surfaceMuted,
            // Both the icon and the country code live in the prefixIcon
            // slot. Flutter only renders `prefix` once a field is focused or
            // has text, so a country code put there appears the moment
            // someone taps the field: they see an empty box, start typing a
            // number, and "+91" arrives underneath their thumb. The
            // prefixIcon slot is always painted, which is what a fixed part
            // of the value needs.
            prefixIcon: widget.prefixIcon == null && widget.prefixText == null
                ? null
                : Padding(
                    padding: const EdgeInsets.only(
                      left: AppSpacing.md,
                      right: AppSpacing.sm,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (widget.prefixIcon != null)
                          Icon(
                            widget.prefixIcon,
                            size: 19,
                            color: _focused
                                ? AppColors.tealDeep
                                : AppColors.textTertiary,
                          ),
                        if (widget.prefixText != null) ...[
                          if (widget.prefixIcon != null)
                            const SizedBox(width: AppSpacing.xs + 2),
                          Text(
                            widget.prefixText!.trim(),
                            style: AppTypography.dataLarge.copyWith(
                              fontSize: 15.5,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
            prefixIconConstraints: const BoxConstraints(minWidth: 0),
            suffixIcon: widget.obscure
                ? IconButton(
                    onPressed: () => setState(() => _hidden = !_hidden),
                    icon: Icon(
                      _hidden
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      size: 19,
                      color: AppColors.textTertiary,
                    ),
                    tooltip: _hidden ? 'Show' : 'Hide',
                  )
                : null,
          ),
        ),
        if (widget.helper != null) ...[
          const SizedBox(height: AppSpacing.xxs),
          Text(widget.helper!, style: AppTypography.textTheme.bodySmall),
        ],
      ],
    );
  }
}
