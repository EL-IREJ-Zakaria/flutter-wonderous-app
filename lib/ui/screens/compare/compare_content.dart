import 'package:wonders/common_libs.dart';
import 'package:wonders/ui/screens/compare/comparison.dart';

import 'package:wonders/ui/screens/compare/compare_timeline.dart';
import 'package:wonders/ui/screens/compare/compare_numbers.dart';
import 'package:wonders/ui/screens/compare/compare_distance.dart';
import 'package:wonders/ui/screens/compare/compare_quotes.dart';
import 'package:wonders/ui/screens/compare/compare_facts.dart';

class CompareContent extends StatelessWidget {
  const CompareContent({super.key, required this.pair});
  final Comparison pair;

  @override
  Widget build(BuildContext context) {
    final inset = $styles.insets.md;
    Widget section(int index, String label, Widget child, {bool bleed = false}) => Padding(
      padding: EdgeInsets.only(top: index == 1 ? $styles.insets.lg : $styles.insets.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: inset),
            child: Text(
              '0$index   /   ${label.toUpperCase()}',
              style: $styles.text.h4.copyWith(
                fontSize: 10 * $styles.scale,
                letterSpacing: 2.4,
                color: $styles.colors.accent3,
              ),
            ),
          ),
          Gap($styles.insets.sm),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: bleed ? 0 : inset),
            child: child,
          ),
        ],
      ),
    );
    return Container(
      decoration: BoxDecoration(
        color: $styles.colors.offWhite,
        borderRadius: BorderRadius.vertical(top: Radius.circular($styles.corners.lg)),
      ),
      child: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: $styles.sizes.maxContentWidth1),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                section(1, $strings.compareTimeline, CompareTimeline(pair: pair)),
                section(2, $strings.compareNumbers, CompareNumbers(pair: pair)),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: inset).copyWith(top: $styles.insets.xl),
                  child: CompareDistance(pair: pair),
                ),
                section(
                  4,
                  $strings.compareQuotes,
                  CompareQuotes(key: ValueKey((pair.left.type, pair.right.type)), pair: pair),
                  bleed: true,
                ),
                section(5, $strings.compareFacts, CompareFacts(pair: pair)),
                Gap($styles.insets.xxl),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
