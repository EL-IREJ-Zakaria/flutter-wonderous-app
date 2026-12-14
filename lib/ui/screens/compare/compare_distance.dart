import 'package:wonders/common_libs.dart';
import 'package:wonders/logic/data/wonder_data.dart';
import 'package:wonders/ui/screens/compare/comparison.dart';
import 'package:wonders/ui/screens/compare/dotted_path.dart';

class CompareDistance extends StatelessWidget {
  const CompareDistance({super.key, required this.pair});
  final Comparison pair;
  @override
  Widget build(BuildContext context) {
    final colors = $styles.colors;
    final text = $styles.text;
    final distance = formatNumber(pair.distanceKm);
    final parts = $strings.compareKm(distance).split(distance);
    Widget point(WonderData data) => Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(shape: BoxShape.circle, color: data.type.bgColor.withValues(alpha: .55)),
      child: CircleAvatar(radius: 6, backgroundColor: Color.lerp(data.type.bgColor, colors.white, .4)),
    );
    Widget location(WonderData data, CrossAxisAlignment align) => Expanded(
      child: Column(
        crossAxisAlignment: align,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              data.title.toUpperCase(),
              style: text.h4.copyWith(color: colors.accent2, fontSize: 11, letterSpacing: 1.6),
            ),
          ),
          Gap($styles.insets.xs),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(data.coordinates, style: text.monoTitleFont.copyWith(color: colors.offWhite, fontSize: 12)),
          ),
        ],
      ),
    );
    return Container(
      padding: EdgeInsets.all($styles.insets.md),
      decoration: BoxDecoration(color: colors.black, borderRadius: BorderRadius.circular($styles.corners.lg)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '03   /   ${$strings.compareDistance.toUpperCase()}',
            style: text.h4.copyWith(fontSize: 10 * $styles.scale, letterSpacing: 2.4, color: colors.accent1),
          ),
          Gap($styles.insets.md),
          SizedBox(
            width: double.infinity,
            height: 118,
            child: Stack(
              alignment: Alignment.bottomCenter,
              children: [
                Positioned.fill(bottom: 17, child: CustomPaint(painter: _Arc(colors.accent1))),
                FractionallySizedBox(
                  widthFactor: .82,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [point(pair.left), point(pair.right)],
                  ),
                ),
                Positioned(
                  bottom: 22,
                  left: 48,
                  right: 48,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(text: parts.first),
                          TextSpan(
                            text: distance,
                            style: text.wonderTitle.copyWith(fontSize: 34, color: colors.offWhite),
                          ),
                          TextSpan(text: parts.last),
                        ],
                      ),
                      style: text.title2.copyWith(color: colors.accent1),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Gap($styles.insets.md),
          Row(
            children: [
              location(pair.left, CrossAxisAlignment.start),
              Gap($styles.insets.sm),
              location(pair.right, CrossAxisAlignment.end),
            ],
          ),
        ],
      ),
    );
  }
}

class _Arc extends CustomPainter {
  const _Arc(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final dx = size.width * .09 + 17;
    drawDots(
      canvas,
      Path()
        ..moveTo(dx, size.height)
        ..quadraticBezierTo(size.width / 2, -58, size.width - dx, size.height),
      color,
      spacing: 8,
      radius: 1.5,
    );
  }

  @override
  bool shouldRepaint(_Arc old) => old.color != color;
}
