import 'dart:io';

import 'package:flutter/material.dart';

import '../../../app/app_services.dart';
import '../../../core/models/auth_session.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../public/widgets/edit_profile_sheet.dart';

/// A staff member's face on the van handset.
///
/// Falls back to their initials from the signed-in session. Tapping opens the
/// photo picker; the name is not editable here because it comes from their
/// account, not from the phone.
class StaffAvatar extends StatelessWidget {
  const StaffAvatar({
    super.key,
    required this.session,
    this.size = 46,
    this.editable = true,
  });

  final AuthSession? session;
  final double size;
  final bool editable;

  @override
  Widget build(BuildContext context) {
    final store = AppServices.of(context).staffProfile;

    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final File? photo = store.photoFile;

        final avatar = Container(
          width: size,
          height: size,
          alignment: Alignment.center,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: AppColors.surfaceMuted,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.border),
          ),
          child: photo != null
              ? Image.file(
                  photo,
                  width: size,
                  height: size,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) =>
                      _Initials(session: session, size: size),
                )
              : _Initials(session: session, size: size),
        );

        if (!editable) return avatar;

        return GestureDetector(
          onTap: () => EditProfileSheet.show(
            context,
            store,
            editableName: false,
            title: 'Your photo',
            blurb:
                'Helps people at the van know who they are speaking to. '
                'Stored on this phone only.',
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              avatar,
              Positioned(
                right: -1,
                bottom: -1,
                child: Container(
                  width: size * 0.38,
                  height: size * 0.38,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.teal,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.canvas, width: 2),
                  ),
                  child: Icon(
                    Icons.photo_camera_rounded,
                    size: size * 0.19,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Initials extends StatelessWidget {
  const _Initials({required this.session, required this.size});

  final AuthSession? session;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Text(
      session?.initials ?? 'S',
      style: AppTypography.textTheme.titleLarge!.copyWith(
        fontSize: size * 0.34,
        color: AppColors.navy,
      ),
    );
  }
}
