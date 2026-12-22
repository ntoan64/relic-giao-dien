import 'package:flutter/material.dart' hide Text, InputDecoration;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relic/hom_nay.dart';
import 'package:relic/ngon_ngu.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  for (final k in ['plugins.it_nomads.com/flutter_secure_storage', 'home_widget']) {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(MethodChannel(k), (_) async => null);
  }

  Future<void> moAction(WidgetTester t) async {
   
    t.view.physicalSize = const Size(390, 2400); t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(home: Scaffold(body: HomNay(moHoiRelic: (_) {}))));
    await t.pumpAndSettle();
  }

  testWidgets('Action: có Thêm việc và Thêm nhắc như web, mở đúng form trống', (t) async {
    await moAction(t);
    await t.tap(find.text('Thêm nhắc'));
    await t.pumpAndSettle();
    expect(find.text('Thêm nhắc việc'), findsOneWidget);
    expect(find.text('Lặp lại'), findsOneWidget);
    expect(find.text('Xoá'), findsNothing);
    Navigator.of(t.element(find.text('Thêm nhắc việc'))).pop();
    await t.pumpAndSettle();
    await t.tap(find.text('Thêm việc'));
    await t.pumpAndSettle();
    expect(find.text('Thêm việc theo dõi'), findsOneWidget);
  });

  testWidgets('Action: Sửa có sẵn ở dòng mở ra và menu ⋯, không cần bật tính năng nâng cao; form điền sẵn việc đang có', (t) async {
    await moAction(t);
    final dong = find.byWidgetPredicate((w) => w is InkWell && w.key is ValueKey && '${(w.key as ValueKey).value}'.startsWith('mo-viec-viec')).first;
    final ten = (t.widget<InkWell>(dong).key as ValueKey).value as String;
    await t.tap(dong);
    await t.pumpAndSettle();
    await t.tap(find.descendant(of: find.byKey(ValueKey(ten)), matching: find.text('Sửa')));
    await t.pumpAndSettle();
    expect(find.text('Sửa việc theo dõi'), findsOneWidget);
    expect(find.text('Xoá'), findsOneWidget);
    final o = t.widget<TextField>(find.byType(TextField).first);
    expect(o.controller!.text, isNotEmpty);
    Navigator.of(t.element(find.text('Sửa việc theo dõi'))).pop();
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Thêm thao tác').first);
    await t.pumpAndSettle();
    expect(find.text('Sửa'), findsWidgets);
  });

  testWidgets('Action tiếng Anh: nút và tiêu đề form không còn chữ Việt', (t) async {
    datNgonNgu('en');
    addTearDown(() => datNgonNgu('vi'));
    await moAction(t);
    expect(find.text('Add task'), findsOneWidget);
    await t.tap(find.text('Add reminder'));
    await t.pumpAndSettle();
    expect(find.text('Add reminder'), findsWidgets);
    expect(find.text('Repeat'), findsOneWidget);
  });
}
