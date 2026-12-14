import 'package:flutter_test/flutter_test.dart';
import 'package:wonders/common_libs.dart';
import 'package:wonders/ui/screens/compare/compare_screen.dart';
import 'package:wonders/ui/screens/compare/compare_placeholder.dart';
import 'package:wonders/ui/screens/compare/compare_content.dart';

void main() {
  setUpAll(() async {
    registerSingletons();
    await localeLogic.loadIfChanged(const Locale('en'));
    wondersLogic.init();
  });
  Future<void> waitForPhotos(WidgetTester tester) async {
    // Allow Flutter to decode the two bundled photos outside the fake test clock.
    for (int i = 0; i < 60; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump();
      if (find.byType(CompareContent).evaluate().isNotEmpty) break;
    }
    expect(find.byType(CompareContent), findsOneWidget);
    await tester.pumpAndSettle();
  }

  testWidgets('Change resolves a duplicate pair without leaving Compare', (tester) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.view.physicalSize = const Size(360, 800);
    await tester.pumpWidget(
      MaterialApp(
        theme: $styles.colors.toThemeData(),
        home: const Scaffold(body: CompareScreen(initialRight: WonderType.colosseum)),
      ),
    );
    for (final size in [const Size(900, 1100), const Size(360, 800)]) {
      tester.view.physicalSize = size;
      await tester.pumpAndSettle();
      expect(find.text($strings.compareDifferent), findsOneWidget);
      expect(tester.getCenter(find.text('CHANGE')).dy, greaterThan(size.height * .8));
      expect(tester.takeException(), isNull);
    }
    await tester.tap(find.text('CHANGE'));
    await tester.pumpAndSettle();
    expect(find.text('RIGHT SIDE'), findsOneWidget);
    final option = find.text('Petra');
    await tester.ensureVisible(option);
    await tester.tap(option);
    await tester.pumpAndSettle();
    await tester.tap(find.text($strings.compareConfirm('Petra')));
    await tester.pumpAndSettle();
    await waitForPhotos(tester);
    expect(find.text($strings.compareDifferent), findsNothing);
    expect(tester.widget<CompareContent>(find.byType(CompareContent)).pair.right.type, WonderType.petra);
  });
  testWidgets('Compare swaps, picks, scrolls and opens details at phone and tablet widths', (tester) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.view.physicalSize = const Size(360, 800);
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, state) => const Scaffold(body: CompareScreen()),
        ),
        GoRoute(
          path: '/home/wonder/:type',
          builder: (_, state) => Scaffold(body: Text(state.uri.toString())),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(theme: $styles.colors.toThemeData(), routerConfig: router));
    expect(find.byType(ComparePlaceholder), findsOneWidget);
    expect(find.text($strings.compareDifferent), findsNothing);
    await waitForPhotos(tester);
    for (final width in [360.0, 900.0]) {
      tester.view.physicalSize = Size(width, 800);
      await tester.pumpAndSettle();
      final before = tester.widget<CompareContent>(find.byType(CompareContent)).pair;
      await tester.tap(find.byIcon(Icons.swap_horiz_rounded));
      await tester.pumpAndSettle();
      expect(tester.widget<CompareContent>(find.byType(CompareContent)).pair.left, before.right);
      await tester.tap(find.text('CHANGE').first);
      await tester.pumpAndSettle();
      expect(find.text('LEFT SIDE'), findsOneWidget);
      expect(find.text('RIGHT'), findsOneWidget);
      await tester.tap(find.text($strings.compareConfirm(before.right.title)));
      await tester.pumpAndSettle();
      expect(find.text('LEFT SIDE'), findsNothing);
      await tester.ensureVisible(find.byType(PageView));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(PageView), Offset(-width * .65, 0));
      await tester.pumpAndSettle();
      expect(tester.widget<PageView>(find.byType(PageView)).controller!.page, greaterThan(.5));
      for (final data in [before.right, before.left]) {
        final button = find.text($strings.compareExplore(data.title));
        await tester.ensureVisible(button);
        await tester.pumpAndSettle();
        await tester.tap(button);
        await tester.pumpAndSettle();
        expect(find.text(ScreenPaths.wonderDetails(data.type, tabIndex: 0)), findsOneWidget);
        router.pop();
        await tester.pumpAndSettle();
      }
      await tester.ensureVisible(find.byIcon(Icons.swap_horiz_rounded));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });
}
