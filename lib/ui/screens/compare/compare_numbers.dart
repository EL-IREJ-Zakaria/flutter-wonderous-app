import 'package:wonders/common_libs.dart';
import 'package:wonders/logic/data/wonder_data.dart';
import 'package:wonders/ui/screens/compare/comparison.dart';
import 'package:wonders/logic/common/string_utils.dart';

class CompareNumbers extends StatelessWidget {
  const CompareNumbers({super.key, required this.pair});
  final Comparison pair;
  @override
  Widget build(BuildContext context) {
    final a = pair.left, b = pair.right;
    final year = DateTime.now().year;
    Widget value(WonderData data, String label) => FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        label,
        style: $styles.text.wonderTitle.copyWith(fontSize: 21 * $styles.scale, height: 1.25, color: data.type.bgColor),
      ),
    );
    Widget title(WonderData data, Alignment alignment) => Expanded(
      child: FittedBox(
        alignment: alignment,
        fit: BoxFit.scaleDown,
        child: Text(
          data.title.toUpperCase(),
          style: $styles.text.h4.copyWith(color: data.type.bgColor, letterSpacing: 1.5),
        ),
      ),
    );
    Widget metric(String label, int left, int right, {bool date = false}) {
      Widget bar(WonderData data, int amount, Alignment alignment) => Expanded(
        flex: 3,
        child: LayoutBuilder(
          builder: (_, constraints) {
            final width = constraints.maxWidth;
            return Align(
              alignment: alignment,
              child: Container(
                width: max(4.0, width * amount / max(left, right)),
                height: 12,
                decoration: BoxDecoration(color: data.type.bgColor, borderRadius: BorderRadius.circular(8)),
              ),
            );
          },
        ),
      );
      return Column(
        children: [
          Gap(12),
          Text(
            label.toUpperCase(),
            style: $styles.text.h4.copyWith(color: $styles.colors.caption, fontSize: 12, letterSpacing: 1.5),
          ),
          Gap($styles.insets.xxs),
          if (date)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(child: value(a, StringUtils.formatYr(left))),
                Gap($styles.insets.md),
                Flexible(child: value(b, StringUtils.formatYr(right))),
              ],
            )
          else
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: Align(alignment: Alignment.centerRight, child: value(a, formatNumber(left))),
                ),
                Gap($styles.insets.xs),
                bar(a, left, Alignment.centerRight),
                bar(b, right, Alignment.centerLeft),
                Gap($styles.insets.xs),
                Expanded(
                  flex: 2,
                  child: Align(alignment: Alignment.centerLeft, child: value(b, formatNumber(right))),
                ),
              ],
            ),
        ],
      );
    }

    return Column(
      children: [
        Row(children: [title(a, Alignment.centerLeft), Gap($styles.insets.sm), title(b, Alignment.centerRight)]),
        metric($strings.compareBuild, a.yearsToBuild, b.yearsToBuild),
        metric($strings.compareAge, a.ageIn(year), b.ageIn(year)),
        metric($strings.compareCompleted, a.endYr, b.endYr, date: true),
      ],
    );
  }
}
