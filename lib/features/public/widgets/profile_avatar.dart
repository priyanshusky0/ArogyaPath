import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../data/stores/user_profile_store.dart';

/// The person's photo, their initials, or a neutral figure — in that order of
/// preference. Rebuilds itself whenever the stored profile changes.
class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({
    super.key,
    required this.store,
    this.size = 42,
    this.onTap,
    this.showBorder = true,
  });

  final UserProfileStore store;
  final double size;
  final VoidCallback? onTap;
  final bool showBorder;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final file = store.photoFile;
        final initials = store.initials;

        Widget content;
        if (file != null) {
          content = ClipOval(
            child: Image.file(
              file,
              width: size,
              height: size,
              fit: BoxFit.cover,
              // A photo that has been deleted from the gallery should degrade
              // to initials, not to a broken-image glyph.
              errorBuilder: (_, _, _) =>
                  _Fallback(initials: initials, size: size),
            ),
          );
        } else {
          content = _Fallback(initials: initials, size: size);
        }

        final avatar = Container(
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.surfaceMuted,
            shape: BoxShape.circle,
            border: showBorder ? Border.all(color: AppColors.border) : null,
          ),
          clipBehavior: Clip.antiAlias,
          child: content,
        );

        if (onTap == null) return avatar;
        return GestureDetector(onTap: onTap, child: avatar);
      },
    );
  }
}

class _Fallback extends StatelessWidget {
  const _Fallback({required this.initials, required this.size});

  final String initials;
  final double size;

  @override
  Widget build(BuildContext context) {
    if (initials.isEmpty) {
      return Icon(
        Icons.person_rounded,
        size: size * 0.5,
        color: AppColors.navySoft,
      );
    }
    return Center(
      child: Text(
        initials,
        style: AppTypography.textTheme.titleLarge!.copyWith(
          fontSize: size * 0.36,
          color: AppColors.navy,
        ),
      ),
    );
  }
}
