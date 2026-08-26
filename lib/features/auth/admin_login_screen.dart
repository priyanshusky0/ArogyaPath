import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/app_routes.dart';
import '../../app/app_scope.dart';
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
import 'widgets/google_button.dart';
import 'widgets/or_divider.dart';
import 'widgets/organisation_illustration.dart';

/// Sign-in for the NGO, government body or hospital that runs the vans.
///
/// Work email and password, matching how organisation accounts are actually
/// issued and audited.
class AdminLoginScreen extends StatefulWidget {
  const AdminLoginScreen({super.key});

  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<AdminLoginScreen> {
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
      final session = await _auth.signInAdmin(
        email: _email.text.trim(),
        password: _password.text,
      );
      if (!mounted) return;
      AppScope.read(context).start(session);
      HapticFeedback.mediumImpact();
      Navigator.of(context).pushReplacementNamed(AppRoutes.adminHome);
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
        title: AppText.of(context).signInToOrg,
        subtitle: AppText.of(context).signInToOrgBlurb,
        illustration: const OrganisationIllustration(height: 108),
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
              autofillHints: const [AutofillHints.email],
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
            const _AccessNote(),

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
                  'Password resets go through your ArogyaPath account manager.',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AccessNote extends StatelessWidget {
  const _AccessNote();

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(
          Icons.verified_user_outlined,
          size: 14,
          color: AppColors.textTertiary,
        ),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: Text(
            'Accounts are issued to NGOs, government bodies and hospitals.',
            style: AppTypography.textTheme.bodySmall,
          ),
        ),
      ],
    );
  }
}
