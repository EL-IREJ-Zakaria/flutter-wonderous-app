import 'package:wonders/common_libs.dart';
import 'package:wonders/logic/data/wonder_data.dart';

class WonderPicker extends StatefulWidget {
  const WonderPicker({super.key, required this.left, required this.current, required this.other});

  final bool left;
  final WonderData current;
  final WonderData other;

  @override
  State<WonderPicker> createState() => _WonderPickerState();
}

class _WonderPickerState extends State<WonderPicker> {
  late WonderData choice = widget.current;

  @override
  Widget build(BuildContext context) {
    final space = $styles.insets;
    final colors = $styles.colors;
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(space.sm, space.xs, space.sm, space.sm),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(color: colors.accent2, borderRadius: BorderRadius.circular(2)),
            ),
            Gap(space.sm),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        (widget.left ? $strings.compareLeftSide : $strings.compareRightSide).toUpperCase(),
                        style: $styles.text.h4.copyWith(color: colors.body, letterSpacing: 2),
                      ),
                      Text(
                        $strings.compareSelect(widget.other.title),
                        style: $styles.text.h3.copyWith(color: colors.black, height: 1.15),
                      ),
                    ],
                  ),
                ),
                BackBtn.close(),
              ],
            ),
            Gap(space.sm),
            Flexible(
              child: GridView.count(
                shrinkWrap: true,
                mainAxisSpacing: space.xs,
                crossAxisSpacing: space.xs,
                crossAxisCount: 2,
                mainAxisExtent: 108 * $styles.scale,
                children: [
                  for (final data in wondersLogic.all)
                    _Option(
                      data: data,
                      selected: data == choice,
                      blockedLabel: data != widget.other
                          ? null
                          : widget.left
                          ? $strings.compareRight
                          : $strings.compareLeft,
                      onTap: () => setState(() => choice = data),
                    ),
                ],
              ),
            ),
            Gap(space.sm),
            AppBtn(
              onPressed: choice == widget.other ? null : () => Navigator.pop(context, choice),
              bgColor: choice.type.bgColor,
              expand: true,
              padding: EdgeInsets.all(space.sm),
              semanticLabel: $strings.compareConfirm(choice.title),
              child: Text(
                $strings.compareConfirm(choice.title),
                textAlign: TextAlign.center,
                style: $styles.text.bodyBold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Option extends StatelessWidget {
  const _Option({required this.data, required this.selected, required this.blockedLabel, required this.onTap});
  final WonderData data;
  final bool selected;
  final String? blockedLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = $styles.colors;
    final blocked = blockedLabel != null;
    final space = $styles.insets;
    return Semantics(
      selected: selected && !blocked,
      child: AppBtn(
        onPressed: blocked ? null : onTap,
        semanticLabel: blockedLabel == null ? data.title : '${data.title}, $blockedLabel',
        padding: EdgeInsets.zero,
        bgColor: blocked ? colors.body : data.type.bgColor,
        border: selected && !blocked ? BorderSide(color: colors.accent1, width: 3) : null,
        child: ClipRRect(
          borderRadius: BorderRadius.circular($styles.corners.md),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Positioned(
                top: -26,
                right: -20,
                child: CircleAvatar(
                  radius: 42,
                  backgroundColor: (blocked ? colors.caption : data.type.fgColor).withValues(alpha: .72),
                ),
              ),
              Positioned(
                top: space.xs,
                right: space.xs,
                child: blocked
                    ? Text(blockedLabel!.toUpperCase(), style: $styles.text.h4)
                    : selected
                    ? Icon(Icons.check_circle, color: colors.white)
                    : const SizedBox.shrink(),
              ),
              Positioned(
                left: space.xs,
                right: space.xs,
                bottom: space.xs,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(data.title, style: $styles.text.wonderTitle.copyWith(fontSize: 20, height: 1.3)),
                    ),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(data.regionTitle.toUpperCase(), style: $styles.text.h4.copyWith(fontSize: 11)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
