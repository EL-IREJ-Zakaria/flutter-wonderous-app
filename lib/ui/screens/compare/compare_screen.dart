import 'package:wonders/ui/screens/compare/compare_content.dart';
import 'package:wonders/common_libs.dart';
import 'package:wonders/logic/data/wonder_data.dart';
import 'package:wonders/ui/screens/compare/compare_header.dart';
import 'package:wonders/ui/screens/compare/compare_placeholder.dart';
import 'package:wonders/ui/screens/compare/comparison.dart';
import 'package:wonders/ui/screens/compare/wonder_picker.dart';

class CompareScreen extends StatefulWidget {
  const CompareScreen({super.key, this.initialLeft = WonderType.colosseum, this.initialRight = WonderType.petra});
  final WonderType initialLeft;
  final WonderType initialRight;

  @override
  State<CompareScreen> createState() => _CompareScreenState();
}

class _CompareScreenState extends State<CompareScreen> {
  late WonderData left = wondersLogic.getData(widget.initialLeft);
  late WonderData right = wondersLogic.getData(widget.initialRight);
  Future<void>? photos;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (left.type != right.type) photos ??= _precache();
  }

  Future<void> _precache() => Future.wait([
    precacheImage(AssetImage(left.type.photo1), context),
    precacheImage(AssetImage(right.type.photo1), context),
  ]);

  Future<void> _pick(bool changeLeft) async {
    final selected = await showModalBottomSheet<WonderData>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      constraints: BoxConstraints(
        maxWidth: $styles.sizes.maxContentWidth2,
        maxHeight: MediaQuery.sizeOf(context).height * .92,
      ),
      backgroundColor: $styles.colors.offWhite,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular($styles.corners.lg))),
      builder: (_) =>
          WonderPicker(left: changeLeft, current: changeLeft ? left : right, other: changeLeft ? right : left),
    );
    if (!mounted || selected == null || selected == (changeLeft ? left : right)) return;
    setState(() {
      if (changeLeft) {
        left = selected;
      } else {
        right = selected;
      }
      photos = _precache();
    });
  }

  void _swap() => setState(() {
    final oldLeft = left;
    left = right;
    right = oldLeft;
  });

  @override
  Widget build(BuildContext context) {
    final pair = Comparison(left, right);
    return ColoredBox(
      color: $styles.colors.offWhite,
      child: SafeArea(
        top: false,
        bottom: false,
        child: FutureBuilder<void>(
          future: photos,
          builder: (_, snapshot) {
            if (left.type == right.type) {
              return ComparePlaceholder(onChange: () => _pick(false));
            }
            if (snapshot.connectionState != ConnectionState.done) return const ComparePlaceholder();
            return SingleChildScrollView(
              child: Stack(
                children: [
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: CompareHeader(pair: pair, onChange: _pick, onSwap: _swap),
                  ),
                  Padding(
                    padding: EdgeInsets.only(
                      top: CompareHeader.sheetTop(context),
                    ),
                    child: CompareContent(pair: pair),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
