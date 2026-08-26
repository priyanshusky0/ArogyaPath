import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';

/// Guards the illustrations that are meant to sit *on* a surface.
///
/// The van on the public home and the van on the operator sign-in are both
/// positioned by their bottom edge, so the artwork's own ground line has to
/// reach the bottom of the file. When it does not, the empty strip underneath
/// becomes a gap and the illustration reads as hovering above the card it is
/// supposed to be parked on. That is invisible in code review and easy to
/// reintroduce by re-exporting the art, so it is checked here instead.
Future<({int width, int height, int blankBottomRows})> _inspect(
  String path,
) async {
  final Uint8List bytes = await File(path).readAsBytes();
  final ui.Codec codec = await ui.instantiateImageCodec(bytes);
  final ui.Image image = (await codec.getNextFrame()).image;
  final ByteData data =
      (await image.toByteData(format: ui.ImageByteFormat.rawRgba))!;

  final int w = image.width;
  final int h = image.height;

  bool rowHasContent(int y) {
    for (var x = 0; x < w; x++) {
      final int i = (y * w + x) * 4;
      final int r = data.getUint8(i);
      final int g = data.getUint8(i + 1);
      final int b = data.getUint8(i + 2);
      final int a = data.getUint8(i + 3);
      // Content is anything neither transparent nor effectively white.
      if (a > 12 && !(r > 247 && g > 247 && b > 247)) return true;
    }
    return false;
  }

  var blank = 0;
  for (var y = h - 1; y >= 0; y--) {
    if (rowHasContent(y)) break;
    blank++;
  }
  return (width: w, height: h, blankBottomRows: blank);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // Measured as a share of the height, because that is what survives
  // scaling: the file is drawn at about 104pt, so what matters is the
  // fraction of the artwork that is empty, not a row count in the source.
  // The bug this catches was 4.9%, roughly 5pt of clear air under the wheels.
  // Anything under 2% is below a point on screen and invisible.
  const double allowedShare = 0.02;

  for (final path in const [
    'assets/hero_van.png',
    'assets/illus_van.png',
  ]) {
    test('$path has its ground line at the bottom of the file', () async {
      final info = await _inspect(path);
      final double share = info.blankBottomRows / info.height;
      expect(
        share,
        lessThanOrEqualTo(allowedShare),
        reason:
            '$path is ${info.width}x${info.height} with '
            '${info.blankBottomRows} empty rows below its artwork '
            '(${(share * 100).toStringAsFixed(1)}% of its height). That shows '
            'up as a gap between the illustration and the surface it is meant '
            'to rest on, because both are positioned by their bottom edge. '
            'Trim the file.',
      );
    });
  }
}
