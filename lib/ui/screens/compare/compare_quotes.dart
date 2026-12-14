import 'package:wonders/common_libs.dart';
import 'package:wonders/ui/screens/compare/comparison.dart';

class CompareQuotes extends StatefulWidget {
  const CompareQuotes({super.key, required this.pair});
  final Comparison pair;
  @override
  State<CompareQuotes> createState() => _CompareQuotesState();
}

class _CompareQuotesState extends State<CompareQuotes> {
  static const fraction = .86;
  final controller = PageController(viewportFraction: fraction);
  int page = 0;
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final inset = $styles.insets.md;
    final colors = $styles.colors;
    return Column(
      children: [
        SizedBox(
          height: 224 * $styles.scale,
          child: PageView(
            controller: controller,
            padEnds: false,
            onPageChanged: (index) => setState(() => page = index),
            children: [
              for (final data in [widget.pair.left, widget.pair.right])
                Padding(
                  padding: EdgeInsets.only(left: inset),
                  child: Container(
                    padding: EdgeInsets.all(inset),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular($styles.corners.lg),
                      color: data.type.bgColor,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '“',
                          style: $styles.text.wonderTitle.copyWith(
                            fontSize: 42,
                            color: colors.offWhite.withValues(alpha: .45),
                          ),
                        ),
                        Expanded(
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: LayoutBuilder(
                              builder: (_, constraints) => FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: SizedBox(
                                  width: constraints.maxWidth,
                                  child: Text(
                                    '${data.pullQuote2}”',
                                    style: $styles.text.quote2.copyWith(
                                      fontSize: 17,
                                      height: 1.4,
                                      color: colors.offWhite,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        Gap($styles.insets.sm),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            '—  ${data.pullQuote2Author.toUpperCase()}',
                            style: $styles.text.h4.copyWith(color: colors.offWhite, letterSpacing: 1.6, fontSize: 10),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        Gap($styles.insets.sm),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (int i = 0; i < 2; i++)
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: i == page ? 22 : 7,
                height: 7,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: i == page ? colors.black : colors.accent2,
                ),
              ),
          ],
        ),
      ],
    );
  }
}
