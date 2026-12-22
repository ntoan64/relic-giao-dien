import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relic/giao_dien.dart';
import 'package:relic/ho_so.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'), (_) async => null);
  tearDown(() { mucHoSo.value = null; });

  testWidgets('Hồ sơ → Thông báo có bật/tắt "Tự đặt nhắc việc" và "Tóm tắt cuối ngày" như web', (t) async {
   
    t.view.physicalSize = const Size(390, 1400); t.view.devicePixelRatio = 1; addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(theme: giaoDienRelic(Brightness.light), home: const Scaffold(body: HoSo())));
    await t.pumpAndSettle();
    mucHoSo.value = 'thong-bao';
    await t.pumpAndSettle();
    expect(find.text('Relic tự động làm'), findsOneWidget);
    for (final ten in ['Tự đặt nhắc việc', 'Tóm tắt cuối ngày']) {
      expect(find.widgetWithText(SwitchListTile, ten), findsOneWidget);
    }
  });
}
