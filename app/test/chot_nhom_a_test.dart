import 'dart:io';
import 'package:flutter/material.dart' hide Text;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relic/dich_du_lieu.dart';
import 'package:relic/giao_dien.dart';
import 'package:relic/ho_so.dart';
import 'package:relic/hoi_relic.dart';
import 'package:relic/ngon_ngu.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  for (final k in ['plugins.it_nomads.com/flutter_secure_storage', 'home_widget', 'plugins.flutter.io/url_launcher']) {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(MethodChannel(k), (_) async => null);
  }
  tearDown(() { ngonNgu.value = 'vi'; mucHoSo.value = null; });

  Future<Set<String>> mo(WidgetTester t, Widget w, String nn) async {
    ngonNgu.value = nn;
    t.view.physicalSize = const Size(390, 2400); t.view.devicePixelRatio = 1; addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(theme: giaoDienRelic(Brightness.light), home: Scaffold(body: w)));
    await t.pump(const Duration(seconds: 1)); await t.pump(const Duration(seconds: 1));
    return find.byType(RichText).evaluate().map((x) => (x.widget as RichText).text.toPlainText()).toSet();
  }

  test('Dòng tiền: việc có số tiền thì nhắc đối chiếu; số giờ, số tầng, số máy thì không', () {
    for (final c in ['Chuyển 500k cho anh Ba', 'Trả 2 triệu tiền nhà', 'Thanh toán 1.500.000đ', 'Pay \$20 to Lan', 'Gửi 20 USD', 'Nộp 1,2 tỷ']) { expect(coSoTien(c), isTrue, reason: c); }
    for (final c in ['Gọi khách lúc 9h', 'Lên tầng 2', 'Gửi báo giá 2 máy cho quán', 'Họp team 9h', 'Đọc 3 trang']) { expect(coSoTien(c), isFalse, reason: c); }
    expect(dichEn['Số do Relic nghe, đối chiếu trước khi chuyển tiền.'], 'Relic heard this number; check it before you pay.');
    expect(File('lib/hom_nay.dart').readAsStringSync(), contains('if (coSoTien(m.tieuDe)) const DongSoTien(),'));
    expect(File('lib/them_tinh_nang.dart').readAsStringSync(), contains("if (coSoTien('\${h['noi_dung'] ?? ''}')) const DongSoTien(),"));
  });

  test('Bỏ "Soạn tin nhắc" khỏi app (sản phẩm đã bỏ tin nhắc soạn sẵn)', () {
    for (final f in ['lib/hom_nay.dart', 'lib/api.dart']) {
      final s = File(f).readAsStringSync();
      expect(s, isNot(contains('Soạn tin nhắc')), reason: f);
      expect(s, isNot(contains('soanTinNhac')), reason: f);
    }
  });

  for (final (nn, gioiThieu, tieuDe) in [
    ('vi', 'Hỏi Relic về bản ghi, công việc và lịch hẹn, hoặc nhờ Relic đặt lời nhắc bằng một câu. Muốn ghi âm thì bấm nút trên thẻ Relic.', 'Hồ sơ'),
    ('en', 'Ask Relic about your recordings, tasks and schedule, or have it set a reminder in one sentence. To record, press the button on your Relic card.', 'Profile'),
  ]) {
    testWidgets('Hỏi Relic ($nn): một câu giới thiệu chung với web', (t) async {
      expect(await mo(t, const HoiRelic(), nn), contains(gioiThieu));
    });

    testWidgets('Hồ sơ ($nn): có tiêu đề trang "$tieuDe" cỡ 24', (t) async {
      await mo(t, const HoSo(), nn);
      final r = find.text(tieuDe).evaluate().map((e) => (e.widget as RichText?)).whereType<RichText>();
      expect(find.text(tieuDe), findsWidgets);
      final co = find.byType(RichText).evaluate().map((e) => (e.widget as RichText).text).where((s) => s.toPlainText() == tieuDe).map((s) => s.style?.fontSize);
      expect(co, contains(24.0));
      expect(r, isNotNull);
    });

    testWidgets('Thông tin ($nn): Tên, Email, Số điện thoại, Vai trò, Hay dùng khi theo đúng thứ tự', (t) async {
      mucHoSo.value = 'thong-tin';
      final chu = (await mo(t, const HoSo(), nn)).toList();
      final nhan = nn == 'en' ? ['Your name', 'Email', 'Phone number', 'Role', 'Often used when'] : ['Tên', 'Email', 'Số điện thoại', 'Vai trò', 'Hay dùng khi'];
      final vt = [for (final n in nhan) chu.indexOf(n)];
      expect(vt.every((v) => v >= 0), isTrue, reason: '$nhan / $chu');
      expect(vt, [...vt]..sort());
      expect(chu, contains('xem-thu@example.com'));
    });
  }
}
