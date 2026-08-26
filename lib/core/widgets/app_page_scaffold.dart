import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_typography.dart';
import '../widgets/app_back_button.dart';

/// The shell every content screen uses, public or staff.
///
/// Deliberately flat: a back control, a title and the content. The branded
/// map surface belongs to the entry screens; repeating it on every page would
/// make the app feel like a brochure rather than a tool.
class AppPageScaffold extends StatelessWidget {
  const AppPageScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.slivers,
    this.trailing,
    this.headerExtra,
    this.bottomBar,
    this.showBack = true,
    this.compactTitle = false,
  });

  final String title;
  final String subtitle;

  /// Body content. Already inside a [CustomScrollView].
  final List<Widget> slivers;

  /// Optional control in the header's top row.
  final Widget? trailing;

  /// Optional widget pinned below the title — filter chips, usually.
  final Widget? headerExtra;

  final Widget? bottomBar;

  /// False when the page is a tab rather than a pushed route.
  final bool showBack;

  /// Sets the title on the back button's own line instead of below it.
  ///
  /// The stacked header gives a screen title room to breathe, which is right
  /// when the title is the first thing on the page. It is wrong when
  /// something below it is doing the real work — a control the reader has to
  /// reach before anything else makes sense — because the header is then
  /// spending forty points of a phone's height introducing itself. Sitting
  /// the title beside the back button buys that height back for the content.
  final bool compactTitle;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: Column(
        // The header sizes itself to its content, so without this a Column
        // centres it: on tabs with no back button and no trailing control
        // the title drifted off the left margin while the body below stayed
        // put. Stretching keeps every page's title on the same line as the
        // content it introduces.
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Header(
            title: title,
            subtitle: subtitle,
            trailing: trailing,
            extra: headerExtra,
            showBack: showBack,
            compact: compactTitle,
          ),
          Expanded(
            child: CustomScrollView(slivers: slivers),
          ),
          if (bottomBar != null) bottomBar!,
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.title,
    required this.subtitle,
    required this.showBack,
    required this.compact,
    this.trailing,
    this.extra,
  });

  final String title;
  final String subtitle;
  final bool showBack;
  final bool compact;
  final Widget? trailing;
  final Widget? extra;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.canvas,
      child: Stack(
        children: [
          SafeArea(
            bottom: false,
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                showBack ? AppSpacing.sm : AppSpacing.gutter,
                AppSpacing.xs,
                AppSpacing.gutter,
                compact ? AppSpacing.sm : AppSpacing.md,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (compact)
                    _CompactTitleRow(
                      title: title,
                      subtitle: subtitle,
                      showBack: showBack,
                      trailing: trailing,
                    )
                  else ...[
                    if (showBack || trailing != null)
                      Row(
                        children: [
                          if (showBack) const AppBackButton(),
                          const Spacer(),
                          if (trailing != null) trailing!,
                        ],
                      ),
                    const SizedBox(height: AppSpacing.sm),
                    Padding(
                      padding: EdgeInsets.only(
                        left: showBack ? AppSpacing.sm : 0,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: AppTypography.textTheme.headlineLarge,
                          ),
                          const SizedBox(height: 3),
                          Text(
                            subtitle,
                            style: AppTypography.textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                  ],
                  if (extra != null) ...[
                    SizedBox(height: compact ? AppSpacing.sm : AppSpacing.md),
                    extra!,
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Back button, title and subtitle on one line.
///
/// The subtitle sits under the title rather than beside it, indented to the
/// title's own left edge so the two read as one block that happens to start
/// next to a control — and the row is centred on that block, not on the
/// button, so a title that wraps stays balanced against it.
class _CompactTitleRow extends StatelessWidget {
  const _CompactTitleRow({
    required this.title,
    required this.subtitle,
    required this.showBack,
    this.trailing,
  });

  final String title;
  final String subtitle;
  final bool showBack;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (showBack) ...[
          const AppBackButton(),
          const SizedBox(width: AppSpacing.sm),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title, style: AppTypography.textTheme.headlineMedium),
              const SizedBox(height: 1),
              Text(
                subtitle,
                style: AppTypography.textTheme.bodySmall,
              ),
            ],
          ),
        ),
        if (trailing != null) ...[
          const SizedBox(width: AppSpacing.sm),
          trailing!,
        ],
      ],
    );
  }
}
