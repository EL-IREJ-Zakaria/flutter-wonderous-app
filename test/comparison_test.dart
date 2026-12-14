import 'package:flutter_test/flutter_test.dart';
import 'package:wonders/common_libs.dart';
import 'package:wonders/logic/common/string_utils.dart';
import 'package:wonders/ui/screens/compare/comparison.dart';

void main() {
  setUpAll(() async {
    registerSingletons();
    await localeLogic.loadIfChanged(const Locale('en'));
    wondersLogic.init();
  });

  test('Colosseum and Petra match the reference values for 2026', () {
    final rome = wondersLogic.getData(WonderType.colosseum);
    final petra = wondersLogic.getData(WonderType.petra);
    final pair = Comparison(rome, petra);
    expect(pair.yearsApart, 382);
    expect(pair.ticks, [-500, -250, 0, 250, 500]);
    expect([rome.yearsToBuild, petra.yearsToBuild], [10, 412]);
    expect([formatNumber(rome.ageIn(2026)), formatNumber(petra.ageIn(2026))], ['1,956', '2,338']);
    expect([StringUtils.formatYr(rome.endYr), StringUtils.formatYr(petra.endYr)], ['80 CE', '100 CE']);
    expect(rome.coordinates, '41.89°N · 12.49°E');
    expect(petra.coordinates, '30.33°N · 35.44°E');
    expect(pair.distanceKm, 2418);
  });

  test('every pair fits its axis and gives symmetric results', () {
    for (final a in wondersLogic.all) {
      for (final b in wondersLogic.all) {
        final pair = Comparison(a, b);
        expect(pair.distanceKm, Comparison(b, a).distanceKm);
        expect(pair.yearsApart, Comparison(b, a).yearsApart);
        expect(pair.ticks.length, 5);
        for (final year in [a.startYr, a.endYr, b.startYr, b.endYr]) {
          expect(pair.position(year), inInclusiveRange(0, 1));
        }
        if (a.type == b.type) expect(pair.distanceKm, 0);
      }
    }
  });

  test('long scale, BCE dates and southern and western coordinates', () {
    final giza = wondersLogic.getData(WonderType.pyramidsGiza);
    final rio = wondersLogic.getData(WonderType.christRedeemer);
    expect(Comparison(giza, rio).ticks, [-3000, -1750, -500, 750, 2000]);
    expect(StringUtils.formatYr(giza.endYr), '2500 BCE');
    expect(rio.coordinates, '22.95°S · 43.21°W');
  });
}
