import 'package:flutter/material.dart' hide Text;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relic/giao_dien.dart';
import 'package:relic/ho_so.dart';
import 'package:relic/ngon_ngu.dart';
import 'package:relic/nhom_ai.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  for (final k in ['plugins.it_nomads.com/flutter_secure_storage', 'plugins.flutter.io/url_launcher', 'home_widget']) {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(MethodChannel(k), (_) async => null);
  }
  tearDown(() { ngonNgu.value = 'vi'; mucHoSo.value = null; });
  final vi = RegExp('[ạảấầậắằặếềệịọốồộớờợụứừựỳđĐăâêôơưáàéèíìóòúùýãõ]');

  Future<Set<String>> mo(WidgetTester t, Widget w) async {
    ngonNgu.value = 'en';
    t.view.physicalSize = const Size(390, 2400); t.view.devicePixelRatio = 1; addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(theme: giaoDienRelic(Brightness.light), home: w));
    await t.pump(const Duration(seconds: 1));
    await t.pump(const Duration(seconds: 1));
    return find.byType(RichText).evaluate().map((x) => (x.widget as RichText).text.toPlainText()).toSet();
  }

  testWidgets('Trí nhớ bằng tiếng Anh: nút xoá từng dòng không còn chữ Việt', (t) async {
    await mo(t, const ManTriNho());
    final nhan = find.byType(IconButton).evaluate().map((e) => (e.widget as IconButton).tooltip ?? '').where((s) => s.isNotEmpty).toList();
    expect(nhan, isNotEmpty);
    expect(nhan.where(vi.hasMatch), isEmpty);
    expect(nhan, contains('Delete'));
  });

  testWidgets('Gói bằng tiếng Anh: đếm câu hỏi ghi "questions left", không còn "sentence"', (t) async {
    mucHoSo.value = 'goi';
    final chu = await mo(t, const Scaffold(body: HoSo()));
    expect(chu.any((s) => RegExp(r'^\d+ of \d+ questions left$').hasMatch(s)), isTrue, reason: chu.join(' | '));
    expect(chu.any((s) => s.contains('sentence')), isFalse);
    expect(chu.any((s) => RegExp(r'^\d+ of \d+ minutes left$').hasMatch(s)), isTrue);
  });
}
