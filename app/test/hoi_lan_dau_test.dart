import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:relic/api.dart';
import 'package:relic/giao_dien.dart';
import 'package:relic/ho_so.dart';
import 'package:relic/khung.dart';
import 'package:relic/ngon_ngu.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
      (c) async => c.method == 'read' && (c.arguments as Map)['key'] == 'relic_ma' ? 'khoa-thu-1234567890' : null);
  for (final k in ['dev.fluttercommunity.plus/share', 'plugins.flutter.io/url_launcher', 'flutter_blue_plus/methods', 'home_widget']) {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(MethodChannel(k), (_) async => null);
  }
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('flutter.baseflow.com/permissions/methods'), (c) async => c.method == 'checkPermissionStatus' ? 0 : null);
  tearDown(() { mucHoSo.value = null; ngonNgu.value = 'vi'; });

  late List<String> goi;
  MockClient khach(bool hoi) => MockClient((r) async {
        goi.add('${r.method} ${r.url.path}');
        final body = r.url.path == '/api/tong-quan'
            ? {'hua': [], 'nhac': [], 'banGhi': [], 'hoiLanDau': hoi, 'ai': {'tu_dong': {'tom_tat_ngay': false}, 'nhac_truoc': 0}}
            : r.url.path == '/api/tai-khoan' ? {'su_dung': {'quyen': {'khoa_rieng': true, 'che_do_cao': true}}} : {'ok': true};
        return http.Response(jsonEncode(body), 200, headers: {'content-type': 'application/json; charset=utf-8'});
      });

  Future<void> moKhung(WidgetTester t) async {
   
    await ApiRelic.i.napPhien();
    t.view.physicalSize = const Size(390, 1600); t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(theme: giaoDienRelic(Brightness.light), home: const KhungRelic()));
    for (var i = 0; i < 8; i++) { await t.pump(const Duration(milliseconds: 200)); }
  }

  testWidgets('Tài khoản cũ (không có hoiLanDau) không bị hỏi', (t) async {
    goi = [];
    await http.runWithClient(() async {
      await moKhung(t);
      expect(find.text('Cho Relic nhắc bạn đúng giờ?'), findsNothing);
    }, () => khach(false));
    expect(goi, isNot(contains('POST /api/hoi-lan-dau')));
  });



  testWidgets('Hồ sơ có mục Relic còn làm được; bản tiếng Anh dùng nhãn của web', (t) async {
   
    ngonNgu.value = 'en';
    t.view.physicalSize = const Size(390, 1600); t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(theme: giaoDienRelic(Brightness.light), home: const Scaffold(body: HoSo())));
    for (var i = 0; i < 4; i++) { await t.pump(const Duration(milliseconds: 200)); }
    expect(find.text('More Relic can do'), findsOneWidget);
    expect(find.text('Features that start off; turn on what you need'), findsOneWidget);
    mucHoSo.value = 'con-lam';
    for (var i = 0; i < 4; i++) { await t.pump(const Duration(milliseconds: 200)); }
    expect(find.text('Evening summary at 8 PM'), findsOneWidget);
    expect(find.text('Heads-up before appointments'), findsOneWidget);
    expect(find.text('Open'), findsNWidgets(2));
  });

  test('Không bao giờ bật hộp quyền của hệ điều hành khi chưa bấm: bỏ xin quyền lúc khởi tạo thông báo', () {
    final s = File('lib/thong_bao.dart').readAsStringSync();
    expect(s, isNot(contains('requestNotificationsPermission')));
    expect(s, contains('requestAlertPermission: false, requestBadgePermission: false, requestSoundPermission: false'));
    expect(File('lib/khung.dart').readAsStringSync(), contains("'con-lam'"));
  });
}
