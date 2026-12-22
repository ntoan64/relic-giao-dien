import 'package:flutter/material.dart' hide Text;
import 'package:flutter_test/flutter_test.dart';
import 'package:relic/dang_nhap.dart';
import 'package:relic/giao_dien.dart';
import 'package:relic/ngon_ngu.dart';

void main() {
  tearDown(() => ngonNgu.value = 'vi');

  test('dịch câu cố định và câu có giá trị chèn', () {
    ngonNgu.value = 'en';
    expect(tr('Hỏi Relic'), isNot('Hỏi Relic'));
    expect(tr('Câu chưa có trong bảng'), 'Câu chưa có trong bảng');
    ngonNgu.value = 'vi';
    expect(tr('Hỏi Relic'), 'Hỏi Relic');
  });

  testWidgets('màn đăng nhập hiện tiếng Anh', (t) async {
    ngonNgu.value = 'en';
    t.view.physicalSize = const Size(800, 2400); t.view.devicePixelRatio = 1; addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(theme: giaoDienRelic(Brightness.light), home: const DangNhap()));
    await t.pump();
    expect(find.text('Đăng nhập'), findsNothing);
    final chu = find.byType(RichText).evaluate().map((e) => (e.widget as RichText).text.toPlainText()).where((s) => RegExp('[ạảấầậắằặếềệịọốồộớờợụứừựỳđ]').hasMatch(s)).toList();
    debugPrint('CON_TIENG_VIET: $chu');
  });
}
