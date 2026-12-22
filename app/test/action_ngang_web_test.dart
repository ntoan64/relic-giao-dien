import 'dart:io';
import 'package:flutter/material.dart' hide Text;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relic/giao_dien.dart';
import 'package:relic/hom_nay.dart';
import 'package:relic/ngon_ngu.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  for (final k in ['plugins.it_nomads.com/flutter_secure_storage', 'home_widget']) {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(MethodChannel(k), (_) async => null);
  }
  tearDown(() => ngonNgu.value = 'vi');

  test('Người làm giống web: "Bạn → khách", người khác thì tên, của chính mình thì không hiện', () {
    expect(nguoiLam({'ai_hua': 'Bạn', 'cho_ai': 'khách'}), 'Bạn → khách');
    expect(nguoiLam({'ai_hua': 'anh Ba', 'cho_ai': 'mình'}), 'anh Ba → bạn');
    expect(nguoiLam({'ai_hua': 'anh Ba'}), 'anh Ba');
    expect(nguoiLam({'ai_hua': 'tôi'}), isNull);
    expect(nguoiLam({}), isNull);
    ngonNgu.value = 'en';
    expect(nguoiLam({'ai_hua': 'Bạn', 'cho_ai': 'khách'}), 'You → khách');
  });

  test('Ngày giờ giống web: "01/12 13:40", tiếng Anh "1 Dec, 13:40"; chỉ có ngày thì không có giờ', () {
    expect(nhanLuc(DateTime(2026, 12, 1, 13, 40), coGio: true), '01/12 13:40');
    expect(nhanLuc(DateTime(2026, 12, 1), coGio: false), '01/12');
    ngonNgu.value = 'en';
    expect(nhanLuc(DateTime(2026, 12, 1, 13, 40), coGio: true), '1 Dec, 13:40');
  });

  for (final nn in ['vi', 'en']) {
    testWidgets('Action ($nn): việc hôm nay đã qua giờ nằm ở Quá hạn, tab Đang mở có số, mở việc có đủ thao tác như web', (t) async {
      ngonNgu.value = nn;
      addTearDown(() {});
      t.view.physicalSize = const Size(390, 2400); t.view.devicePixelRatio = 1; addTearDown(t.view.reset);
      await t.pumpWidget(MaterialApp(theme: giaoDienRelic(Brightness.light), home: Scaffold(body: HomNay(moHoiRelic: (_) {}))));
      await t.pump(const Duration(seconds: 1));
      final en = nn == 'en';
      final quaHan = find.textContaining(en ? 'Overdue' : 'Quá hạn'), homNay = find.textContaining(en ? 'Today' : 'Hôm nay');
      expect(quaHan, findsWidgets);
      final nha = find.textContaining(en ? 'Remind the supplier' : 'Nhắc nhà cung cấp');
      expect(t.getTopLeft(nha).dy, lessThan(t.getTopLeft(homNay.last).dy));
      expect(find.text(en ? 'Open  4' : 'Đang mở  4'), findsOneWidget);
      expect(find.textContaining(en ? 'You → ' : 'Bạn → khách'), findsOneWidget);
      await t.tap(find.textContaining(en ? 'quote for 2 devices' : 'Gửi báo giá 2 máy').first);
      await t.pump(const Duration(seconds: 1));
      for (final c in en ? ['+1 hour', '+1 day', 'Edit', 'Ask Relic', 'Google Calendar', 'Recording #2'] : ['+1 giờ', '+1 ngày', 'Sửa', 'Hỏi Relic', 'Google Calendar', 'Bản ghi #2']) {
        expect(find.text(c), findsOneWidget, reason: c);
      }
    });
  }


  test('Câu "Nối thẻ cần Android hoặc máy tính." không hiện nữa; chỉ iPhone trên web có câu riêng', () {
    final s = File('lib/hom_nay.dart').readAsStringSync();
    expect(s, isNot(contains("'Nối thẻ cần Android hoặc máy tính.'")));
    expect(s, contains('if (kIsWeb && webIos) Text(chuIphoneKhongNoi'));
  });
}
