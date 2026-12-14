import 'package:wonders/common_libs.dart';
import 'package:wonders/logic/data/wonder_data.dart';
import 'package:wonders/ui/common/controls/app_header.dart';
import 'package:wonders/ui/screens/compare/comparison.dart';
import 'package:wonders/ui/screens/compare/dotted_path.dart';

class CompareHeader extends StatelessWidget {
  const CompareHeader({super.key, required this.pair, required this.onChange, required this.onSwap});

  final Comparison pair;
  final ValueChanged<bool> onChange;
  final VoidCallback onSwap;

  static double topInset(BuildContext context) => max(36.0, MediaQuery.paddingOf(context).top);
  static double sheetTop(BuildContext context) => topInset(context) + 468 * $styles.scale;

  @override
  Widget build(BuildContext context) {
    final inset = $styles.insets.md;
    final paper = $styles.colors.offWhite;
    final top = topInset(context);
    return SizedBox(
      height: sheetTop(context) + $styles.corners.lg,
      child: Stack(
        fit: StackFit.expand,
        children: [
          _Backdrop(pair.right, left: false),
          ClipPath(clipper: const CompareDiagonal(), child: _Backdrop(pair.left, left: true)),
          CustomPaint(painter: _Seam(paper)),
          Positioned(
            top: top + 80 * $styles.scale,
            left: inset,
            right: inset,
            child: _Heading(pair.left, left: true, onChange: () => onChange(true)),
          ),
          Positioned(
            bottom: 54 * $styles.scale,
            left: inset,
            right: inset,
            child: _Heading(pair.right, left: false, onChange: () => onChange(false)),
          ),
          Center(
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: paper),
              ),
              child: CircleAvatar(
                radius: 34 * $styles.scale,
                backgroundColor: paper,
                child: Text($strings.compareVs, style: $styles.text.quote2.copyWith(color: $styles.colors.black)),
              ),
            ),
          ),
          Align(
            alignment: Alignment.topCenter,
            child: Padding(
              padding: EdgeInsets.only(top: top - MediaQuery.paddingOf(context).top),
              child: AppHeader(
                isTransparent: true,
                title: $strings.compareTitle,
                trailing: (_) => CircleBtn(
                  semanticLabel: $strings.compareSwap,
                  bgColor: Colors.black26,
                  onPressed: onSwap,
                  child: Icon(Icons.swap_horiz_rounded, color: paper),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.data, {required this.left, required this.onChange});
  final WonderData data;
  final bool left;
  final VoidCallback onChange;

  @override
  Widget build(BuildContext context) {
    final text = $styles.text;
    final color = $styles.colors.white;
    final align = left ? Alignment.centerLeft : Alignment.centerRight;
    return Align(
      alignment: align,
      child: FractionallySizedBox(
        widthFactor: .64,
        child: SizedBox(
          height: 142 * $styles.scale,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: align,
            child: Column(
              crossAxisAlignment: left ? CrossAxisAlignment.start : CrossAxisAlignment.end,
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: Colors.black38,
                    borderRadius: BorderRadius.circular($styles.corners.sm),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  child: Text(
                    data.regionTitle.toUpperCase(),
                    style: text.h4.copyWith(color: color, letterSpacing: 2, fontSize: 10),
                  ),
                ),
                Gap($styles.insets.xs),
                Text(
                  data.title,
                  style: text.wonderTitle.copyWith(
                    color: color,
                    fontSize: 35 * $styles.scale,
                    shadows: $styles.shadows.textSoft,
                  ),
                ),
                Gap($styles.insets.xxs),
                Text(
                  data.subTitle,
                  style: text.body.copyWith(color: color, fontStyle: FontStyle.italic),
                ),
                Gap($styles.insets.xs),
                OutlinedButton(
                  onPressed: onChange,
                  style: OutlinedButton.styleFrom(
                    backgroundColor: Colors.black12,
                    side: BorderSide(color: color.withValues(alpha: .6)),
                    shape: const StadiumBorder(),
                    padding: EdgeInsets.symmetric(horizontal: $styles.insets.sm),
                    minimumSize: Size(0, 36 * $styles.scale),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text($strings.compareChange.toUpperCase(), style: text.btn.copyWith(color: color, fontSize: 11)),
                      const Icon(Icons.expand_more, size: 16, color: Colors.white),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Backdrop extends StatelessWidget {
  const _Backdrop(this.data, {required this.left});
  final WonderData data;
  final bool left;

  @override
  Widget build(BuildContext context) {
    final color = data.type.bgColor;
    final illustration = switch (data.type) {
      WonderType.colosseum => 'colosseum',
      WonderType.petra => 'petra',
      WonderType.pyramidsGiza => 'pyramids',
      WonderType.greatWall => 'great-wall',
      WonderType.tajMahal => 'taj-mahal',
      WonderType.chichenItza => 'chichen',
      WonderType.christRedeemer => 'redeemer',
      WonderType.machuPicchu => 'machu-picchu',
    };
    return ColoredBox(
      color: color,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            data.type.photo1,
            fit: BoxFit.cover,
            alignment: left ? Alignment.centerLeft : Alignment.centerRight,
            color: color,
            colorBlendMode: BlendMode.color,
            excludeFromSemantics: true,
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: left ? Alignment.bottomCenter : Alignment.topCenter,
                end: left ? Alignment.topCenter : Alignment.bottomCenter,
                colors: [
                  color,
                  color.withValues(alpha: .86),
                  color.withValues(alpha: .68),
                ],
                stops: const [0, .42, 1],
              ),
            ),
          ),
          Align(
            alignment: left ? const Alignment(-1.12, .79) : const Alignment(1.12, -.34),
            child: FractionallySizedBox(
              widthFactor: .54,
              heightFactor: .35,
              child: Image.asset(
                '${data.type.assetPath}/$illustration.png',
                fit: BoxFit.contain,
                alignment: left ? Alignment.bottomLeft : Alignment.centerRight,
                excludeFromSemantics: true,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

Offset _start(Size size) => Offset(size.width * .62, 0);
Offset _end(Size size) => Offset(size.width * .38, size.height);

class CompareDiagonal extends CustomClipper<Path> {
  const CompareDiagonal();
  @override
  Path getClip(Size size) =>
      Path()..addPolygon([Offset.zero, _start(size), _end(size), size.bottomLeft(Offset.zero)], true);
  @override
  bool shouldReclip(CompareDiagonal oldClipper) => false;
}

class _Seam extends CustomPainter {
  const _Seam(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    drawDots(canvas, Path()..addPolygon([_start(size), _end(size)], false), color, radius: 1.3, spacing: 7);
  }

  @override
  bool shouldRepaint(_Seam oldDelegate) => color != oldDelegate.color;
}
