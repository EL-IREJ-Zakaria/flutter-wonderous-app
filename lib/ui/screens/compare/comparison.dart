import 'dart:math';

import 'package:intl/intl.dart';
import 'package:wonders/logic/data/wonder_data.dart';

class Comparison {
  const Comparison(this.left, this.right);

  final WonderData left;
  final WonderData right;

  int get yearsApart => (left.startYr - right.startYr).abs();

  ({int start, int end}) get range {
    final dates = [left.startYr, left.endYr, right.startYr, right.endYr];
    return dates.every((year) => year.abs() <= 500) ? (start: -500, end: 500) : (start: -3000, end: 2000);
  }

  double position(int year) => (year - range.start) / (range.end - range.start);

  List<int> get ticks => List.generate(5, (i) => range.start + (range.end - range.start) * i ~/ 4);

  int get distanceKm {
    const radians = pi / 180;
    const radiusKm = 6371;
    final lat1 = left.lat * radians;
    final lat2 = right.lat * radians;
    final deltaLng = (right.lng - left.lng) * radians;
    final a = pow(sin((lat2 - lat1) / 2), 2) + cos(lat1) * cos(lat2) * pow(sin(deltaLng / 2), 2);
    return (2 * radiusKm * asin(sqrt(a.clamp(0, 1)))).round();
  }
}

final _decimal = NumberFormat.decimalPattern('en');
String formatNumber(int value) => _decimal.format(value);

extension WonderStatistics on WonderData {
  int get yearsToBuild => endYr - startYr;
  int ageIn(int year) => year - startYr;
  String get coordinates {
    final latitude = '${lat.abs().toStringAsFixed(2)}°${lat < 0 ? 'S' : 'N'}';
    final longitude = '${lng.abs().toStringAsFixed(2)}°${lng < 0 ? 'W' : 'E'}';
    return '$latitude · $longitude';
  }
}
