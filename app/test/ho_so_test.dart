import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relic/giao_dien.dart';
import 'package:relic/ho_so.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'), (_) async => null);

  testWidgets('Hồ sơ: kéo nút sáng/tối thì đổi giao diện, Theo thiết bị trở lại theo hệ thống', (t) async {
   
    cheDoGiaoDien.value = ThemeMode.light;
    await t.pumpWidget(ValueListenableBuilder(valueListenable: cheDoGiaoDien, builder: (_, che, _) => MaterialApp(
        theme: giaoDienRelic(Brightness.light), darkTheme: giaoDienRelic(Brightness.dark), themeMode: che,
        home: const Scaffold(body: HoSo()))));
    await t.pumpAndSettle();
    await t.tap(find.text('Thông tin'));
    await t.pumpAndSettle();
    await t.scrollUntilVisible(find.byType(NutSangToi), 200, scrollable: find.byType(Scrollable).first);
    await t.pumpAndSettle();
    final nut = find.descendant(of: find.byType(NutSangToi), matching: find.byType(GestureDetector)).first;
    await t.tap(nut);
    await t.pumpAndSettle();
    expect(cheDoGiaoDien.value, ThemeMode.dark);
    await t.tap(nut);
    await t.pumpAndSettle();
    expect(cheDoGiaoDien.value, ThemeMode.light);
    await t.tap(find.text('Theo thiết bị'));
    await t.pumpAndSettle();
    expect(cheDoGiaoDien.value, ThemeMode.system);
  });
}
