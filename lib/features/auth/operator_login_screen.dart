import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/app_routes.dart';
import '../../app/app_scope.dart';
import '../../core/constants/app_assets.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/app_back_button.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_feedback.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/map_surface_scaffold.dart';
import '../../l10n/app_localizations.dart';
import 'data/mock_auth_service.dart';
import 'widgets/auth_header.dart';
import 'widgets/drive_in.dart';
import 'widgets/google_button.dart';
import 'widgets/or_divider.dart';

/// Sign-in for the person driving and running a van.
///
/// Mobile number and a four-digit PIN, because that is what a field worker
/// can enter one-handed at the start of a shift — not an email and password.
class OperatorLoginScreen extends StatefulWidget {
  const OperatorLoginScreen({super.key});

  @override
  State<OperatorLoginScreen> createState() => _OperatorLoginScreenState();
}

class _OperatorLoginScreenState extends State<OperatorLoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _passwordFocus = FocusNode();
  final _auth = const MockAuthService();

  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() {
      _busy = true;
      _error = null;
    });

    try {
      final session = await _auth.signInOperator(
        email: _email.text.trim(),
        password: _password.text,
      );
      if (!mounted) return;
      AppScope.read(context).start(session);
      HapticFeedback.mediumImpact();
      Navigator.of(context).pushReplacementNamed(AppRoutes.operatorHome);
    } on AuthFailure catch (failure) {
      if (!mounted) return;
      HapticFeedback.heavyImpact();
      setState(() => _error = failure.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MapSurfaceScaffold(
      headerHeight: AuthHeader.heightFor(context),
      // No ripple behind a form: it competes with the fields for attention.
      canvasIntensity: 0,
      animateCanvas: false,
      leading: const AppBackButton(),
      header: AuthHeader(
        title: AppText.of(context).signInToVan,
        subtitle: AppText.of(context).signInToVanBlurb,
        illustration: DriveIn(
          child: Image.asset(
            AppAssets.illustrationVan,
            height: 104,
            fit: BoxFit.contain,
            // The placeholder keeps the artwork's own 502x202 footprint. A
            // height-only box is zero wide, and scaling a zero-width child to
            // fit is a division by zero — the header then lays out at NaN and
            // takes the screen with it, on the one code path that only runs
            // when something has already gone wrong.
            errorBuilder: (_, _, _) => const SizedBox(width: 258, height: 104),
          ),
        ),
      ),
      sheet: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppTextField(
              label: AppText.of(context).workEmail,
              controller: _email,
              hint: AppText.of(context).emailHint,
              prefixIcon: Icons.alternate_email_rounded,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.username],
              validator: Validators.email,
              onSubmitted: (_) => _passwordFocus.requestFocus(),
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              label: AppText.of(context).password,
              controller: _password,
              focusNode: _passwordFocus,
              hint: AppText.of(context).passwordHint,
              prefixIcon: Icons.lock_outline_rounded,
              textInputAction: TextInputAction.done,
              obscure: true,
              autofillHints: const [AutofillHints.password],
              validator: Validators.password,
              onSubmitted: (_) => _submit(),
            ),

            if (_error != null) ...[
              const SizedBox(height: AppSpacing.md),
              InlineErrorBanner(message: _error!),
            ],

            const SizedBox(height: AppSpacing.xl),
            AppButton(
              label: AppText.of(context).signIn,
              icon: Icons.login_rounded,
              isLoading: _busy,
              onPressed: _submit,
            ),
            const SizedBox(height: AppSpacing.sm),
            const _NextStepNote(
              text:
                  'Your location is shared only while you are on duty with '
                  'the app open.',
            ),

            const SizedBox(height: AppSpacing.lg),
            const OrDivider(),
            const SizedBox(height: AppSpacing.md),
            const GoogleButton(),

            const SizedBox(height: AppSpacing.lg),
            Center(
              child: AppButton(
                label: AppText.of(context).forgotPassword,
                variant: AppButtonVariant.ghost,
                size: AppButtonSize.medium,
                expand: false,
                onPressed: () => AppFeedback.info(
                  context,
                  'Your organisation\'s coordinator can reset your password.',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tells someone what the next screen will ask of them, so signing in does
/// not feel like stepping into the dark.
class _NextStepNote extends StatelessWidget {
  const _NextStepNote({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(
          Icons.checklist_rtl_rounded,
          size: 14,
          color: AppColors.textTertiary,
        ),
        const SizedBox(width: AppSpacing.xs),
        Expanded(child: Text(text, style: AppTypography.textTheme.bodySmall)),
      ],
    );
  }
}

/// A rule with "or" set into it, separating the two ways to sign in.
