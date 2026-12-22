import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relic/api.dart';
import 'package:relic/ban_ghi.dart' show ChiTietBanGhi, banGhiDangMo;
import 'package:relic/giao_dien.dart';
import 'package:relic/ho_so.dart';
import 'package:relic/khung.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  for (final k in ['plugins.it_nomads.com/flutter_secure_storage', 'dev.fluttercommunity.plus/share', 'plugins.flutter.io/url_launcher', 'flutter_blue_plus/methods', 'home_widget']) {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(MethodChannel(k), (_) async => null);
  }
  tearDown(() { mucHoSo.value = null; });

  test('đường dẫn từng màn: đọc lại đúng tab và mục Hồ sơ, đường lạ về Action', () {
    expect(docDuongRelic('/ho-so/goi'), (tab: 3, muc: 'goi'));
    expect(docDuongRelic('/ho-so/khong-co'), (tab: 3, muc: null));
    expect(docDuongRelic('/record'), (tab: 2, muc: null));
    expect(docDuongRelic('/hoi'), (tab: 1, muc: null));
    expect(docDuongRelic('/'), (tab: 0, muc: null));
    expect(docDuongRelic('/la'), (tab: 0, muc: null));
    expect(duongRelic(3, 'tro-giup'), '/ho-so/tro-giup');
    expect(duongRelic(2, 'goi'), '/record');
    for (final d in ['/action', '/hoi', '/record', '/ho-so', '/ho-so/thong-tin', '/ho-so/lich']) {
      final x = docDuongRelic(d);
      expect(duongRelic(x.tab, x.muc), d);
    }
  });

  testWidgets('Mở lại app từ nền (hoặc quay lại tab trình duyệt) thì Action và Bản ghi tải lại dữ liệu', (t) async {
   
    t.view.physicalSize = const Size(390, 900); t.view.devicePixelRatio = 1; addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(theme: giaoDienRelic(Brightness.light), home: const KhungRelic()));
    await t.pump(const Duration(milliseconds: 600));
    final truoc = lamMoiAction.value;
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await t.pump(const Duration(milliseconds: 600));
    expect(lamMoiAction.value, truoc + 1);
    expect(File('lib/ban_ghi.dart').readAsStringSync(), contains('lamMoiAction.addListener(_tai)'));
    expect(File('web/index.html').readAsStringSync(), contains('<div id="nap" role="status"'));
  });

  testWidgets('nút Back: đóng mục Hồ sơ trước, rồi về Action, không rời app; bấm lại tab Hồ sơ thì về danh sách', (t) async {
   
    t.view.physicalSize = const Size(390, 900); t.view.devicePixelRatio = 1; addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(theme: giaoDienRelic(Brightness.light), home: const KhungRelic()));
    await t.pump(const Duration(milliseconds: 600));
    await t.tap(find.text('Hồ sơ').last);
    await t.pump(const Duration(milliseconds: 600));
    await t.tap(find.text('Gói'));
    await t.pump(const Duration(milliseconds: 600));
    expect(mucHoSo.value, 'goi');
    await t.tap(find.text('Hồ sơ').last);
    await t.pump(const Duration(milliseconds: 600));
    expect(mucHoSo.value, isNull);
    await t.tap(find.text('Gói'));
    await t.pump(const Duration(milliseconds: 600));
    expect(await t.binding.handlePopRoute(), isTrue);
    await t.pump(const Duration(milliseconds: 600));
    expect(mucHoSo.value, isNull);
    expect(find.text('Thông tin'), findsWidgets);
    expect(await t.binding.handlePopRoute(), isTrue);
    await t.pump(const Duration(milliseconds: 600));
    expect(find.textContaining('việc'), findsWidgets);
  });

  test('Màn chi tiết bản ghi có địa chỉ riêng #/record/<số>; mở thẳng hay tải lại vẫn đúng bản ghi', () {
    expect(banGhiTrongDuong('/record/12'), 12);
    expect(banGhiTrongDuong('/record'), isNull);
    expect(banGhiTrongDuong('/record/abc'), isNull);
    expect(docDuongRelic('/record/12').tab, 2);
    expect(duongRelic(2, null, 12), '/record/12');
    expect(duongRelic(0, null, 7), '/record/7');
    expect(duongRelic(2, null), '/record');
  });

  testWidgets('Mở chi tiết bản ghi thì địa chỉ là bản ghi đó, đóng thì trả về như cũ', (t) async {
   
    addTearDown(() {});
    expect(banGhiDangMo.value, isNull);
    await t.pumpWidget(MaterialApp(theme: giaoDienRelic(Brightness.light), home: const ChiTietBanGhi(id: 1)));
    await t.pump();
    expect(banGhiDangMo.value, 1);
    await t.pumpWidget(const SizedBox());
    expect(banGhiDangMo.value, isNull);
    await t.pump(const Duration(seconds: 5));
  });
}
