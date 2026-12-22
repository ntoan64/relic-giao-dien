import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relic/giao_dien.dart';

double _doTuongPhan(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  return (la > lb ? la + .05 : lb + .05) / (la > lb ? lb + .05 : la + .05);
}

void main() {
  for (final sang in Brightness.values) {
    testWidgets('Chữ "Hoàn tác" trên thanh báo đọc rõ, không trông như bị khoá ($sang)', (t) async {
      final th = giaoDienRelic(sang).snackBarTheme;
      expect(_doTuongPhan(th.actionTextColor!, th.backgroundColor!), greaterThanOrEqualTo(4.5));
      expect(_doTuongPhan(th.contentTextStyle!.color!, th.backgroundColor!), greaterThanOrEqualTo(4.5));
    });
  }
}
