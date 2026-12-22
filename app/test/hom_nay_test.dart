import 'package:flutter_test/flutter_test.dart';
import 'package:relic/hom_nay.dart';

void main() {
  test('Hôm nay: gom việc + lời nhắc của đúng ngày, xếp theo giờ', () {
    final d = {
      'hua': [
        {'id': 1, 'noi_dung': 'Gửi báo giá', 'han': '2026-11-02 17:00', 'ai_hua': 'anh Ba'},
        {'id': 2, 'noi_dung': 'Hoàn thiện demo', 'han': '2026-11-03 09:00', 'ai_hua': 'Bạn'},
        {'id': 3, 'noi_dung': 'Không có hạn', 'han': null},
        {'noi_dung': 'Thiếu id', 'han': '2026-11-02 08:00'},
      ],
      'nhac': [
        {'id': 9, 'viec': 'Gọi khách', 'luc': '2026-11-02 09:30'},
      ],
    };
    final ds = mucCuaNgay(d, DateTime(2026, 11, 2));
    expect(ds.map((m) => m.tieuDe).toList(), ['Gọi khách', 'Gửi báo giá']);
    expect(ds.first.loai, 'nhac');
    expect(ds.last.phu, 'anh Ba');
  });

  test('Hôm nay: hạn chỉ có ngày thì không hiện giờ; dữ liệu rỗng không lỗi', () {
    final ds = mucCuaNgay({'hua': [{'id': 5, 'noi_dung': 'Nộp báo cáo', 'han': '2026-11-02'}]}, DateTime(2026, 11, 2));
    expect(ds.single.coGio, false);
    expect(mucCuaNgay({}, DateTime(2026, 11, 2)), isEmpty);
  });

  test('Sắp tới: mọi việc và nhắc sau hôm nay, kể cả xa hơn 7 ngày, không lẫn hôm nay', () {
    final d = {
      'nhac': [{'id': 1, 'luc': '2026-12-31 09:00', 'viec': 'Nộp thuế'}, {'id': 2, 'luc': '2026-11-27 20:00', 'viec': 'Gọi mẹ'}],
      'hua': [{'id': 3, 'noi_dung': 'Gửi báo giá', 'han': '2026-11-30 17:00'}],
    };
    final ds = mucCuaNgay(d, DateTime(2026, 11, 27), sau: true);
    expect(ds.map((m) => m.tieuDe).toList(), ['Gửi báo giá', 'Nộp thuế']);
  });

  test('Hôm nay: việc quá hạn là việc có hạn trước đầu ngày, cũ nhất trước', () {
    final d = {'hua': [
      {'id': 1, 'noi_dung': 'Hôm nay', 'han': '2026-11-04 08:00'},
      {'id': 2, 'noi_dung': 'Trễ 1 ngày', 'han': '2026-11-03 17:00', 'ai_hua': 'Nhà cung cấp'},
      {'id': 3, 'noi_dung': 'Trễ 3 ngày', 'han': '2026-11-01'},
      {'id': 4, 'noi_dung': 'Không hạn', 'han': null},
    ]};
    final ds = viecQuaHan(d, DateTime(2026, 11, 4));
    expect(ds.map((m) => m.tieuDe).toList(), ['Trễ 3 ngày', 'Trễ 1 ngày']);
    expect(ds.last.phu, 'Nhà cung cấp');
    expect(ds.first.coGio, false);
  });
}
