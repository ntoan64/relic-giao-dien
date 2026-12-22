import 'dart:io';
import 'package:flutter/material.dart' hide Text;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relic/giao_dien.dart';
import 'package:relic/ho_so.dart';
import 'package:relic/ngon_ngu.dart';
import 'package:relic/them_tinh_nang.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  for (final k in ['plugins.it_nomads.com/flutter_secure_storage', 'home_widget', 'plugins.flutter.io/url_launcher']) {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(MethodChannel(k), (_) async => null);
  }
  tearDown(() { ngonNgu.value = 'vi'; mucHoSo.value = null; nangCao.value = false; });

  Future<List<String>> mo(WidgetTester t, String muc, String nn, {bool nangCaoBat = false}) async {
    ngonNgu.value = nn; mucHoSo.value = muc; nangCao.value = nangCaoBat;
    t.view.physicalSize = const Size(390, 4000); t.view.devicePixelRatio = 1; addTearDown(t.view.reset);
    await t.pumpWidget(const SizedBox());
    await t.pumpWidget(MaterialApp(theme: giaoDienRelic(Brightness.light), home: const Scaffold(body: HoSo())));
    await t.pump(const Duration(seconds: 1)); await t.pump(const Duration(seconds: 1));
    return find.byType(RichText).evaluate().map((x) => (x.widget as RichText).text.toPlainText()).toList();
  }

  for (final nn in ['vi', 'en']) {
    final en = nn == 'en';
    testWidgets('Thông tin ($nn): một công tắc Công cụ nâng cao, mở ra đủ năm công cụ, Từ điển riêng nằm ở đây; nhật ký hoạt động với lựa chọn giữ như web', (t) async {
      var chu = await mo(t, 'thong-tin', nn);
      expect(chu, contains(en ? 'Advanced tools' : 'Công cụ nâng cao'));
      expect(chu, contains(en ? 'Personal dictionary, people you know, recording list export, team, nearby search' : 'Từ điển riêng, người quen, xuất danh sách bản ghi, nhóm, tìm quanh đây'));
      expect(chu, contains(en ? 'Activity log' : 'Nhật ký hoạt động'));
      expect(chu, contains(en ? 'Sign-in, which AI read your data, device activation.' : 'Đăng nhập, AI nào đã đọc dữ liệu của bạn, kích hoạt máy.'));
      expect(chu, contains(en ? 'Keep activity log' : 'Giữ nhật ký'));
      expect(chu, contains(en ? '90 days' : '90 ngày'));
      chu = await mo(t, 'thong-tin', nn, nangCaoBat: true);
      for (final c in en ? ['Personal dictionary', 'People you know', 'Export recording list', 'Team'] : ['Từ điển riêng', 'Người quen', 'Xuất danh sách bản ghi', 'Nhóm']) { expect(chu, contains(c), reason: c); }
      expect(chu.any((c) => c.startsWith(en ? 'Find nearby' : 'Tìm quanh đây')), isTrue);
    });

    testWidgets('Thông báo ($nn): Báo trước giờ hẹn và Bản tin sáng nằm trong Relic tự động làm như web', (t) async {
      final chu = await mo(t, 'thong-bao', nn);
      final thuTu = en ? ['Set reminders automatically', 'Heads-up before appointments', 'Morning briefing', 'End-of-day summary'] : ['Tự đặt nhắc việc', 'Báo trước giờ hẹn', 'Bản tin sáng', 'Tóm tắt cuối ngày'];
      final vt = [for (final c in thuTu) chu.indexOf(c)];
      expect(vt.every((v) => v >= 0), isTrue, reason: '$thuTu / $chu');
      expect(vt, [...vt]..sort());
    });

    testWidgets('Lịch ($nn): có Lịch tuần như web; Relic nói chuyện không còn Từ điển riêng', (t) async {
      expect(await mo(t, 'lich', nn), contains(en ? 'Weekly schedule' : 'Lịch tuần'));
      expect(await mo(t, 'noi-chuyen', nn), isNot(contains(en ? 'Personal dictionary' : 'Từ điển riêng')));
    });
  }

  test('Bảo mật không còn nhật ký; màn nhắc việc không còn hai lựa chọn đã chuyển sang Hồ sơ', () {
    final bm = File('lib/them_tinh_nang.dart').readAsStringSync();
    final manBaoMat = bm.substring(bm.indexOf('class _ManBaoMatState'), bm.indexOf('class NhatKyHoatDong'));
    expect(manBaoMat, isNot(contains('Nhật ký hoạt động')));
    final cc = File('lib/cong_cu.dart').readAsStringSync();
    expect(cc, isNot(contains("Text('Báo trước giờ hẹn'")));
    expect(cc, isNot(contains("Text('Bản tin sáng'")));
    expect(const NhatKyHoatDong(), isA<StatefulWidget>());
  });
}
