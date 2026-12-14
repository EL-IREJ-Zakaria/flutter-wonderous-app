import 'package:wonders/common_libs.dart';
import 'package:wonders/logic/data/wonder_data.dart';
import 'package:wonders/ui/screens/compare/comparison.dart';
import 'package:wonders/logic/common/string_utils.dart';
import 'package:wonders/ui/screens/compare/dotted_path.dart';

class CompareTimeline extends StatelessWidget {
  const CompareTimeline({super.key, required this.pair});
  final Comparison pair;

  @override
  Widget build(BuildContext context) {
    final years = formatNumber(pair.yearsApart);
    final parts = $strings.compareStarted(years).split(years);
    final earlier = pair.left.startYr <= pair.right.startYr ? pair.left : pair.right;
    final later = earlier == pair.left ? pair.right : pair.left;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(
            children: [
              TextSpan(text: parts.first),
              TextSpan(
                text: years,
                style: TextStyle(color: $styles.colors.accent3),
              ),
              TextSpan(text: parts.last),
            ],
          ),
          style: $styles.text.h3.copyWith(color: $styles.colors.black),
        ),
        Gap($styles.insets.md),
        LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            double x(int year) => width * pair.position(year);
            Widget bar(WonderData data, double top) {
              final start = x(data.startYr);
              final length = max(4.0, x(data.endYr) - start);
              final label =
                  '${data.title.toUpperCase()}   ${StringUtils.formatYr(data.startYr)} – ${StringUtils.formatYr(data.endYr)}';
              return Positioned(
                top: top,
                left: 0,
                right: 0,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.only(left: min(start, max(0.0, width - 180))),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          label,
                          style: $styles.text.h4.copyWith(color: data.type.bgColor, fontSize: 10, letterSpacing: 1),
                        ),
                      ),
                    ),
                    const Gap(5),
                    Container(
                      margin: EdgeInsets.only(left: min(start, width - length)),
                      height: 13,
                      width: length,
                      decoration: BoxDecoration(color: data.type.bgColor, borderRadius: BorderRadius.circular(12)),
                    ),
                  ],
                ),
              );
            }

            return SizedBox(
              height: 144,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _Axis(
                        x(earlier.startYr),
                        x(later.startYr),
                        $styles.colors.accent1,
                        $styles.colors.accent2,
                      ),
                    ),
                  ),
                  bar(earlier, 25),
                  bar(later, 71),
                  for (final year in pair.ticks)
                    Positioned(
                      top: 123,
                      left: (x(year) - 30).clamp(0, width - 60),
                      width: 60,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: year == pair.ticks.first
                            ? Alignment.centerLeft
                            : year == pair.ticks.last
                            ? Alignment.centerRight
                            : Alignment.center,
                        child: Text(
                          year == 0 ? '0' : StringUtils.formatYr(year),
                          style: $styles.text.monoTitleFont.copyWith(fontSize: 10, color: $styles.colors.caption),
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}

class _Axis extends CustomPainter {
  const _Axis(this.start, this.end, this.accent, this.line);
  final double start, end;
  final Color accent, line;
  @override
  void paint(Canvas canvas, Size size) {
    drawDots(
      canvas,
      Path()
        ..moveTo(start, 19)
        ..lineTo(start, 6)
        ..lineTo(end, 6)
        ..lineTo(end, 19),
      accent,
      spacing: 5,
      radius: 1.25,
    );
    final paint = Paint()..color = line;
    canvas.drawLine(const Offset(0, 113), Offset(size.width, 113), paint);
    for (int i = 0; i <= 4; i++) {
      final x = size.width * i / 4;
      canvas.drawLine(Offset(x, 107), Offset(x, 117), paint);
    }
  }

  @override
  bool shouldRepaint(_Axis old) => start != old.start || end != old.end || accent != old.accent || line != old.line;
}
