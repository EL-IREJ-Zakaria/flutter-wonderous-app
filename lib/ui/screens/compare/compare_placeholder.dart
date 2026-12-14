import 'package:wonders/common_libs.dart';
import 'package:wonders/ui/screens/compare/compare_header.dart';

/// Loading and duplicate selection share the same background.
/// Only an invalid pair requires an action from the user.
class ComparePlaceholder extends StatelessWidget {
  const ComparePlaceholder({super.key, this.onChange});
  final VoidCallback? onChange;

  @override
  Widget build(BuildContext context) {
    final styles = $styles;
    final change = onChange;
    return LayoutBuilder(
      builder: (context, constraints) {
        final scale = min(styles.scale, constraints.maxWidth / 390);
        final sheetTop = min(385 * scale, constraints.maxHeight * .47);
        return Stack(
          fit: StackFit.expand,
          children: [
            ExcludeSemantics(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    height: sheetTop + styles.corners.lg,
                    child: _HeaderSkeleton(scale: scale),
                  ),
                  Positioned.fill(
                    top: sheetTop,
                    child: _SheetSkeleton(scale: scale),
                  ),
                ],
              ),
            ),
            if (change != null)
              SafeArea(
                top: false,
                minimum: EdgeInsets.fromLTRB(styles.insets.sm, 0, styles.insets.sm, 28 * scale),
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: _DuplicateNotice(onChange: change),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _HeaderSkeleton extends StatelessWidget {
  const _HeaderSkeleton({required this.scale});
  final double scale;
  @override
  Widget build(BuildContext context) {
    final fill = Color.lerp($styles.colors.greyStrong, $styles.colors.white, .19)!;
    final side = 20 * scale;
    final top = max(MediaQuery.paddingOf(context).top + 8, 52 * scale);
    Widget block(double width, double height) => Container(
      width: width * scale,
      height: height * scale,
      decoration: BoxDecoration(color: fill, borderRadius: BorderRadius.circular(5 * scale)),
    );
    return ColoredBox(
      color: $styles.colors.greyStrong,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ClipPath(
            clipper: const CompareDiagonal(),
            child: const ColoredBox(color: Color(0xFF3B3734)),
          ),
          Positioned(
            top: top,
            left: side,
            right: side,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (int i = 0; i < 2; i++) CircleAvatar(radius: 22 * scale, backgroundColor: fill),
              ],
            ),
          ),
          Positioned(
            top: top + 70 * scale,
            left: 22 * scale,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                block(90, 18),
                Gap(12 * scale),
                block(150, 30),
              ],
            ),
          ),
          Positioned(right: 22 * scale, bottom: $styles.corners.lg + 34 * scale, child: block(120, 30)),
          Center(
            child: CircleAvatar(radius: 40 * scale, backgroundColor: $styles.colors.accent2.withValues(alpha: .35)),
          ),
        ],
      ),
    );
  }
}

class _SheetSkeleton extends StatelessWidget {
  const _SheetSkeleton({required this.scale});
  final double scale;
  @override
  Widget build(BuildContext context) {
    final styles = $styles;
    Widget block(double width, double height, {bool card = false}) => Container(
      width: width * scale,
      height: height * scale,
      decoration: BoxDecoration(
        color: styles.colors.accent2.withValues(alpha: card ? .16 : .34),
        borderRadius: BorderRadius.circular((card ? 18 : 5) * scale),
      ),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: styles.colors.offWhite,
        borderRadius: BorderRadius.vertical(top: Radius.circular(styles.corners.lg)),
      ),
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.symmetric(horizontal: 20 * scale, vertical: 32 * scale),
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: styles.sizes.maxContentWidth1),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                block(110, 12),
                Gap(14 * scale),
                block(250, 26),
                Gap(14 * scale),
                block(double.infinity, 110, card: true),
                Gap(14 * scale),
                block(140, 12),
                Gap(14 * scale),
                block(double.infinity, 60, card: true),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DuplicateNotice extends StatelessWidget {
  const _DuplicateNotice({required this.onChange});
  final VoidCallback onChange;
  @override
  Widget build(BuildContext context) {
    final styles = $styles;
    final colors = styles.colors;
    return Semantics(
      liveRegion: true,
      child: Container(
        constraints: BoxConstraints(minHeight: 72 * styles.scale, maxWidth: styles.sizes.maxContentWidth2),
        padding: EdgeInsets.fromLTRB(styles.insets.sm, styles.insets.xs, styles.insets.xs, styles.insets.xs),
        decoration: BoxDecoration(
          color: colors.black,
          borderRadius: BorderRadius.circular(styles.insets.sm),
          boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 28, offset: Offset(0, 10))],
        ),
        child: Row(
          children: [
            Icon(Icons.error_outline_rounded, size: 20 * styles.scale, color: colors.accent1),
            Gap(12 * styles.scale),
            Expanded(
              child: Text(
                $strings.compareDifferent,
                style: styles.text.bodySmall.copyWith(color: colors.offWhite, height: 1.4),
              ),
            ),
            TextButton(
              onPressed: onChange,
              child: Text(
                $strings.compareChange.toUpperCase(),
                style: styles.text.bodySmallBold.copyWith(color: colors.accent1, letterSpacing: .8),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
