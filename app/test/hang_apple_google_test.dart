import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relic/dang_nhap.dart';
import 'package:relic/giao_dien.dart';

void main() {
  tearDown(() => DangNhap.thuApple = false);

  for (final rong in [320.0, 390.0, 1366.0]) {
    for (final toi in [false, true]) {
      testWidgets('Apple và Google chung một hàng, bằng nhau, cao bằng nút email (rộng $rong, ${toi ? 'tối' : 'sáng'})', (t) async {
        DangNhap.thuApple = true;
        t.view.physicalSize = Size(rong, 1400); t.view.devicePixelRatio = 1; addTearDown(t.view.reset);
        await t.pumpWidget(MaterialApp(theme: giaoDienRelic(toi ? Brightness.dark : Brightness.light), home: const DangNhap()));
        await t.pump();
        final a = t.getRect(find.byKey(const ValueKey('nut-apple'))), g = t.getRect(find.byKey(const ValueKey('nut-google')));
        final e = t.getRect(find.ancestor(of: find.text('Tiếp tục với email'), matching: find.byType(OutlinedButton)));
        expect(a.top, g.top);
        expect(a.right < g.left, isTrue);
        expect((a.width - g.width).abs() < 1, isTrue, reason: '${a.width} vs ${g.width}');
        expect(a.height, e.height);
        expect(g.height, e.height);
        expect(t.takeException(), isNull);
        expect(find.text('Apple'), findsOneWidget);
        expect(find.text('Google'), findsOneWidget);
        expect(find.bySemanticsLabel('Tiếp tục với Apple'), findsOneWidget);
        final nen = t.widget<FilledButton>(find.byKey(const ValueKey('nut-apple'))).style!.backgroundColor!.resolve({});
        expect(nen, toi ? Colors.white : Colors.black);
        expect(find.text('Tôi có mã trong hộp'), findsOneWidget);
        expect(find.textContaining('iPhone'), findsNothing);
      });
    }
  }

  testWidgets('Chưa bật Apple: Google chiếm trọn hàng, giữ chữ "Tiếp tục với Google"', (t) async {
    t.view.physicalSize = const Size(390, 1400); t.view.devicePixelRatio = 1; addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(theme: giaoDienRelic(Brightness.light), home: const DangNhap()));
    await t.pump();
    expect(find.byKey(const ValueKey('nut-apple')), findsNothing);
    final g = t.getRect(find.byKey(const ValueKey('nut-google')));
    final e = t.getRect(find.ancestor(of: find.text('Tiếp tục với email'), matching: find.byType(OutlinedButton)));
    expect(g.width, e.width);
    expect(find.text('Tiếp tục với Google'), findsOneWidget);
  });
}
