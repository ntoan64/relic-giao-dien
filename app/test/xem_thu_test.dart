import 'package:flutter_test/flutter_test.dart';
import 'package:relic/api.dart';

void main() {
  test('Bản xem thử: câu hỏi được trả lời kèm nguồn nghe được, chỉ câu lệnh mới báo là bản mẫu', () {
    final hoi = '${(ApiRelic.traLoiXemThu('Buổi họp gần nhất chốt những gì?')['tin'] as List).first['chu']}';
    expect(hoi, contains('[#1@0:10]'));
    expect(hoi, isNot(contains('Bản mẫu nên Relic')));
    final lenh = '${(ApiRelic.traLoiXemThu('Mai 9 giờ nhắc mình gọi khách')['tin'] as List).first['chu']}';
    expect(lenh, contains('Bản mẫu nên Relic'));
  });

  test('Bản xem thử: biên bản mẫu là của người xem, có việc tick được và mốc giờ từng lượt', () async {
   
    final b = await ApiRelic.i.banGhi(1);
    expect(b['la_cua_ban'], true);
    expect(b['co_am'], true);
    expect((b['doan'] as List).length, greaterThan(1));
    expect(await ApiRelic.i.camKetBanGhi(1), isNotEmpty);
    expect(ApiRelic.i.amBanGhi(1).uri.scheme, 'data');
  });
}
