import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relic/cong_cu.dart';
import 'package:relic/nhom_ai.dart';

void main() {
  setUp(() {});

  testWidgets('Tài chính bản xem thử: còn được chi, mục tiêu, giao dịch', (t) async {
    await t.pumpWidget(const MaterialApp(home: ManTaiChinh()));
    await t.pumpAndSettle();
    expect(find.text('115.000đ'), findsOneWidget);
    expect(find.text('12.000.000đ / 30.000.000đ'), findsOneWidget);
    expect(find.text('Trưa ăn bún'), findsOneWidget);
  });

  testWidgets('Lịch tuần hiện thứ và giờ, mở form sửa đúng giá trị', (t) async {
    await t.pumpWidget(const MaterialApp(home: ManLichNhac()));
    await t.pumpAndSettle();
    await t.scrollUntilVisible(find.text('Họp giao ban'), 200, scrollable: find.byType(Scrollable).first);
    expect(find.text('Thứ 2 08:00'), findsOneWidget);
    await t.ensureVisible(find.text('Họp giao ban'));
    await t.pumpAndSettle();
    await t.tap(find.text('Họp giao ban'));
    await t.pumpAndSettle();
    expect(find.text('Sửa lịch tuần'), findsOneWidget);
    expect(find.text('08:00'), findsOneWidget);
  });

  testWidgets('Nhóm bản xem thử: tên nhóm, thành viên, nút mời', (t) async {
    await t.pumpWidget(const MaterialApp(home: ManNhom()));
    await t.pumpAndSettle();
    expect(find.text('Nhóm vận hành · bạn tạo'), findsOneWidget);
    expect(find.text('Bạn, Nhà cung cấp'), findsOneWidget);
    expect(find.text('Gửi lời mời'), findsOneWidget);
  });

  testWidgets('Kết nối AI: luồng chính là mở AI bằng địa chỉ đăng nhập; link khoá chỉ nằm trong mục AI không hỗ trợ đăng nhập', (t) async {
    await t.pumpWidget(const MaterialApp(home: ManKetNoiAI()));
    await t.pumpAndSettle();
    expect(find.text('ChatGPT'), findsOneWidget);
    expect(find.text('AI không hỗ trợ đăng nhập'), findsOneWidget);
    expect(find.text('Tạo link kết nối'), findsNothing);
  });

  test('tienVN chấm hàng nghìn', () {
    expect(tienVN(1234567), '1.234.567đ');
    expect(tienVN(-5000), '-5.000đ');
  });
}
