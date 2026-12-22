import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relic/hom_nay.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  for (final k in ['plugins.it_nomads.com/flutter_secure_storage', 'home_widget']) {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(MethodChannel(k), (_) async => null);
  }

  testWidgets('Action: chạm chữ của dòng việc là mở ra, không đánh dấu xong; chỉ vòng tròn mới tick', (t) async {
   
    t.view.physicalSize = const Size(390, 2400); t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(home: Scaffold(body: HomNay(moHoiRelic: (_) {}))));
    await t.pumpAndSettle();
    final dong = find.byWidgetPredicate((w) => w is InkWell && w.key is ValueKey && '${(w.key as ValueKey).value}'.startsWith('mo-viec-')).first;
    final soTick = find.bySemanticsLabel('Đánh dấu xong').evaluate().length;
    await t.tap(dong);
    await t.pumpAndSettle();
    expect(find.bySemanticsLabel('Đánh dấu xong').evaluate().length, soTick, reason: 'chạm chữ mà vẫn đánh dấu xong');
    expect(find.text('+1 ngày'), findsOneWidget);
    await t.tapAt(t.getTopLeft(dong) + const Offset(40, 10));
    await t.pumpAndSettle();
    expect(find.text('+1 ngày'), findsNothing);
    final vong = find.bySemanticsLabel('Đánh dấu xong').first;
    expect(t.getSize(vong).width, greaterThanOrEqualTo(44));
  });
}
