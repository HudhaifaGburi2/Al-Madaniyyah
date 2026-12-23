// The open land behind the hill (Hg, 2026-12-23): past the last gate the ground lies open,
// and every palm the child has planted stands on it, seen from the top of the climb.
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../tokens.dart';
import 'palm.dart';

/// Where a palm's foot stands, and how tall it is.
typedef LandSpot = ({Offset foot, double height});

/// Places for [count] palms between [horizon] and the near edge of [size]. The first
/// planted stand nearest, rows fill from the middle, and more palms stand closer together.
List<LandSpot> landSpots(int count, Size size, double horizon) {
  if (count <= 0) return const [];
  final depth = size.height - horizon;
  final columns = math.max(5, math.sqrt(count * size.width / (depth * 1.5)).ceil());
  final rows = math.max(4, (count / columns).ceil());
  final column = size.width / (columns + .5);
  final tall = math.min(depth * .5, column * 1.5);
  return [
    for (var i = 0; i < count; i++)
      () {
        final row = i ~/ columns, n = i % columns;
        final away = row / rows; // 0 near, towards 1 far
        final across = (n.isOdd ? 1 : -1) * ((n + 1) ~/ 2) + (row.isOdd ? .25 : -.25) + (columns.isEven ? -.5 : 0);
        return (
          foot: Offset(
            size.width / 2 + across * column * (1 - .12 * away),
            size.height - 8 - (depth - 24) * (1 - math.pow(1 - away, 1.35)),
          ),
          height: tall * (1 - .55 * away),
        );
      }(),
  ];
}

/// The palms on the open land; it lies over the hill's own ground, from [horizon] down.
class OpenLand extends StatefulWidget {
  const OpenLand({super.key, required this.palms, required this.horizon});
  final int palms;
  final double horizon;

  @override
  State<OpenLand> createState() => _OpenLandState();
}

class _OpenLandState extends State<OpenLand> {
  static const _sprite = Size(120, 130);
  double? _density;
  ui.Image? _palm;

  /// One palm drawn once and stamped for the rest, so hundreds scroll as lightly as one.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final density = MediaQuery.devicePixelRatioOf(context);
    if (density == _density) return;
    _density = density;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)..scale(density);
    paintPalm(canvas, Offset(_sprite.width / 2, _sprite.height), _sprite.height - 6, lean: .4);
    final picture = recorder.endRecording();
    _palm?.dispose();
    _palm = picture.toImageSync((_sprite.width * density).ceil(), (_sprite.height * density).ceil());
    picture.dispose();
  }

  @override
  void dispose() {
    _palm?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(size: Size.infinite, painter: _LandPainter(_palm!, widget.palms, widget.horizon)),
  );
}

class _LandPainter extends CustomPainter {
  const _LandPainter(this.palm, this.count, this.horizon);
  final ui.Image palm;
  final int count;
  final double horizon;

  @override
  void paint(Canvas canvas, Size size) {
    final from = Rect.fromLTWH(0, 0, palm.width.toDouble(), palm.height.toDouble());
    final paint = Paint()..filterQuality = FilterQuality.medium;
    final earth = Paint()..color = MdGrove.woodLight.withValues(alpha: .55);
    // Far ones first, so the near stand in front.
    for (final (i, spot) in landSpots(count, size, horizon).indexed.toList().reversed) {
      final h = spot.height, w = h * palm.width / palm.height;
      canvas
        ..save()
        ..translate(spot.foot.dx, spot.foot.dy)
        ..drawOval(Rect.fromCenter(center: Offset.zero, width: h * .34, height: h * .09), earth)
        ..scale(i % 3 == 1 ? -1 : 1, 1)
        ..drawImageRect(palm, from, Rect.fromLTWH(-w / 2, -h, w, h), paint)
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_LandPainter old) => old.palm != palm || old.count != count || old.horizon != horizon;
}
