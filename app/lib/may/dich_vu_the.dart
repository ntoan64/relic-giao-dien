import 'dart:async';
import 'package:flutter/foundation.dart';

enum TrangThaiThe { chuaGhep, dangKetNoi, daKetNoi, matKetNoi }

String chuPin(int pin) => pin > 100 ? 'Đang sạc' : '$pin%';

String _hai(int n) => n.toString().padLeft(2, '0');
String _khoa(DateTime t) => '${t.year}-${_hai(t.month)}-${_hai(t.day)} ${_hai(t.hour)}:${_hai(t.minute)}:${_hai(t.second)}';

class LenhCho {
  const LenhCho(this.ten, this.am, this.kieu, this.giay, this.lucGhi);
  final String ten, kieu;
  final Uint8List am;
  final int? giay;
  final DateTime? lucGhi;
}

class GhiChuMoc {
  const GhiChuMoc(this.giay, this.chu, this.loai);
  final int giay;
  final String chu, loai;
}

class DemMoc {
  DateTime? _batDau;
  final ghiChu = <GhiChuMoc>[];

  bool get dangGhi => _batDau != null;
  int get giay => _batDau == null ? 0 : DateTime.now().difference(_batDau!).inSeconds;

  GhiChuMoc? go(String chu, String loai) {
    final c = chu.trim();
    if (!dangGhi || c.isEmpty) return null;
    final g = GhiChuMoc(giay, c, loai);
    ghiChu.add(g);
    return g;
  }
}

class DichVuThe extends ChangeNotifier {
  DichVuThe({this.tre = const Duration(milliseconds: 700)});
  static final i = DichVuThe();

  final Duration tre;

  TrangThaiThe trangThai = TrangThaiThe.chuaGhep;
  String? id, ten, dang, loi;
  int? pin;
  int soBanGhiMoi = 0;
  (int, int)? tienDo;
  Map<String, String> fileTrenThe = const {};
  bool lenhTucThi = false;
  final lenhCho = <LenhCho>[];
  bool theBiTuChoi = false, canGhepLai = false;
  final demMoc = DemMoc();
  Timer? _dongHo;

  bool get daKetNoi => trangThai == TrangThaiThe.daKetNoi;
  bool get dangGiu => false;

  Future<void> ghep(String id, String ten) async {
    this.id = id;
    this.ten = ten;
    loi = null;
    trangThai = TrangThaiThe.dangKetNoi;
    dang = 'Đang kết nối $ten…';
    notifyListeners();
    await Future.delayed(tre);
    final bayGio = DateTime.now();
    final lucLenh = bayGio.subtract(const Duration(hours: 2));
    final tenLenh = _khoa(lucLenh);
    trangThai = TrangThaiThe.daKetNoi;
    pin = 87;
    fileTrenThe = {
      _khoa(bayGio.subtract(const Duration(days: 1, hours: 3))): 'the',
      _khoa(bayGio.subtract(const Duration(hours: 5))): 'the',
      tenLenh: 'the',
    };
    lenhCho.clear();
    _lenhMau = LenhCho(tenLenh, Uint8List(0), 'audio/wav', 8, lucLenh);
    soBanGhiMoi = fileTrenThe.length;
    dang = null;
    notifyListeners();
  }

  LenhCho? _lenhMau;

  void noiLai() {
    if (id != null) unawaited(ghep(id!, ten ?? 'Relic Card'));
  }

  Future<void> datLenhTucThi(bool bat) async {
    lenhTucThi = bat;
    notifyListeners();
  }

  void go(String chu, String loai) {
    if (demMoc.go(chu, loai) != null) notifyListeners();
  }

  void bamGhi() {
    if (!daKetNoi || demMoc.dangGhi) return;
    demMoc._batDau = DateTime.now();
    _dongHo = Timer.periodic(const Duration(seconds: 1), (_) => notifyListeners());
    notifyListeners();
  }

  void bamLuu() {
    if (!demMoc.dangGhi) return;
    _dongHo?.cancel();
    fileTrenThe = {...fileTrenThe, _khoa(demMoc._batDau!): 'the'};
    demMoc._batDau = null;
    demMoc.ghiChu.clear();
    soBanGhiMoi++;
    notifyListeners();
  }

  Future<({int ghi, int lenh, int cho})?> layBanGhi() async {
    if (!daKetNoi || dang != null) return null;
    dang = 'Đang xem thẻ có bản ghi mới không…';
    notifyListeners();
    await Future.delayed(tre);
    final moi = [for (final e in fileTrenThe.entries) if (e.value == 'the') e.key];
    var ghi = 0, cho = 0;
    for (var n = 0; n < moi.length; n++) {
      final k = moi[n];
      tienDo = (n, moi.length);
      fileTrenThe = {...fileTrenThe, k: 'dang'};
      notifyListeners();
      await Future.delayed(tre);
      final l = _lenhMau;
      if (l != null && l.ten == k) {
        lenhCho.add(l);
        _lenhMau = null;
        cho++;
      } else {
        ghi++;
      }
      fileTrenThe = {...fileTrenThe, k: l != null && l.ten == k ? 'cho' : 'da'};
    }
    if (moi.isNotEmpty) {
      tienDo = (moi.length, moi.length);
      unawaited(Future.delayed(tre * 4, () {
        tienDo = null;
        notifyListeners();
      }));
    }
    soBanGhiMoi = 0;
    dang = null;
    notifyListeners();
    return (ghi: ghi, lenh: 0, cho: cho);
  }

  Future<void> guiLenhCho(LenhCho l) async {
    dang = 'Relic đang làm theo lệnh của bạn…';
    notifyListeners();
    await Future.delayed(tre);
    lenhCho.remove(l);
    fileTrenThe = {...fileTrenThe, l.ten: 'da'};
    dang = null;
    notifyListeners();
  }

  Future<void> boLenhCho(LenhCho l) async {
    lenhCho.remove(l);
    fileTrenThe = {...fileTrenThe}..remove(l.ten);
    notifyListeners();
  }

  Future<void> ngat({bool quen = false}) async {
    _dongHo?.cancel();
    demMoc._batDau = null;
    demMoc.ghiChu.clear();
    trangThai = quen ? TrangThaiThe.chuaGhep : TrangThaiThe.matKetNoi;
    if (quen) id = ten = null;
    pin = null;
    dang = loi = null;
    soBanGhiMoi = 0;
    tienDo = null;
    fileTrenThe = const {};
    lenhCho.clear();
    _lenhMau = null;
    notifyListeners();
  }
}
