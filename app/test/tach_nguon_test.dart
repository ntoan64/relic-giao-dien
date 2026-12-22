import 'package:flutter_test/flutter_test.dart';
import 'package:relic/hoi_relic.dart';

void main() {
  test('tách nguồn có và không có mốc giờ', () {
    final p = tachNguon('Chốt giá [#12@3:15] và [#9].');
    expect(p.map((x) => x.chu).toList(), ['Chốt giá ', '#12 · 3:15', ' và ', '#9', '.']);
    expect(p[1].giay, 195);
    expect(p[3].giay, null);
    expect(p[3].id, 9);
  });
}
