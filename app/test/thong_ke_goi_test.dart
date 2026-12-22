import 'package:flutter/material.dart' hide Text;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relic/giao_dien.dart';
import 'package:relic/ho_so.dart';
import 'package:relic/ngon_ngu.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  for (final k in ['plugins.it_nomads.com/flutter_secure_storage', 'plugins.flutter.io/url_launcher', 'home_widget']) {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(MethodChannel(k), (_) async => null);
  }
  tearDown(() { ngonNgu.value = 'vi'; mucHoSo.value = null; });

  for (final (nn, nhan) in [('vi', ['Ngày có ghi âm', 'Bản ghi', 'Tổng giờ']), ('en', ['Days with recordings', 'Recordings', 'Total hours'])]) {
    testWidgets('Gói ($nn): có thống kê ngày có ghi âm, số bản ghi, tổng giờ như web', (t) async {
      ngonNgu.value = nn; mucHoSo.value = 'goi';
      t.view.physicalSize = const Size(390, 2400); t.view.devicePixelRatio = 1; addTearDown(t.view.reset);
      await t.pumpWidget(MaterialApp(theme: giaoDienRelic(Brightness.light), home: const Scaffold(body: HoSo())));
      await t.pump(const Duration(seconds: 1));
      await t.pump(const Duration(seconds: 1));
      for (final c in nhan) { expect(find.descendant(of: find.byType(ThongKeGoi), matching: find.text(c)), findsOneWidget, reason: c); }
      expect(find.descendant(of: find.byType(ThongKeGoi), matching: find.text('2.6')), findsOneWidget);
    });
  }
}
