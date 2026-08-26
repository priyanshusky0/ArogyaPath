import 'package:flutter/material.dart';

/// A clinic building for the organisation sign-in.
///
/// Drawn rather than photographed so it matches the van artwork exactly: the
/// same flat blocks, the same mint and teal, the same soft ground shadow. The
/// palette below is sampled from the van illustration, so the two sign-in
/// screens read as one set.
///
/// It builds itself on arrival: each block rises from behind the sheet, the
/// palest and furthest first and the clinic carrying the cross last, so the
/// skyline assembles instead of sliding on as one slab. Buildings do not
/// drive, which is why this is not the van's motion.
class OrganisationIllustration extends StatefulWidget {
  const OrganisationIllustration({
    super.key,
    this.height = 132,
    this.delay = const Duration(milliseconds: 260),
  });

  final double height;

  /// Lets the heading land before the skyline starts arriving.
  final Duration delay;

  @override
  State<OrganisationIllustration> createState() =>
      _OrganisationIllustrationState();
}

class _OrganisationIllustrationState extends State<OrganisationIllustration>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1300),
  );

  /// Back to front. The clinic is the subject, so it arrives last and the eye
  /// finishes on it.
  static const List<(double, double)> _windows = [
    (0.00, 0.52), // left flanking block
    (0.10, 0.64), // right flanking block
    (0.21, 0.78), // side wing
    (0.34, 1.00), // main block with the cross
  ];

  late final List<CurvedAnimation> _rise = [
    for (final (begin, end) in _windows)
      CurvedAnimation(
        parent: _controller,
        curve: Interval(begin, end, curve: Curves.easeOutCubic),
      ),
  ];

  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;

    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      _controller.value = 1;
      return;
    }
    Future<void>.delayed(widget.delay, () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    for (final curve in _rise) {
      curve.dispose();
    }
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // AspectRatio rather than a width worked out from [height]: the parent
    // may hand back less height than was asked for on a short screen, and a
    // width fixed to the requested height would then draw the buildings
    // squat instead of smaller. Matches the van crop's proportions so both
    // sign-in screens balance the same.
    return SizedBox(
      height: widget.height,
      child: AspectRatio(
        aspectRatio: 1.89,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) => CustomPaint(
            painter: _OrganisationPainter(
              rise: [for (final curve in _rise) curve.value],
            ),
          ),
        ),
      ),
    );
  }
}

class _OrganisationPainter extends CustomPainter {
  const _OrganisationPainter({required this.rise});

  /// How far each block has arrived, 0 to 1, in draw order.
  final List<double> rise;

  // Sampled from the van artwork.
  static const Color _mintPale = Color(0xFFE4F2EA);
  static const Color _mint = Color(0xFFCDE9DA);
  static const Color _mintDeep = Color(0xFFB4DFCB);
  static const Color _teal = Color(0xFF2E8C7B);
  static const Color _navy = Color(0xFF17414F);
  static const Color _white = Color(0xFFFDFEFE);
  static const Color _shadow = Color(0x11224A55);

