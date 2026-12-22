import 'package:flutter/material.dart' hide Text;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relic/ban_ghi.dart';
import 'package:relic/giao_dien.dart';
import 'package:relic/ngon_ngu.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  for (final k in ['plugins.it_nomads.com/flutter_secure_storage', 'home_widget']) {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(MethodChannel(k), (_) async => null);
  }
  tearDown(() { ngonNgu.value = 'vi'; });

  for (final (nn, them, tuyChon) in [('vi', 'Thêm', 'Tuỳ chọn'), ('en', 'Add', 'Options')]) {
    testWidgets('Record ($nn): nút ⋯ của danh sách và nút ··· trên từng bản ghi như web; bấm ··· mở bản ghi', (t) async {
      ngonNgu.value = nn;
      t.view.physicalSize = const Size(390, 1600); t.view.devicePixelRatio = 1; addTearDown(t.view.reset);
      await t.pumpWidget(MaterialApp(theme: giaoDienRelic(Brightness.light), home: const Scaffold(body: DanhSachBanGhi())));
      await t.pump(const Duration(seconds: 1)); await t.pump(const Duration(seconds: 1));
      expect(find.byTooltip(them), findsOneWidget);
      expect(find.byTooltip(tuyChon), findsNWidgets(3));
      await t.tap(find.byTooltip(tuyChon).first);
      await t.pump(); await t.pump(const Duration(seconds: 1));
      expect(find.byType(ChiTietBanGhi), findsOneWidget);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 2));
    });
  }
}
