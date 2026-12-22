import 'package:flutter_test/flutter_test.dart';
import 'package:relic/widget_relic.dart';

void main() {
  final bayGio = DateTime(2026, 11, 10, 9, 0);
  test('việc tiếp theo là việc gần nhất chưa tới', () {
    final v = viecTiepTheo({
      'nhacDs': [{'luc': '2026-11-10 08:00', 'viec': 'Đã qua'}, {'luc': '2026-11-10 14:00', 'viec': 'Gọi anh Tùng'}],
      'hua': [{'han': '2026-11-11 09:00', 'noi_dung': 'Gửi báo giá'}],
      'lichDs': [],
    }, bayGio);
    expect(v?.gio, '14:00');
    expect(v?.viec, 'Gọi anh Tùng');
  });
  test('lịch tuần tính ra ngày kế tiếp, khác ngày thì có ngày tháng', () {
    final v = viecTiepTheo({'lichDs': [{'thu': 3, 'gio': 8, 'phut': 30, 'viec': 'Học Java'}]}, bayGio);
    expect(v?.gio, '11/11 08:30');
  });
  test('không có gì thì null', () => expect(viecTiepTheo({}, bayGio), isNull));
}
