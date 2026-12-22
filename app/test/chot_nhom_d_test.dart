import 'package:flutter/material.dart' hide Text;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relic/giao_dien.dart';
import 'package:relic/ho_so.dart';
import 'package:relic/ngon_ngu.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final kenh = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  kenh.setMockMethodCallHandler(const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
      (c) async => c.method == 'read' && (c.arguments as Map)['key'] == 'relic_ma' ? 'ma-ai' : null);
  for (final k in ['home_widget', 'plugins.flutter.io/url_launcher']) { kenh.setMockMethodCallHandler(MethodChannel(k), (_) async => null); }
  kenh.setMockMethodCallHandler(SystemChannels.platform, (_) async => null);
  tearDown(() { ngonNgu.value = 'vi'; mucHoSo.value = null; });

  for (final nn in ['vi', 'en']) {
    final en = nn == 'en';

    testWidgets('Trợ giúp ($nn): góp ý gửi ngay tại chỗ, cùng các loại góp ý với web', (t) async {
      ngonNgu.value = nn; mucHoSo.value = 'tro-giup';
      t.view.physicalSize = const Size(390, 2400); t.view.devicePixelRatio = 1; addTearDown(t.view.reset);
      await t.pumpWidget(MaterialApp(theme: giaoDienRelic(Brightness.light), home: const Scaffold(body: HoSo())));
      await t.pump(const Duration(seconds: 1)); await t.pump(const Duration(seconds: 1));
      expect(find.widgetWithText(FilledButton, en ? 'Send feedback' : 'Gửi góp ý'), findsOneWidget);
      expect(find.text(en ? 'Want more features' : 'Muốn thêm chức năng'), findsOneWidget);
      await t.tap(find.text(en ? 'Want more features' : 'Muốn thêm chức năng'));
      await t.pump(const Duration(seconds: 1));
      for (final c in en ? ['Want less / simpler', 'Report bug', 'Other'] : ['Muốn bớt / đơn giản hơn', 'Báo lỗi', 'Khác']) { expect(find.text(c), findsWidgets, reason: c); }
    });
  }
}