  /// Draws [body] shifted down by however far this block still has to travel,
  /// which puts it under the sheet until it arrives.
  ///
  /// The distances are longer than each block's own height so it starts well
  /// clear of the box. A shorter drop technically animated but was over
  /// before the eye found it, which read as nothing happening at all.
  void _rising(Canvas canvas, double t, double distance, void Function() body) {
    canvas.save();
    canvas.translate(0, (1 - t) * distance);
    body();
    canvas.restore();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    // Clip to the box so a block that has not arrived yet is genuinely
    // hidden below the ground line. Without this the reveal depends on
    // whatever happens to clip further up the tree, which differs between
    // layouts, and a block part-way through its travel can spill past the
    // sheet edge.
    canvas.clipRect(Rect.fromLTWH(0, 0, w, h));

    // The ground line is the last thing in the box, with only enough room
    // under it for the shadow. Anything more became a visible gap between the
    // buildings and the sheet they are supposed to be standing on, which read
    // as the illustration hovering.
    final double ground = h * 0.985;

    // The ground arrives with the first block, so there is never a line
    // hanging in the air with nothing standing on it.
    final double groundIn = rise.first;

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.5, ground + h * 0.008),
        width: w * 0.78,
        height: h * 0.04,
      ),
      Paint()
        ..color = _shadow.withValues(alpha: 0.067 * groundIn)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
    );

    // Two flanking blocks, palest and furthest back.
    _rising(canvas, rise[0], h * 0.95, () {
      _block(
        canvas,
        Rect.fromLTRB(w * 0.06, h * 0.42, w * 0.26, ground),
        _mintPale,
        5,
      );
    });

    _rising(canvas, rise[1], h * 1.05, () {
      _block(
        canvas,
        Rect.fromLTRB(w * 0.76, h * 0.34, w * 0.95, ground),
        _mintPale,
        5,
      );
      _windowGrid(
        canvas,
        Rect.fromLTRB(w * 0.79, h * 0.40, w * 0.92, h * 0.74),
        2,
        3,
        _white.withValues(alpha: 0.75),
      );
    });

    // Side wing.
    _rising(canvas, rise[2], h * 0.85, () {
      _block(
        canvas,
        Rect.fromLTRB(w * 0.20, h * 0.52, w * 0.38, ground),
        _mint,
        6,
      );
      _windowGrid(
        canvas,
        Rect.fromLTRB(w * 0.235, h * 0.58, w * 0.345, h * 0.80),
        2,
        2,
        _white,
      );
    });

    // Main block, the one carrying the cross.
    _rising(canvas, rise[3], h * 1.25, () {
      final Rect main = Rect.fromLTRB(w * 0.36, h * 0.20, w * 0.68, ground);
      _block(canvas, main, _mintDeep, 8);

      // Roof band, echoing the van's light bar.
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTRB(
            main.left - w * 0.02,
            h * 0.155,
            main.right + w * 0.02,
            h * 0.215,
          ),
          topLeft: const Radius.circular(5),
          topRight: const Radius.circular(5),
        ),
        Paint()..color = _teal,
      );

      // The medical cross, same proportions as the one on the van's flank.
      final Offset c = Offset(main.center.dx, h * 0.40);
      final double arm = w * 0.058;
      final double thick = arm * 0.42;
      final crossPaint = Paint()..color = _teal;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: c, width: arm, height: thick),
          Radius.circular(thick * 0.28),
        ),
        crossPaint,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: c, width: thick, height: arm),
          Radius.circular(thick * 0.28),
        ),
        crossPaint,
      );

      // Windows and a doorway on the main block.
      _windowGrid(
        canvas,
        Rect.fromLTRB(
          main.left + w * 0.025,
          h * 0.50,
          main.right - w * 0.025,
          h * 0.70,
        ),
        3,
        2,
        _white,
      );

      final Rect door = Rect.fromLTRB(
        main.center.dx - w * 0.035,
        h * 0.74,
        main.center.dx + w * 0.035,
        ground,
      );
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          door,
          topLeft: const Radius.circular(14),
          topRight: const Radius.circular(14),
        ),
        Paint()..color = _navy.withValues(alpha: 0.82),
      );
    });

    // Ground line.
    canvas.drawLine(
      Offset(w * 0.02, ground),
      Offset(w * 0.98, ground),
      Paint()
        ..color = _navy.withValues(alpha: 0.10 * groundIn)
        ..strokeWidth = 1.4
        ..strokeCap = StrokeCap.round,
    );
  }

  void _block(Canvas canvas, Rect rect, Color colour, double radius) {
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        rect,
        topLeft: Radius.circular(radius),
        topRight: Radius.circular(radius),
      ),
      Paint()..color = colour,
    );
  }

  /// A grid of window panes inside [area].
  void _windowGrid(
    Canvas canvas,
    Rect area,
    int columns,
    int rows,
    Color colour,
  ) {
    final double gapX = area.width / (columns * 2 - 1);
    final double gapY = area.height / (rows * 2 - 1);
    final paint = Paint()..color = colour;

    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < columns; c++) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(
              area.left + c * 2 * gapX,
              area.top + r * 2 * gapY,
              gapX,
              gapY,
            ),
            const Radius.circular(1.5),
          ),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_OrganisationPainter oldDelegate) {
    for (var i = 0; i < rise.length; i++) {
      if (oldDelegate.rise[i] != rise[i]) return true;
    }
    return false;
  }
}
