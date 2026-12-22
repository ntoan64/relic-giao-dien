import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relic/dang_nhap.dart';
import 'package:relic/giao_dien.dart';

void main() {
  for (final (rong, ten) in [(390.0, 'điện thoại'), (1280.0, 'máy tính')]) {
    testWidgets('Màn vào theo giao diện tối ($ten): nền tối, chữ sáng, câu Touch. Talk. Done. hiện đúng một lần', (t) async {
      t.view.physicalSize = Size(rong, 900); t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(MaterialApp(theme: giaoDienRelic(Brightness.dark), home: const DangNhap()));
      await t.pump(const Duration(milliseconds: 300));
      final nen = t.widget<Scaffold>(find.byType(Scaffold).first).backgroundColor!;
      expect(nen.computeLuminance(), lessThan(.2));
      final chu = t.widgetList<Text>(find.byType(Text)).map((x) => x.style?.color).whereType<Color>();
      expect(chu.where((c) => c.computeLuminance() < .05), isEmpty);
      expect(find.text('Touch. Talk. Done.'), findsOneWidget);
    });
  }
}
