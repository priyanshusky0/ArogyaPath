import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../data/models/healthcare_van.dart';

/// A van's pin on the map.
///
/// The shape is the ArogyaPath marker; the colour is the van's status, so a
/// glance at the map answers the only question that matters — can I go there
/// right now?
class VanMarker extends StatelessWidget {
  const VanMarker({
    super.key,
    required this.van,
    this.selected = false,
    this.onTap,
  });

  final HealthcareVan van;
  final bool selected;
  final VoidCallback? onTap;

  static const double width = 46;
  static const double height = 56;

  @override
  Widget build(BuildContext context) {
    final Color color = van.status.color;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedScale(
        scale: selected ? 1.18 : 1,
        duration: AppMotion.base,
        curve: AppMotion.emphasised,
        child: SizedBox(
          width: width,
          height: height,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2.6),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.shadow.withValues(
                        alpha: selected ? 0.35 : 0.22,
                      ),
                      blurRadius: selected ? 14 : 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.local_shipping_rounded,
                  size: 17,
                  color: Colors.white,
                ),
              ),
              // The stem that points at the actual coordinate.
              CustomPaint(
                size: const Size(14, 9),
                painter: _StemPainter(color: color),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StemPainter extends CustomPainter {
  const _StemPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();

    canvas.drawPath(
      path,
      Paint()
        ..color = AppColors.shadow.withValues(alpha: 0.18)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
    );
    canvas.drawPath(path, Paint()..color = Colors.white);
    canvas.drawPath(
      Path()
        ..moveTo(2.2, 0)
        ..lineTo(size.width - 2.2, 0)
        ..lineTo(size.width / 2, size.height - 3.2)
        ..close(),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_StemPainter old) => old.color != color;
}

/// "You are here" — a soft ring around a solid dot, the same language the
/// route canvas uses for a live GPS ping.
class UserLocationMarker extends StatefulWidget {
  const UserLocationMarker({super.key});

  static const double size = 44;

  @override
  State<UserLocationMarker> createState() => _UserLocationMarkerState();
}

class _UserLocationMarkerState extends State<UserLocationMarker>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final double t = _controller.value;
        return Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 14 + t * 30,
              height: 14 + t * 30,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.info.withValues(alpha: 0.22 * (1 - t)),
              ),
            ),
            child!,
          ],
        );
      },
      child: Container(
        width: 16,
        height: 16,
        decoration: BoxDecoration(
          color: AppColors.info,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 2.6),
          boxShadow: [
            BoxShadow(
              color: AppColors.shadow.withValues(alpha: 0.3),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
      ),
    );
  }
}
