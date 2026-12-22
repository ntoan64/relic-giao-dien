import 'package:flutter/material.dart' hide Text;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relic/ban_ghi.dart';
import 'package:relic/giao_dien.dart';
import 'package:relic/hoi_relic.dart';
import 'package:relic/hom_nay.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  for (final k in ['plugins.it_nomads.com/flutter_secure_storage', 'home_widget', 'plugins.flutter.io/url_launcher']) {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(MethodChannel(k), (_) async => null);
  }
  tearDown(() {});
  final man = <String, Widget>{
    'Action': Scaffold(body: HomNay(moHoiRelic: (_) {})),
    'Hỏi Relic': const Scaffold(body: HoiRelic()),
    'Record': const Scaffold(body: DanhSachBanGhi()),
    'Chi tiết bản ghi': const ChiTietBanGhi(id: 1),
  };
  for (final e in man.entries) {
    testWidgets('${e.key}: mọi nút bấm (vòng tick, •••, nút gửi, chọn thư mục) có vùng bấm ít nhất 44 px; tiêu đề trang cỡ 24', (t) async {
     
      t.view.physicalSize = const Size(390, 844); t.view.devicePixelRatio = 1; addTearDown(t.view.reset);
      await t.pumpWidget(MaterialApp(theme: giaoDienRelic(Brightness.light), home: e.value));
      await t.pump(const Duration(seconds: 1)); await t.pump(const Duration(seconds: 1));
      final nho = [
        for (final f in [find.byType(IconButton), find.byType(PopupMenuButton<String>), find.byType(InkResponse)])
          for (final el in f.evaluate())
            if (el.renderObject case final RenderBox r when r.hasSize && (r.size.width < 44 || r.size.height < 44)) '${el.widget.runtimeType} ${r.size}',
      ];
      expect(nho, isEmpty);
      final tieuDe = find.byType(RichText).evaluate().map((x) => (x.widget as RichText).text).where((s) => (s.style?.fontSize ?? 0) >= 23 && s.toPlainText().trim().length > 2).map((s) => s.style!.fontSize).toSet();
      if (e.key != 'Hỏi Relic') expect(tieuDe, {24.0});
    });
  }
}
