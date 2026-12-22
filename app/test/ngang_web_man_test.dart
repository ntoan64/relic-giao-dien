import 'package:flutter/material.dart' hide Text;
import 'dart:ui' show CheckedState;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:relic/api.dart';
import 'package:relic/giao_dien.dart';
import 'package:relic/ho_so.dart';
import 'package:relic/hoi_relic.dart';
import 'package:relic/hom_nay.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final kenh = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  kenh.setMockMethodCallHandler(const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
      (c) async => c.method == 'read' && (c.arguments as Map)['key'] == 'relic_ma' ? 'ma-ngang' : null);
  for (final k in ['home_widget', 'dexterous.com/flutter/local_notifications', 'plugins.flutter.io/url_launcher']) { kenh.setMockMethodCallHandler(MethodChannel(k), (_) async => null); }
  kenh.setMockMethodCallHandler(const MethodChannel('flutter.baseflow.com/permissions/methods'), (c) async => c.method == 'checkPermissionStatus' ? 1 : null);
  tearDown(() { mucHoSo.value = null; });

  Future<void> cho(WidgetTester t) async { for (var i = 0; i < 6; i++) { await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60))); await t.pump(); } }

  testWidgets('Hỏi Relic: câu gợi ý là nút cho trình đọc màn hình, không phải ô đánh dấu', (t) async {
    final ngu = t.ensureSemantics();
   
    t.view.physicalSize = const Size(390, 1600); t.view.devicePixelRatio = 1; addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(theme: giaoDienRelic(Brightness.light), home: const Scaffold(body: HoiRelic())));
    await t.pump(const Duration(seconds: 1));
    final chip = find.byType(ChipNut);
    expect(chip, findsWidgets);
    for (final e in chip.evaluate()) {
      final d = t.getSemantics(find.byWidget(e.widget)).getSemanticsData();
      expect(d.flagsCollection.isButton, isTrue);
      expect(d.flagsCollection.isChecked, CheckedState.none);
    }
    ngu.dispose();
  });

  Future<void> action(WidgetTester t, String duLieu) => http.runWithClient(() async {
        await t.runAsync(ApiRelic.i.napPhien);
        t.view.physicalSize = const Size(390, 2000); t.view.devicePixelRatio = 1; addTearDown(t.view.reset);
        await t.pumpWidget(MaterialApp(theme: giaoDienRelic(Brightness.light), home: Scaffold(body: HomNay(moHoiRelic: (_) {}))));
        await cho(t);
      }, () => MockClient((_) async => http.Response(duLieu, 200, headers: {'content-type': 'application/json; charset=utf-8'})));

  testWidgets('Action: hôm nay trống mà có việc sắp tới thì không hiện "Hôm nay 0 · Chưa có việc" ở trên', (t) async {
    await action(t, '{"hua":[{"id":1,"noi_dung":"Việc tuần sau","han":"2099-01-01 09:00","trang_thai":"mo"}]}');
    expect(find.textContaining('Hôm nay  0'), findsNothing);
    expect(find.textContaining('Chưa có việc. Bấm nút ghi'), findsNothing);
    expect(find.textContaining('Sắp tới'), findsWidgets);
  });


  testWidgets('Hồ sơ: dòng Thông báo ghi "Trên máy" khi máy đã cho phép thông báo, như web', (t) async {
   
    t.view.physicalSize = const Size(390, 2000); t.view.devicePixelRatio = 1; addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(theme: giaoDienRelic(Brightness.light), home: const Scaffold(body: HoSo())));
    await cho(t);
    expect(find.textContaining('Trên máy'), findsOneWidget);
    expect(find.text('Chưa bật'), findsNothing);
  });
}
