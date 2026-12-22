import 'dart:ui' show CheckedState;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relic/che_do_tra_loi.dart';
import 'package:relic/ngon_ngu.dart';

CheDo gia({String chon = 'binh_thuong', bool cao = true, bool manh = true, int suyNghiDa = 0}) => CheDo()
  ..chon = chon
  ..cao = cao
  ..manh = manh
  ..suDung = {'ai': {'da': 8, 'toi_da': 50}, 'suy_nghi': {'da': suyNghiDa, 'toi_da': 5}};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
      (c) async => c.method == 'read' && (c.arguments as Map)['key'] == 'relic_ma' ? 'khoa-thu-1234567890' : null);
  for (final k in ['home_widget', 'plugins.flutter.io/url_launcher', 'flutter_blue_plus/methods', 'dexterous.com/flutter/local_notifications']) {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(MethodChannel(k), (_) async => null);
  }
  tearDown(() => ngonNgu.value = 'vi');

  test('Mặc định Bình thường; dòng dưới ô nói mức này để làm gì và còn bao nhiêu lượt', () {
    final c = gia();
    expect(c.dung, 'binh_thuong');
    expect(c.header, 'binh-thuong');
    expect(c.dong, 'Bình thường · Hợp hầu hết câu hỏi · còn 42/50 tuần này');
    c.chon = 'suy_nghi';
    expect(c.dong, 'Suy nghĩ kỹ · Chậm hơn, để viết, phân tích, so sánh · còn 5/5 tuần này');
    expect(c.header, 'suy-nghi');
  });

  test('Hết lượt: Suy nghĩ kỹ không chọn được, tự về Bình thường, nói khi nào có lại', () {
    final c = gia(chon: 'suy_nghi', suyNghiDa: 5);
    expect(c.duocChon('suy_nghi'), isFalse);
    expect(c.dung, 'binh_thuong');
    expect(c.dong, 'Đã dùng hết 5 lần Suy nghĩ kỹ tuần này, có lại 15h Chủ nhật. Đang dùng Bình thường.');
  });

  test('Tạm nghỉ: vẫn chọn Suy nghĩ kỹ, dòng dưới nói thật mức nào trả lời và không trừ lượt', () {
    final c = gia(chon: 'suy_nghi', manh: false);
    expect(c.dung, 'suy_nghi');
    expect(c.dong, 'Suy nghĩ kỹ đang tạm nghỉ. Câu này Relic trả lời bằng Nhanh, không trừ lượt Suy nghĩ kỹ.');
    c.chon = 'binh_thuong';
    expect(c.dong, 'Bình thường đang tạm nghỉ. Câu này Relic trả lời bằng Nhanh.');
    ngonNgu.value = 'en';
    expect(c.dong, 'Standard is resting right now. Relic answers this one with Fast.');
  });

  test('Gói không có chế độ cao: chỉ Nhanh chọn được', () {
    final c = gia(cao: false, chon: 'suy_nghi');
    expect(c.dung, 'nhanh');
    expect(c.duocChon('binh_thuong'), isFalse);
    expect(c.duocChon('nhanh'), isTrue);
    expect(c.dong, 'Bình thường và Suy nghĩ kỹ có ở gói Pro.');
  });

  test('Nhãn lấy từ bảng của máy chủ khi có; bản tiếng Anh là Think deeper', () {
    final c = gia()..napDuLieu({'che_do_tra_loi': {'luu': 'nhanh', 'ds': {'nhanh': {'ten': 'Nhanh gọn', 'ten_en': 'Quick', 'cau': 'Ngắn.', 'cau_en': 'Short.', 'can_cao': false}}}});
    expect(c.chon, 'nhanh');
    expect(c.ten('nhanh'), 'Nhanh gọn');
    expect(c.ten('suy_nghi'), 'Suy nghĩ kỹ');
    ngonNgu.value = 'en';
    expect(c.ten('suy_nghi'), 'Think deeper');
    expect(c.ten('binh_thuong'), 'Standard');
  });


  testWidgets('Ba nấc là một nhóm chọn một: trình đọc màn hình biết nấc nào đang chọn', (t) async {
    final h = t.ensureSemantics();
    final cd = gia(chon: 'suy_nghi');
    await t.pumpWidget(MaterialApp(home: Scaffold(body: ChonCheDo(cd: cd, doi: (_) {}))));
    for (final (m, chon) in [('Nhanh', false), ('Bình thường', false), ('Suy nghĩ kỹ', true)]) {
      final n = t.getSemantics(find.text(m));
      final f = n.getSemanticsData().flagsCollection;
      expect(f.isInMutuallyExclusiveGroup, isTrue, reason: m);
      expect(f.isChecked, chon ? CheckedState.isTrue : CheckedState.isFalse, reason: m);
    }
    h.dispose();
  });
}
