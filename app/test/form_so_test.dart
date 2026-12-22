import 'package:flutter_test/flutter_test.dart';
import 'package:relic/cong_cu.dart';

void main() {
  test('đọc số tiền kiểu nói', () {
    expect(docTien('40k'), 40000);
    expect(docTien('1.5tr'), 1500000);
    expect(docTien('2,5 tr'), 2500000);
    expect(docTien('1.200.000'), 1200000);
    expect(docTien('abc'), 0);
  });
  test('ngày giờ và tháng hiện rõ', () {
    expect(hienNgayGio('2026-11-10 09:05'), 'Thứ 3, 10/11/2026 · 09:05');
    expect(hienThang('2027-12'), 'Tháng 12/2027');
    expect(hienThang(''), null);
  });
}
