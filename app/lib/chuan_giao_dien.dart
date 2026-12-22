import 'package:flutter/animation.dart';
import 'package:flutter/painting.dart';

class ChuanMau {
  static const thuongHieu = Color(0xFF003D33);
  static const listen = Color(0xFF3B6BFF);
  static const action = Color(0xFFFF8A1F);
  static const led = Color(0xFF2BD46B);
  static const quaHan = Color(0xFFD92D20);
  static const sapToi = Color(0xFFB98900);
}

class ChuanBoGoc {
  static const nho = 10.0;
  static const vua = 12.0;
  static const the = 16.0;
  static const tron = 999.0;
}

class ChuanChuyenDong {
  static const nhanh = Duration(milliseconds: 150);
  static const vua = Duration(milliseconds: 220);
  static const cong = Cubic(0.2, 0.8, 0.2, 1);
}

const vienHoi = LinearGradient(colors: [ChuanMau.listen, ChuanMau.action]);

class ChuanChu {
  static const khauHieu = 'Touch. Talk. Done.';
  static const khauHieuVi = 'Chạm. Nói. Xong.';
  static const moTa = 'Thẻ ghi âm biến lời nói thành việc.';
}
