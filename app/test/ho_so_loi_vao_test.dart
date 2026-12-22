import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relic/ho_so.dart';

void main() {
  testWidgets('Hồ sơ có lối vào Kết nối AI', (t) async {
   
    t.view.physicalSize = const Size(390, 4200); t.view.devicePixelRatio = 1;
    await t.pumpWidget(const MaterialApp(home: Scaffold(body: HoSo())));
    await t.pumpAndSettle();
    expect(find.text('Kết nối AI'), findsOneWidget);
    expect(find.text('Đăng xuất'), findsOneWidget);
  });
}
