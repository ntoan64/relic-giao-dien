import 'package:flutter/material.dart' hide Text;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relic/ho_so.dart';
import 'package:relic/hom_nay.dart';
import 'package:relic/ban_ghi.dart';
import 'package:relic/giao_dien.dart';
import 'package:relic/ngon_ngu.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'), (_) async => null);
  tearDown(() => ngonNgu.value = 'vi');
  final vi = RegExp('[ạảấầậắằặếềệịọốồộớờợụứừựỳđ]');
  for (final (ten, man) in <(String, Widget)>[('ho_so', const HoSo()), ('hom_nay', HomNay(moHoiRelic: (_) {})), ('ban_ghi', const DanhSachBanGhi())]) {
    testWidgets('tiếng Anh: $ten', (t) async {
      ngonNgu.value = 'en';
      t.view.physicalSize = const Size(800, 3000); t.view.devicePixelRatio = 1; addTearDown(t.view.reset);
      await t.pumpWidget(MaterialApp(theme: giaoDienRelic(Brightness.light), home: Scaffold(body: man)));
      await t.pump(const Duration(seconds: 1));
      final con = find.byType(RichText).evaluate().map((e) => (e.widget as RichText).text.toPlainText()).where(vi.hasMatch).toSet();
      debugPrint('CON[$ten]: ${con.join(' | ')}');
    });
  }
}
