import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relic/dang_nhap.dart';
import 'package:relic/giao_dien.dart';

void main() {
  for (final web in [false, true]) {
    for (final toi in [false, true]) {
      for (final rong in [390.0, 1280.0]) {
        testWidgets('Màn mở: nút Tiếp tục với Google luôn nhìn thấy và bấm được (web $web, tối $toi, rộng $rong)', (t) async {
          DangNhap.thuWeb = web;
          addTearDown(() => DangNhap.thuWeb = false);
          t.view.physicalSize = Size(rong, 900); t.view.devicePixelRatio = 1;
          addTearDown(t.view.reset);
          await t.pumpWidget(MaterialApp(theme: giaoDienRelic(toi ? Brightness.dark : Brightness.light), home: const DangNhap()));
          await t.pump(const Duration(milliseconds: 300));
          final nut = find.byKey(const ValueKey('nut-google'));
          expect(nut, findsOneWidget);
          expect(t.widget<OutlinedButton>(nut).onPressed, isNotNull, reason: 'nút Google bị tắt');
          expect(find.descendant(of: nut, matching: find.text('Tiếp tục với Google')), findsOneWidget);
          final o = t.getRect(nut);
          expect(o.width, greaterThan(200));
          expect(o.height, greaterThanOrEqualTo(48));
          expect(t.hitTestOnBinding(o.center).path.any((e) => e.target is RenderObject), isTrue);
        });
      }
    }
  }
}
