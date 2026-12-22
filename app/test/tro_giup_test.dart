import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relic/giao_dien.dart';
import 'package:relic/ho_so.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'), (_) async => null);
  tearDown(() {});

  testWidgets('Hồ sơ → Trợ giúp mở được Hướng dẫn và Góp ý', (t) async {
   
    t.view.physicalSize = const Size(390, 844); t.view.devicePixelRatio = 1; addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(theme: giaoDienRelic(Brightness.light), home: const Scaffold(body: HoSo())));
    await t.pumpAndSettle();
    await t.scrollUntilVisible(find.text('Trợ giúp'), 200, scrollable: find.byType(Scrollable).first);
    await t.ensureVisible(find.text('Trợ giúp'));
    await t.pumpAndSettle();
    await t.tap(find.text('Trợ giúp'));
    await t.pumpAndSettle();
    expect(find.text('Hướng dẫn sử dụng'), findsOneWidget);
    expect(find.text('Góp ý cho Relic'), findsOneWidget);
  });

  test('Record và Hồ sơ không bị đệm thêm 80px dưới đáy, dòng cuối không nằm sau thanh dưới', () {
    final s = File('lib/khung.dart').readAsStringSync();
    expect(s.contains('EdgeInsets.only(bottom: 80)'), isFalse);
    expect(s.contains('SafeArea(top: false, child: HoSo())'), isTrue);
  });
}
