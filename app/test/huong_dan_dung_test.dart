import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

const camNoi = [
  '1 lượt mỗi ngày', 'replayed once per day', 'once per day',
  'gửi dần trong lúc ghi', 'uploaded while you record', 'while you record',
  'Go to Tasks', 'Tasks > Team', 'vào Hôm nay', 'go to Today',
  'Thông tin > Nhóm', 'Thông tin > Hiển thị', 'Info > Display',
  'giữ nút và nói', 'thả tay là gửi', 'Hold and speak', 'release to send',
  'nút Action trên iPhone', 'iPhone Action button',
  'chế độ trả lời Nhanh',
];

List<String> loCamNoi(Iterable<File> tep) => [
      for (final f in tep)
        for (final (i, dong) in f.readAsLinesSync().indexed)
          for (final c in camNoi) if (dong.toLowerCase().contains(c.toLowerCase())) '${f.path}:${i + 1} "$c"',
    ];

const sinhTuWeb = 'huong_dan_du_lieu.dart';

void main() {
  test('Câu hướng dẫn trong app không còn nói tới chỗ, chế độ hay tính năng không còn (danh sách từ bảng rà hướng dẫn 30/11)', () {
    expect(loCamNoi(Directory('lib').listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart') && !f.path.endsWith(sinhTuWeb))), isEmpty);
  });

  test('Trợ giúp sinh từ web (HD_SAN) cũng sạch', () {
    expect(loCamNoi([File('lib/$sinhTuWeb')]), isEmpty);
  }, skip: 'Chờ web sửa HD_SAN theo bảng rà hướng dẫn 30/11 rồi chạy scripts/sinh_du_lieu_chung.cjs; bỏ skip khi đó');

  test('Ví dụ nhắc lặp luôn ghi gói Pro', () {
    final s = File('lib/cong_cu.dart').readAsStringSync();
    for (final m in RegExp(r'(sáng nào cũng 7[^"]*"|every morning at 7[^"]*")([^\n]{0,30})', caseSensitive: false).allMatches(s)) {
      expect(m[2], anyOf(contains('gói Pro'), contains('Pro plan')), reason: m[0]);
    }
  });
}
