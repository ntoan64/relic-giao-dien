import 'package:flutter_test/flutter_test.dart';
import 'package:relic/api.dart';

void main() {
  test('Tin trả lời: giọng đọc gắn vào câu chữ ngay trước; tin rỗng bị bỏ', () {
    final ds = ApiRelic.docTin([
      {'chu': 'Đã đặt nhắc 9:00 mai.'},
      {'am': 'QUJD', 'ten': 'tra-loi.mp3'},
      {'chu': '  '},
      {'chu': 'Cần gì thêm không?'},
    ]);
    expect(ds.map((t) => t.chu).toList(), ['Đã đặt nhắc 9:00 mai.', 'Cần gì thêm không?']);
    expect(ds.first.am, 'QUJD');
    expect(ds.last.am, isNull);
    expect(ApiRelic.docTin(null), isEmpty);
  });
}
