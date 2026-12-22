import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relic/giao_dien.dart';

void main() {
  testWidgets('Nút đặt cạnh chữ trong một hàng không bóp chữ thành cột dọc', (t) async {
    t.view.physicalSize = const Size(700, 700); t.view.devicePixelRatio = 1; addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(theme: giaoDienRelic(Brightness.light), home: Scaffold(body: Row(children: [
      const Expanded(child: Text('Listen · Điện thoại · 00:06')),
      TextButton(onPressed: () {}, child: const Text('Tạm dừng')),
      FilledButton(onPressed: () {}, child: const Text('Kết thúc')),
    ]))));
    expect(t.takeException(), isNull);
    expect(t.getSize(find.text('Listen · Điện thoại · 00:06')).width, greaterThan(120));
    expect(find.text('Kết thúc'), findsOneWidget);
  });
}
