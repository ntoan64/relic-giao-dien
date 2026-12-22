import 'package:flutter/material.dart' hide Text;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relic/ban_ghi.dart';
import 'package:relic/giao_dien.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  for (final k in ['plugins.it_nomads.com/flutter_secure_storage', 'home_widget']) {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(MethodChannel(k), (_) async => null);
  }
  tearDown(() {});

  for (final sang in [Brightness.light, Brightness.dark]) {
    test('Menu của Relic ($sang): nền phẳng, viền mảnh, bo 16, lề 6 như menu web', () {
      final m = giaoDienRelic(sang).popupMenuTheme;
      final hinh = m.shape as RoundedRectangleBorder;
      expect(hinh.borderRadius, BorderRadius.circular(ChuanBoGoc.the));
      expect(hinh.side.width, 1);
      expect(m.menuPadding, const EdgeInsets.all(6));
      expect(m.surfaceTintColor, Colors.transparent);
    });
  }

  testWidgets('Chọn thư mục ở Record là menu của Relic (không phải hộp chọn của hệ thống)', (t) async {
   
    t.view.physicalSize = const Size(390, 1600); t.view.devicePixelRatio = 1; addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(theme: giaoDienRelic(Brightness.light), home: const Scaffold(body: DanhSachBanGhi())));
    await t.pump(const Duration(seconds: 1)); await t.pump(const Duration(seconds: 1));
    expect(find.byType(DropdownButton<String>), findsNothing);
    await t.tap(find.byTooltip('Chọn thư mục'));
    await t.pump(); await t.pump(const Duration(milliseconds: 400));
    expect(find.text('Thư mục mới'), findsOneWidget);
  });
}
