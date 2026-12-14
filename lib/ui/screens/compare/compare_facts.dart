import 'package:wonders/common_libs.dart';
import 'package:wonders/logic/data/wonder_data.dart';
import 'package:wonders/ui/screens/compare/comparison.dart';

class CompareFacts extends StatelessWidget {
  const CompareFacts({super.key, required this.pair});
  final Comparison pair;
  @override
  Widget build(BuildContext context) {
    final colors = $styles.colors;
    final inset = $styles.insets.sm;
    Widget fact(WonderData data) => Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          radius: 24 * $styles.scale,
          backgroundColor: data.type.bgColor,
          child: Text(
            data.title.characters.first,
            style: $styles.text.wonderTitle.copyWith(color: colors.offWhite, fontSize: 20),
          ),
        ),
        Gap(inset),
        Expanded(
          child: Text(data.callout1, style: $styles.text.body.copyWith(color: colors.body, height: 1.45)),
        ),
      ],
    );
    Widget explore(WonderData data) {
      final label = $strings.compareExplore(data.title);
      return Expanded(
        child: TextButton(
          style: TextButton.styleFrom(
            shape: const StadiumBorder(),
            backgroundColor: data.type.bgColor,
            minimumSize: Size(double.infinity, $styles.insets.xxl),
            padding: EdgeInsets.symmetric(horizontal: $styles.insets.xs, vertical: $styles.insets.xs),
          ),
          onPressed: () => context.push(ScreenPaths.wonderDetails(data.type, tabIndex: 0)),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: $styles.text.bodySmallBold.copyWith(color: colors.white),
          ),
        ),
      );
    }

    return Column(
      children: [
        fact(pair.left),
        Divider(height: $styles.insets.xl, color: colors.accent2),
        fact(pair.right),
        Gap($styles.insets.xl),
        Row(children: [explore(pair.left), Gap(inset), explore(pair.right)]),
      ],
    );
  }
}
