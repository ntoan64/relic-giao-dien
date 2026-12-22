import 'package:flutter/material.dart' hide Text;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relic/dang_nhap.dart';
import 'package:relic/giao_dien.dart';
import 'package:relic/ngon_ngu.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'), (_) async => null);
  tearDown(() { ngonNgu.value = 'vi'; DangNhap.thuApple = false; });
  final vi = RegExp('[ạảấầậắằặếềệịọốồộớờợụứừựỳđĐăâêôơưáàéèíìóòúùýãõ]');
  Set<String> conViet(WidgetTester t) => {
        ...find.byType(RichText).evaluate().map((e) => (e.widget as RichText).text.toPlainText()),
        ...find.byType(Semantics).evaluate().map((e) => (e.widget as Semantics).properties.label ?? ''),
        ...find.byType(TextField).evaluate().map((e) => (e.widget as TextField).decoration?.hintText ?? ''),
      }.where((s) => vi.hasMatch(s) && !RegExp(r'^(Tiếng Việt|Việt)$').hasMatch(s.trim())).toSet();

  for (final apple in [false, true]) {
    for (final rong in [390.0, 1366.0]) {
      testWidgets('Màn vào bằng tiếng Anh không còn chữ Việt (Apple: $apple, rộng $rong): màn đầu, màn email, màn mã thẻ', (t) async {
        ngonNgu.value = 'en'; DangNhap.thuApple = apple;
        t.view.physicalSize = Size(rong, 2400); t.view.devicePixelRatio = 1; addTearDown(t.view.reset);
        await t.pumpWidget(MaterialApp(theme: giaoDienRelic(Brightness.light), home: const DangNhap()));
        await t.pump();
        expect(conViet(t), isEmpty, reason: 'màn đầu');
        await t.tap(find.text('Continue with email'));
        await t.pump();
        expect(conViet(t), isEmpty, reason: 'màn email');
        await t.ensureVisible(find.byType(FilledButton));
        await t.tap(find.byType(FilledButton));
        await t.pump();
        expect(conViet(t), isEmpty, reason: 'màn email báo lỗi');
        await t.pumpWidget(MaterialApp(theme: giaoDienRelic(Brightness.light), home: const DangNhap(themMay: true)));
        await t.pump();
        expect(conViet(t), isEmpty, reason: 'màn mã thẻ');
      });
    }
  }
}
