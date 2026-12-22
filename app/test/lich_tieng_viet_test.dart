import 'dart:io';
import 'package:flutter/material.dart' hide Text, InputDecoration;
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relic/hom_nay.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  for (final k in ['plugins.it_nomads.com/flutter_secure_storage', 'home_widget']) {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(MethodChannel(k), (_) async => null);
  }

  test('App gắn bản địa hoá vi và en để lịch, đồng hồ hiện đúng ngôn ngữ', () {
    final s = File('lib/main.dart').readAsStringSync();
    expect(s, contains('localizationsDelegates: GlobalMaterialLocalizations.delegates'));
    expect(s, contains("supportedLocales: const [Locale('vi'), Locale('en')]"));
    expect(s, contains('locale: Locale(ngonNgu.value)'));
  });

  testWidgets('Lịch chọn ngày hiện tiếng Việt; Lặp lại là menu Relic, không phải ô thả xuống của hệ thống', (t) async {
   
    t.view.physicalSize = const Size(390, 2400); t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(locale: const Locale('vi'), supportedLocales: const [Locale('vi'), Locale('en')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates, home: Scaffold(body: HomNay(moHoiRelic: (_) {}))));
    await t.pumpAndSettle();
    await t.tap(find.text('Thêm nhắc'));
    await t.pumpAndSettle();
    expect(find.byType(DropdownButtonFormField<String>), findsNothing);
    expect(find.widgetWithText(PopupMenuButton<String>, 'Lặp lại'), findsOneWidget);
    await t.tap(find.text('Lặp lại'));
    await t.pumpAndSettle();
    expect(find.byType(PopupMenuItem<String>), findsWidgets);
    await t.tapAt(const Offset(5, 5));
    await t.pumpAndSettle();
    await t.tap(find.text('Lúc'));
    await t.pumpAndSettle();
    expect(find.byType(DatePickerDialog), findsOneWidget);
    final l = MaterialLocalizations.of(t.element(find.byType(DatePickerDialog)));
    expect(find.text(l.cancelButtonLabel), findsOneWidget);
    expect(l.cancelButtonLabel, isNot('Cancel'));
    expect(find.text('Cancel'), findsNothing);
  });
}
