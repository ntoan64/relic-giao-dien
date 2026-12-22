import 'package:flutter_test/flutter_test.dart';
import 'package:relic/thong_bao.dart';

void main() {
  test('Thông báo: trước hạn 2 tiếng (vàng) + đúng giờ (đỏ); bỏ việc đã qua, việc chỉ có ngày, việc quá 7 ngày', () {
    final bayGio = DateTime(2026, 11, 4, 16, 10);
    final d = {
      'hua': [
        {'id': 1, 'noi_dung': 'Gửi báo giá', 'han': '2026-11-04 17:30'},
        {'id': 2, 'noi_dung': 'Nộp báo cáo', 'han': '2026-11-05 09:00'},
        {'id': 3, 'noi_dung': 'Chỉ có ngày', 'han': '2026-11-05'},
        {'id': 4, 'noi_dung': 'Đã qua', 'han': '2026-11-04 09:00'},
        {'id': 5, 'noi_dung': 'Xa quá', 'han': '2026-11-20 09:00'},
      ],
      'nhac': [{'id': 9, 'viec': 'Gọi khách', 'luc': '2026-11-04 20:00'}],
    };
    final ds = lichThongBao(d, bayGio);
    expect(ds.map((l) => '${l.tieuDe} ${l.noiDung}').toList(), [
      '🔴 Tới hạn Gửi báo giá',
      '🟡 Sắp tới hạn · 20:00 Gọi khách',
      '🔴 Tới hạn Gọi khách',
      '🟡 Sắp tới hạn · 09:00 Nộp báo cáo',
      '🔴 Tới hạn Nộp báo cáo',
    ]);
    expect(ds[1].luc, DateTime(2026, 11, 4, 18, 0));
    expect(ds.map((l) => l.id).toSet().length, ds.length);
    expect(lichThongBao({}, bayGio), isEmpty);
  });
}
