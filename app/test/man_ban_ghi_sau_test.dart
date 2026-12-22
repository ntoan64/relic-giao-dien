import 'package:flutter/material.dart' hide Text;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relic/api.dart';
import 'package:relic/ban_ghi.dart';
import 'package:relic/giao_dien.dart';
import 'package:relic/ngon_ngu.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final kho = <String, String>{};
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'), (c) async {
    final a = (c.arguments as Map?) ?? {};
    if (c.method == 'read') return kho[a['key']];
    if (c.method == 'write') kho[a['key'] as String] = a['value'] as String;
    return null;
  });
  for (final k in ['home_widget', 'plugins.flutter.io/url_launcher']) {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(MethodChannel(k), (_) async => null);
  }
  tearDown(() { ngonNgu.value = 'vi'; });

  test('Tìm không dấu: "hop" khớp "Họp", "d" khớp "đ", không phân biệt hoa thường', () {
    expect(viTriKhop('Họp kế hoạch, HỌP lại', 'hop'), [0, 14]);
    expect(viTriKhop('đi đâu', 'di dau'), [0]);
    expect(viTriKhop('Đã xong', 'da'), [0]);
    expect(viTriKhop('abc', '  '), isEmpty);
  });

  test('Mốc giờ: dưới 1 giờ là mm:ss, từ 1 giờ là h:mm:ss; tốc độ ghi 0.75x 1x 1.25x 1.5x 2x', () {
    expect([gioDong(41), gioDong(725), gioDong(3725)], ['00:41', '12:05', '1:02:05']);
    expect(ApiRelic.tocDoCo.map(nhanTocDo).toList(), ['0.75x', '1x', '1.25x', '1.5x', '2x']);
  });

  test('Tốc độ phát nhớ theo máy: đọc lại giá trị đã lưu, giá trị lạ thì về 1x', () async {
    kho.clear();
    expect(await ApiRelic.i.tocDoPhat(), 1.0);
    await ApiRelic.i.datTocDoPhat(1.5);
    expect(kho['relic_toc_do'], '1.5');
    expect(await ApiRelic.i.tocDoPhat(), 1.5);
    kho['relic_toc_do'] = '3';
    expect(await ApiRelic.i.tocDoPhat(), 1.0);
    expect(ApiRelic.khoaTaiKhoan, isNot(contains('relic_toc_do')));
  });

  const chep = '[An] Mở đầu buổi họp sáng nay\n[Bình] Ngân sách tháng sau cần chốt\n[An] Họp lại vào thứ sáu nhé';
  const doan = [[5, 'Mở đầu buổi họp sáng nay'], [70, 'Ngân sách tháng sau cần chốt'], [3602, 'Họp lại vào thứ sáu nhé']];

  Future<void> mo(WidgetTester t, {void Function(int)? nghe}) async {
    t.view.physicalSize = const Size(390, 2400); t.view.devicePixelRatio = 1; addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(theme: giaoDienRelic(Brightness.light), home: Scaffold(body: SingleChildScrollView(child: LoiChepDep(chu: chep, doan: doan, nghe: nghe)))));
    await t.pump();
  }

  testWidgets('Lời chép: mỗi dòng có mốc giờ, bấm mốc là nghe từ đó; không có âm thanh vẫn hiện giờ', (t) async {
    final nghe = <int>[];
    await mo(t, nghe: nghe.add);
    for (final g in ['00:05', '01:10', '1:00:02']) { expect(find.textContaining(g), findsOneWidget, reason: g); }
    await t.tap(find.textContaining('01:10'));
    expect(nghe, [70]);
    expect(find.bySemanticsLabel(RegExp('Nghe từ đây')), findsNWidgets(3));
    await mo(t);
    expect(find.textContaining('1:00:02'), findsOneWidget);
  });

  testWidgets('Tìm trong lời chép: đếm kết quả, tới lui vòng tròn, không có thì báo Không thấy', (t) async {
    await mo(t);
    await t.enterText(find.byType(TextField), 'hop');
    await t.pump();
    expect(find.text('1/2'), findsOneWidget);
    await t.tap(find.byTooltip('Kết quả sau'));
    await t.pump();
    expect(find.text('2/2'), findsOneWidget);
    await t.tap(find.byTooltip('Kết quả sau'));
    await t.pump();
    expect(find.text('1/2'), findsOneWidget);
    await t.tap(find.byTooltip('Kết quả trước'));
    await t.pump();
    expect(find.text('2/2'), findsOneWidget);
    await t.enterText(find.byType(TextField), 'xyz');
    await t.pump();
    expect(find.text('Không thấy'), findsOneWidget);
  });

  testWidgets('Tiếng Anh: ô tìm, nút tới lui và Không thấy đều dịch', (t) async {
    ngonNgu.value = 'en';
    await mo(t);
    expect(find.text('Search the transcript'), findsOneWidget);
    await t.enterText(find.byType(TextField), 'zzz');
    await t.pump();
    expect(find.text('No matches'), findsOneWidget);
    expect(find.byTooltip('Previous match'), findsOneWidget);
    expect(find.byTooltip('Next match'), findsOneWidget);
  });

  for (final nn in ['vi', 'en']) {
    testWidgets('Màn bản ghi ($nn): nhảy nhanh Tóm tắt · Lời chép · Sơ đồ ý; bấm Sơ đồ ý thì mở phần sơ đồ', (t) async {
      ngonNgu.value = nn;
      t.view.physicalSize = const Size(390, 844); t.view.devicePixelRatio = 1; addTearDown(t.view.reset);
      await t.pumpWidget(MaterialApp(theme: giaoDienRelic(Brightness.light), home: const ChiTietBanGhi(id: 1)));
      await t.pump(const Duration(seconds: 1));
      await t.pump(const Duration(seconds: 1));
      final nhan = nn == 'en' ? ['Summary', 'Transcript', 'Mind map'] : ['Tóm tắt', 'Lời chép', 'Sơ đồ ý'];
      for (final c in nhan) { expect(find.widgetWithText(TextButton, c), findsOneWidget, reason: c); }
      expect(find.text(nhan[2]), findsOneWidget);
      await t.tap(find.widgetWithText(TextButton, nhan[2]));
      await t.pump(const Duration(seconds: 1));
      await t.pump(const Duration(seconds: 1));
      expect(find.text(nhan[2]), findsNWidgets(2));
    });
  }

}
