import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relic/ban_ghi.dart';
import 'package:relic/giao_dien.dart';

void main() {
  testWidgets('Sơ đồ ý: hiện đủ chữ từng cấp, không cắt', (t) async {
    const danY = '- Ra mắt bản thử\n  - Ngày 15/11, ngân sách giữ nguyên dù chi phí quảng cáo tăng mạnh trong tháng\n- Việc cần làm';
    await t.pumpWidget(MaterialApp(theme: giaoDienRelic(Brightness.light),
        home: const Scaffold(body: SizedBox(width: 320, child: CaySoDo(goc: 'Họp kế hoạch', danY: danY)))));
    expect(find.text('Họp kế hoạch'), findsOneWidget);
    expect(find.text('Ngày 15/11, ngân sách giữ nguyên dù chi phí quảng cáo tăng mạnh trong tháng'), findsOneWidget);
    expect(find.text('Việc cần làm'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('Sơ đồ ý: nhánh xếp cột sang phải, ô cùng cấp không chồng nhau, rộng thì cuộn ngang', (t) async {
    const danY = '- Ra mắt bản thử\n  - Ngày 15/11\n  - Bản demo xong trước ngày 12\n- Ngân sách quảng cáo\n  - Giữ nguyên như tháng trước\n'
        '- Phân công\n  - Ba: báo giá thiết bị thứ Sáu\n    - Gửi qua email';
    await t.pumpWidget(MaterialApp(theme: giaoDienRelic(Brightness.dark),
        home: const Scaffold(body: SizedBox(width: 320, child: CaySoDo(goc: 'Họp kế hoạch', danY: danY)))));
    Rect o(String s) => t.getRect(find.text(s));
    expect(o('Ra mắt bản thử').left, greaterThan(o('Họp kế hoạch').right));
    expect(o('Ngày 15/11').left, greaterThan(o('Ra mắt bản thử').right));
    expect(o('Gửi qua email').left, greaterThan(o('Ba: báo giá thiết bị thứ Sáu').right));
    expect(o('Ngân sách quảng cáo').top, greaterThan(o('Ra mắt bản thử').bottom));
    expect(o('Phân công').top, greaterThan(o('Ngân sách quảng cáo').bottom));
    expect(o('Bản demo xong trước ngày 12').top, greaterThan(o('Ngày 15/11').bottom));
    expect(find.byType(SingleChildScrollView), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('Ai nói gì: tên đã kiểm chứng kèm câu làm bằng chứng, nút sửa tên; lời chép thay nhãn bằng tên', (t) async {
   
    addTearDown(() {});
    await t.binding.setSurfaceSize(const Size(800, 5000));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(MaterialApp(theme: giaoDienRelic(Brightness.light), home: const ChiTietBanGhi(id: 1)));
    await t.pump();
    await t.pump(const Duration(milliseconds: 100));
    expect(find.text('Thêm chi tiết'), findsNothing);
    await t.tap(find.byType(ExpansionTile));
    await t.pumpAndSettle();
    expect(find.text('Ai nói gì'), findsOneWidget);
    expect(find.textContaining('“Anh ơi, báo giá thiết bị sao rồi anh?” · được gọi tên rồi đáp lời', findRichText: true), findsOneWidget);
    expect(find.text('Sửa tên'), findsNWidgets(2));
    expect(find.textContaining('Thứ 6 anh gửi báo giá', findRichText: true), findsOneWidget);
    expect(find.textContaining('Nhà cung cấp', findRichText: true), findsWidgets);
    expect(find.textContaining('[Người 2]', findRichText: true), findsNothing);
  });

  test('Lời chép: chỉ thay nhãn có tên, không đụng Người 12', () {
    final b = {'chep_loi': '[Người 1] Anh Ba ơi.\n[Người 2] Ừ.\n[Người 12] Ờ.', 'nguoi_tham_gia': [
      {'nhan': 'Người 1', 'ten': 'Bạn'}, {'nhan': 'Người 2', 'ten': 'Ba'}, {'nhan': 'Người 12', 'ten': 'Người 12'}]};
    expect(chepCoTen(b), '[Bạn] Anh Ba ơi.\n[Ba] Ừ.\n[Người 12] Ờ.');
  });
}
