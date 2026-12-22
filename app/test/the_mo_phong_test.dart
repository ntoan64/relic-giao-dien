import 'package:flutter_test/flutter_test.dart';
import 'package:relic/api.dart';
import 'package:relic/may/dich_vu_the.dart';

void main() {
  test('Bản giao diện luôn ở chế độ xem thử và không trỏ tới máy chủ thật', () {
    expect(ApiRelic.i.xemThu, isTrue);
    expect(ApiRelic.i.daVao, isTrue);
    expect(Uri.parse(diaChiRelic).host, 'example.invalid');
  });

  test('Thẻ mô phỏng: kết nối, báo pin, lấy bản ghi mẫu, duyệt lệnh chờ, ngắt', () async {
    final dv = DichVuThe(tre: Duration.zero);
    expect(dv.trangThai, TrangThaiThe.chuaGhep);
    expect(await dv.layBanGhi(), isNull);

    await dv.ghep('the-thu', 'Relic Card');
    expect(dv.daKetNoi, isTrue);
    expect(dv.pin, 87);
    expect(dv.soBanGhiMoi, 3);

    final kq = await dv.layBanGhi();
    expect(kq, (ghi: 2, lenh: 0, cho: 1));
    expect(dv.soBanGhiMoi, 0);
    expect(dv.fileTrenThe.values.where((v) => v == 'da').length, 2);
    expect(dv.lenhCho.length, 1);

    await dv.guiLenhCho(dv.lenhCho.single);
    expect(dv.lenhCho, isEmpty);
    expect(dv.fileTrenThe.values.toSet(), {'da'});

    dv.bamGhi();
    expect(dv.demMoc.dangGhi, isTrue);
    dv.go('gửi báo giá', 'viec');
    expect(dv.demMoc.ghiChu.single.chu, 'gửi báo giá');
    dv.bamLuu();
    expect(dv.demMoc.dangGhi, isFalse);
    expect(dv.soBanGhiMoi, 1);

    await dv.ngat(quen: true);
    expect(dv.trangThai, TrangThaiThe.chuaGhep);
    expect(dv.id, isNull);
  });
}
