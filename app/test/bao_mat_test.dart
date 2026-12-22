import 'package:flutter/material.dart' hide Text;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relic/giao_dien.dart';
import 'package:relic/them_tinh_nang.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'), (_) async => null);
  testWidgets('Nhật ký hoạt động: hiện tên dễ hiểu, không lộ tên kỹ thuật', (t) async {
   
    t.view.physicalSize = const Size(390, 1600); t.view.devicePixelRatio = 1; addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(theme: giaoDienRelic(Brightness.light), home: const Scaffold(body: SingleChildScrollView(child: NhatKyHoatDong()))));
    await t.pump(const Duration(milliseconds: 300));
    expect(find.text('Claude: tìm bản ghi'), findsOneWidget);
    expect(find.textContaining('tim_ban_ghi'), findsNothing);
    expect(find.text('Hôm nay'), findsOneWidget);
  });
}
