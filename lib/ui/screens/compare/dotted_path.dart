import 'package:wonders/common_libs.dart';

void drawDots(Canvas canvas, Path path, Color color, {double spacing = 6, double radius = 1}) {
  final paint = Paint()..color = color;
  for (final segment in path.computeMetrics()) {
    for (double d = 0; d < segment.length; d += spacing) {
      final tangent = segment.getTangentForOffset(d);
      if (tangent != null) canvas.drawCircle(tangent.position, radius, paint);
    }
  }
}
