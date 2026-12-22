import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relic/dang_nhap.dart';
import 'package:relic/giao_dien.dart';

void main() {
  testWidgets('Vào Relic: màn đầu có Google và email, không có Apple; màn email 2 ô, báo lỗi dưới ô; Cách khác quay lại', (t) async {
    t.view.physicalSize = const Size(800, 2400); t.view.devicePixelRatio = 1; addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(theme: giaoDienRelic(Brightness.light), home: const DangNhap()));
    expect(find.byType(TextField), findsNothing);
    expect(find.text('Tiếp tục với Apple'), findsNothing);
    expect(find.text('Tiếp tục với Google'), findsOneWidget);
    expect(find.textContaining('iPhone'), findsNothing);
    expect(find.byKey(const ValueKey('nut-apple')), findsNothing);
    await t.tap(find.text('Tiếp tục với email'));
    await t.pump();
    expect(find.text('Email và mật khẩu'), findsOneWidget);
    expect(find.byType(TextField), findsNWidgets(2));
    expect(find.text('Quên mật khẩu?'), findsOneWidget);
    expect(find.text('Tiếp tục với Google'), findsNothing);
    await t.ensureVisible(find.byType(FilledButton));
    await t.pump();
    await t.tap(find.byType(FilledButton));
    await t.pump();
    expect(find.text('Điền email.'), findsOneWidget);
    expect(find.text('Điền mật khẩu.'), findsOneWidget);
    await t.tap(find.text('Cách khác'));
    await t.pump();
    expect(find.text('Tiếp tục với Google'), findsOneWidget);
  });

  testWidgets('Thêm máy: cùng màn mã in trong hộp, không có ô đồng ý; thiếu mã thì báo dưới ô', (t) async {
    t.view.physicalSize = const Size(800, 2400); t.view.devicePixelRatio = 1; addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(theme: giaoDienRelic(Brightness.light), home: const DangNhap(themMay: true)));
    expect(find.text('Thêm máy Relic'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
    expect(find.byType(CheckboxListTile), findsNothing);
    await t.ensureVisible(find.byType(FilledButton));
    await t.pump();
    await t.tap(find.byType(FilledButton));
    await t.pump();
    expect(find.text('Nhập mã in trong hộp.'), findsOneWidget);
  });

  testWidgets('Logo Relic vẽ được từ đầu tới cuối hiệu ứng', (t) async {
    for (final p in [0.0, .3, .5, 1.0]) {
      await t.pumpWidget(MaterialApp(home: Center(child: LogoRelic(tien: p))));
      expect(find.byType(LogoRelic), findsOneWidget);
    }
  });

}
