import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_feedback.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../data/stores/user_profile_store.dart';

/// Sets the name and photo a public user sees on their own phone.
///
/// Nothing here leaves the device, so the sheet says so plainly — people are
/// right to be wary of a health app asking for a photo.
class EditProfileSheet extends StatefulWidget {
  const EditProfileSheet({
    super.key,
    required this.store,
    this.editableName = true,
    this.title = 'Your profile',
    this.blurb = 'Saved on this phone only. Nothing is sent anywhere.',
  });

  final UserProfileStore store;

  /// False for staff, whose name comes from their signed-in account and must
  /// not be editable on the handset.
  final bool editableName;
  final String title;
  final String blurb;

  static Future<void> show(
    BuildContext context,
    UserProfileStore store, {
    bool editableName = true,
    String title = 'Your profile',
    String blurb = 'Saved on this phone only. Nothing is sent anywhere.',
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => EditProfileSheet(
        store: store,
        editableName: editableName,
        title: title,
        blurb: blurb,
      ),
    );
  }

  @override
  State<EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<EditProfileSheet> {
  late final TextEditingController _name = TextEditingController(
    text: widget.store.name ?? '',
  );
  late String? _photoPath = widget.store.photoPath;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto(ImageSource source) async {
    try {
      final picked = await ImagePicker().pickImage(
        source: source,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );
      if (picked == null || !mounted) return;
      setState(() => _photoPath = picked.path);
    } catch (_) {
      if (!mounted) return;
      AppFeedback.error(context, 'Could not open your photos.');
    }
  }

  Future<void> _choosePhotoSource() async {
    FocusScope.of(context).unfocus();
    final choice = await showModalBottomSheet<_PhotoChoice>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.sheetTop),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: AppSpacing.sm),
            ListTile(
              leading: const Icon(
                Icons.photo_library_outlined,
                color: AppColors.navySoft,
              ),
              title: Text(
                'Choose from photos',
                style: AppTypography.textTheme.titleMedium,
              ),
              onTap: () => Navigator.of(context).pop(_PhotoChoice.gallery),
            ),
            ListTile(
              leading: const Icon(
                Icons.photo_camera_outlined,
                color: AppColors.navySoft,
              ),
              title: Text(
                'Take a photo',
                style: AppTypography.textTheme.titleMedium,
              ),
              onTap: () => Navigator.of(context).pop(_PhotoChoice.camera),
            ),
            if (_photoPath != null)
              ListTile(
                leading: const Icon(
                  Icons.delete_outline_rounded,
                  color: AppColors.alert,
                ),
                title: Text(
                  'Remove photo',
                  style: AppTypography.textTheme.titleMedium!.copyWith(
                    color: AppColors.alert,
                  ),
                ),
                onTap: () => Navigator.of(context).pop(_PhotoChoice.remove),
              ),
            const SizedBox(height: AppSpacing.xs),
          ],
        ),
      ),
    );

    switch (choice) {
      case null:
        return;
      case _PhotoChoice.remove:
        setState(() => _photoPath = null);
      case _PhotoChoice.gallery:
        await _pickPhoto(ImageSource.gallery);
      case _PhotoChoice.camera:
        await _pickPhoto(ImageSource.camera);
    }
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    setState(() => _busy = true);
    await widget.store.save(name: _name.text, photoPath: _photoPath);
    if (!mounted) return;
    Navigator.of(context).pop();
    AppFeedback.show(context, 'Profile saved on this phone.');
  }

  @override
  Widget build(BuildContext context) {
    // A preview store so the avatar reflects the picked photo before saving.
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppRadius.sheetTop,
        ),
        padding: EdgeInsets.fromLTRB(
          AppSpacing.gutter,
          AppSpacing.sm,
          AppSpacing.gutter,
          AppSpacing.lg + MediaQuery.paddingOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.borderStrong,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(widget.title, style: AppTypography.textTheme.headlineMedium),
            const SizedBox(height: 3),
            Text(widget.blurb, style: AppTypography.textTheme.bodyMedium),
            const SizedBox(height: AppSpacing.lg),

            Center(
              child: GestureDetector(
                onTap: _choosePhotoSource,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    _PreviewAvatar(path: _photoPath, name: _name.text),
                    Positioned(
                      right: -2,
                      bottom: -2,
                      child: Container(
                        width: 30,
                        height: 30,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppColors.teal,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.surface,
                            width: 2.5,
                          ),
                        ),
                        child: const Icon(
                          Icons.photo_camera_rounded,
                          size: 14,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            if (widget.editableName) ...[
              AppTextField(
                label: 'Your name',
                controller: _name,
                hint: 'What should we call you?',
                prefixIcon: Icons.person_outline_rounded,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _save(),
              ),
              const SizedBox(height: AppSpacing.lg),
            ],

            AppButton(
              label: 'Save',
              icon: Icons.check_rounded,
              variant: AppButtonVariant.accent,
              isLoading: _busy,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}

enum _PhotoChoice { gallery, camera, remove }

/// Shows the picked file before it is committed to the store, so nothing is
/// written to disk until Save is pressed.
class _PreviewAvatar extends StatelessWidget {
  const _PreviewAvatar({required this.path, required this.name});

  final String? path;
  final String name;

  @override
  Widget build(BuildContext context) {
    const double size = 92;
    final file = path == null ? null : File(path!);

    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(
        color: AppColors.surfaceMuted,
        shape: BoxShape.circle,
      ),
      child: file != null && file.existsSync()
          ? Image.file(file, width: size, height: size, fit: BoxFit.cover)
          : const Icon(
              Icons.person_rounded,
              size: 44,
              color: AppColors.navySoft,
            ),
    );
  }
}
