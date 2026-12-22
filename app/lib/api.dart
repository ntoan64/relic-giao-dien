import 'mau_du_lieu.dart';
import 'ngon_ngu.dart' show laAnh, tr, ngonNgu, datNgonNgu;
import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'url_am.dart' if (dart.library.js_interop) 'url_am_web.dart';
import 'package:flutter/foundation.dart' show ValueNotifier;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;
import 'widget_relic.dart';
import 'don_may.dart';

final lamMoiAction = ValueNotifier<int>(0);
const diaChiRelic = 'https://example.invalid';

class LoiRelic implements Exception {
  LoiRelic(this.chu, {this.du});
  final String chu;
  final Map? du;
  @override
  String toString() => chu;
}

class TinRelic {
  TinRelic(this.chu, {this.am, this.nhacMoi, this.them});
  final String chu;
  final String? am;
  final int? nhacMoi;
  final Map? them;
}

typedef KetQuaLenh = ({List<TinRelic> tin, String trangThai, bool daLam, int? id, bool hoanTac});

class ApiRelic {
  ApiRelic._();
  static Future<void> Function()? khiDangXuat;
  static void Function()? khiHetPhien;
  static int dangSoan = 0;
  static void Function()? khiDangNhapLai;
  static final ApiRelic i = ApiRelic._();
  final _kho = const FlutterSecureStorage();
  Future<bool> coCo(String k) async => (await _kho.read(key: 'relic_co_$k').catchError((_) => null)) == '1';
  Future<void> datCo(String k) => _kho.write(key: 'relic_co_$k', value: '1').catchError((_) {});
  Future<void> xoaCo(String k) => _kho.delete(key: 'relic_co_$k').catchError((_) {});
  Future<int> docSo(String k) async => int.tryParse(await _kho.read(key: 'relic_so_$k').catchError((_) => null) ?? '') ?? 0;
  Future<void> ghiSo(String k, int v) => _kho.write(key: 'relic_so_$k', value: '$v').catchError((_) {});
  Future<String?> docChu(String k) async => await _kho.read(key: k).catchError((_) => null);
  Future<void> ghiChu(String k, String v) => _kho.write(key: k, value: v).catchError((_) {});
  Future<Map> dichCau(Uint8List wav, {String ban = '', List<String> truoc = const []}) => _goi<Map>(() => http.post(Uri.parse('$diaChiRelic/api/dich/cau'),
      headers: {..._dau, 'Content-Type': 'audio/wav', 'X-Toi': laAnh ? 'en' : 'vi', 'X-Ban': ban, 'X-Truoc': Uri.encodeComponent(jsonEncode(truoc))}, body: wav));
  String? _ma;

  bool get xemThu => true;
  bool get daVao => _ma != null || xemThu;
  Future<void> napPhien() async { _ma = await _kho.read(key: 'relic_ma'); _quenTongQuan(); }
  Future<void> dangXuat() async {
    try { await khiDangXuat?.call(); } catch (_) {}
    _ma = null;
    _quenTongQuan();
    await _kho.delete(key: 'relic_ma').catchError((_) {});
    await donMayKhiDangXuat();
  }

  Map<String, String> get _dau => {'X-Khoa': ?_ma};

  dynamic _doc(http.Response r) {
    dynamic d;
    try { d = jsonDecode(utf8.decode(r.bodyBytes)); } catch (_) {}
    if (r.statusCode == 401 && _ma != null) { unawaited(dangXuat().whenComplete(() { if (dangSoan == 0) khiHetPhien?.call(); })); throw LoiRelic('Phiên đăng nhập đã hết, bạn đăng nhập lại nha.', du: const {'het_phien': true}); }
    if (r.statusCode >= 400) throw LoiRelic(d is Map && d['loi'] is String ? d['loi'] : 'Máy chủ đang bận, thử lại sau nha.', du: d is Map ? d : null);
    return d;
  }

  static const chuXemThu = 'Bản xem thử. Kích hoạt thẻ để dùng.';
  static Duration hanDoc = const Duration(seconds: 25);
  Future<T> _goi<T>(Future<http.Response> Function() f) async {
    if (xemThu) throw LoiRelic(tr(chuXemThu));
    try {
      return _doc(await f().timeout(const Duration(seconds: 90))) as T;
    } on LoiRelic {
      rethrow;
    } catch (_) {
      throw LoiRelic('Không kết nối được. Kiểm tra mạng rồi thử lại nha.');
    }
  }

  Future<Map> vao(String email, String matKhau, {String maMay = '', bool dongY = false, String? matKhauLai}) =>
      _vaoTho('vao', {'email': email.trim(), 'mat_khau': matKhau, if (maMay.trim().isNotEmpty) 'ma_may': maMay.trim(), if (dongY) 'dong_y': true, 'mat_khau_lai': ?matKhauLai});

  Future<void> quenMatKhau(String email) => _goi<Map>(() => http.post(Uri.parse('$diaChiRelic/api/tk/quen-mk'),
      headers: {'Content-Type': 'application/json'}, body: jsonEncode({'email': email.trim()})));

  Future<String> _googleId() async {
    final ch = await _goi<Map>(() => http.get(Uri.parse('$diaChiRelic/api/tk/cau-hinh')));
    final webId = ch['google_client_id'];
    if (webId is! String || webId.isEmpty) throw LoiRelic('Relic chưa bật đăng nhập Google.');
    return webId;
  }

  Future<String?> appleId() async {
    try {
      final a = (await _goi<Map>(() => http.get(Uri.parse('$diaChiRelic/api/tk/cau-hinh'))))['apple_client_id'];
      return a is String && a.isNotEmpty ? a : null;
    } catch (_) {
      return null;
    }
  }
  Future<Map> batDauApple({bool lienKet = false}) => lienKet ? _guiJson('/api/tk/apple/bat-dau', {'app': true, 'lien_ket': true, 'ngon_ngu': laAnh ? 'en' : 'vi'}) : _vaoTho('apple/bat-dau', {'app': true});
  Future<Map> choApple(String phien) => _vaoTho('apple/cho', {'phien': phien});
  Future<Map> vaoAppleVe(String ve, {String maMay = '', bool dongY = false}) =>
      _vaoTho('apple', {'ve': ve, if (maMay.trim().isNotEmpty) 'ma_may': maMay.trim(), if (dongY) 'dong_y': true});
  Future<bool> guiLinkMatKhau() async { await _ghiThu(); return (await _guiJson('/api/tk/dat-mk-gui', {'ngon_ngu': laAnh ? 'en' : 'vi'}))['email_an'] == true; }
  Future<void> goCachVao(String cach) async { await _ghiThu(); await _guiJson('/api/tk/go', {'cach': cach, 'ngon_ngu': laAnh ? 'en' : 'vi'}); }
  Future<void> ganGoogle(String token) async { await _ghiThu(); await _guiJson('/api/tk/google', {'credential': token, 'lien_ket': true, 'ngon_ngu': laAnh ? 'en' : 'vi'}); }

  Future<void> batGoogleWeb() async => GoogleSignIn.instance.initialize(clientId: await _googleId());

  Future<Map> vaoGoogleTho(String token, {String maMay = '', bool dongY = false}) =>
      _vaoTho('google', {'credential': token, if (maMay.trim().isNotEmpty) 'ma_may': maMay.trim(), if (dongY) 'dong_y': true});

  Future<String> layTokenGoogle() async {
    final webId = await _googleId();
    final g = GoogleSignIn.instance;
    try {
      await g.initialize(serverClientId: webId);
      final tk = await g.authenticate();
      final token = tk.authentication.idToken;
      if (token == null) throw LoiRelic('Chưa vào được bằng Google. Thử lại hoặc dùng email.');
      return token;
    } on GoogleSignInException {
      throw LoiRelic('Chưa vào được bằng Google. Thử lại hoặc dùng email.');
    }
  }

  Future<Map> _vaoTho(String duong, Map body) async {
    if (xemThu) throw LoiRelic(tr(chuXemThu));
    http.Response r;
    try {
      r = await http.post(Uri.parse('$diaChiRelic/api/tk/$duong'), headers: {'Content-Type': 'application/json'},
          body: jsonEncode({...body, 'ngon_ngu': laAnh ? 'en' : 'vi'})).timeout(const Duration(seconds: 90));
    } catch (_) {
      throw LoiRelic('Chưa gửi được. Kiểm tra mạng rồi bấm lại.');
    }
    var d = <String, dynamic>{};
    try { final x = jsonDecode(utf8.decode(r.bodyBytes)); if (x is Map) d = Map<String, dynamic>.from(x); } catch (_) {}
    if (r.statusCode >= 500 && d['loi'] == null) d['loi'] = 'Relic đang bận. Thử lại sau ít phút.';
    final ma = d['ma'];
    if (ma is String && ma.isNotEmpty) {
      await choDonXong();
      await donPhanConLai();
      _ma = ma;
      _quenTongQuan();
      await _kho.write(key: 'relic_ma', value: ma);
    }
    return d;
  }

  Future<void> anBatDau() async {
    await datCo('an_bat_dau');
    if (xemThu) return;
    try { await _guiJson('/api/bat-dau', {'an': true}); } catch (_) {}
  }

  static List<TinRelic> docTin(dynamic ds) {
    final ra = <TinRelic>[];
    for (final t in (ds is List ? ds : const []).whereType<Map>()) {
      final chu = t['chu'], am = t['am'];
      final them = {for (final k in const ['qr', 'venmo', 'tim_dia_diem', 'tk_nhan_moi', 'bat_tien_ich', 'mua_them', 'nhe', 'lua_chon', 'cau_goc', 'thu_lai']) if (t[k] != null) k: t[k]};
      if (chu is String && chu.trim().isNotEmpty) ra.add(TinRelic(chu, nhacMoi: t['nhac_moi'] is num ? (t['nhac_moi'] as num).toInt() : null, them: them.isEmpty ? null : them));
      if (am is String && am.isNotEmpty && ra.isNotEmpty && ra.last.am == null) ra.last = TinRelic(ra.last.chu, am: am, nhacMoi: ra.last.nhacMoi, them: ra.last.them);
    }
    return ra;
  }

  static final _laHoi = RegExp(r'[?？]\s*$|^(?:ai|gì|sao|vì sao|tại sao|bao nhiêu|khi nào|ở đâu|mấy|buổi|tuần|tháng|hôm|what|who|when|where|why|how|which|did|does|do|is|are|was)(?![\p{L}])', caseSensitive: false, unicode: true);
  static final _laLenh = RegExp(r'(?<![\p{L}])(?:nhắc|remind|reminder|ghi việc|thêm việc|việc cần làm|task:|to-?do)(?![\p{L}])', caseSensitive: false, unicode: true);
  static Map traLoiXemThu(String chu) => {'tin': [{'chu': !_laLenh.hasMatch(chu.trim()) && _laHoi.hasMatch(chu.trim())
      ? _m('Buổi họp kế hoạch ra mắt chốt ngày ra mắt bản thử và giữ nguyên ngân sách quảng cáo. Nhà cung cấp hứa gửi báo giá thiết bị [#1@0:10]. Còn mở: giá bán máy, anh Hùng muốn 2,99 triệu, chị Lan muốn 2,79 triệu.',
          'The launch planning meeting set the pilot launch date and kept the ad budget unchanged. The supplier promised the equipment quote [#1@0:10]. Still open: the device price, Hung wants 2.99M and Lan wants 2.79M.')
      : _m('Bản mẫu nên Relic chưa làm thật. Có thẻ thì câu này thành việc có nhắc.', "This is the demo, so Relic didn't really do it. With a card, this becomes a task with a reminder.")}]};

  final Map<int, String> tenBanGhi = {};
  Future<Map> tienDo(String ma) async => xemThu ? const {} : _goi<Map>(() => http.get(Uri.parse('$diaChiRelic/api/tien-do?ma=$ma'), headers: _dau));

  Future<Map> nhanDu(String chu, {String cheDo = 'tu-dong', int? nhap, int? hoiThoai, String? maGui}) async => xemThu ? traLoiXemThu(chu) :
      _goi<Map>(() => http.post(Uri.parse('$diaChiRelic/api/noi'), headers: {..._dau, 'Content-Type': 'application/json', 'X-Che-Do': cheDo, 'X-Luu-Hoi-Thoai': '1',
          if (hoiThoai != null) 'X-Hoi-Thoai': '$hoiThoai', if (nhap != null) 'X-Nhap': '$nhap', 'X-Ma-Gui': ?maGui}, body: jsonEncode({'chu': chu, if (nhap == null) 'luu_cau': true})));

  Future<List<Map>> dsHoiThoai() async => xemThu ? const [] : _dsMap((await _goi<Map>(() => http.get(Uri.parse('$diaChiRelic/api/hoi-thoai'), headers: _dau)))['ds']);
  Future<Map> moHoiThoai(int id) => _goi<Map>(() => http.get(Uri.parse('$diaChiRelic/api/hoi-thoai/$id'), headers: _dau));

  static String maNgauNhien() {
    final r = Random.secure();
    return List.generate(16, (_) => r.nextInt(256).toRadixString(16).padLeft(2, '0')).join();
  }

  Future<KetQuaLenh> action(Uint8List am, String maLenh, {String kieu = 'audio/mp4', String nguon = 'app', DateTime? lucGhi, String? maMay}) async {
    if (xemThu) return (tin: [TinRelic('Bản xem thử: Relic không gửi lệnh lên máy chủ.')], trangThai: 'SUCCEEDED', daLam: true, id: null, hoanTac: false);
    final d = await _goi<Map>(() => http.post(Uri.parse('$diaChiRelic/api/tac-vu'),
        headers: {..._dau, 'Content-Type': kieu, 'X-Command-Id': maLenh, 'X-Nguon': nguon, 'X-Ma-May': ?maMay,
          if (lucGhi != null) 'X-Luc-Ghi': '${lucGhi.millisecondsSinceEpoch}'}, body: am));
    final tv = d['tac_vu'] is Map ? d['tac_vu'] as Map : const {};
    return (tin: docTin(tv['tin']), trangThai: '${tv['trang_thai'] ?? ''}', daLam: tv['da_lam'] != false,
        id: tv['id'] is num ? (tv['id'] as num).toInt() : null, hoanTac: tv['hoan_tac'] == true);
  }

  Future<void> datLapNhac(int id, String lap) async {
    await _ghiThu();
    await _goi<Map>(() => http.post(Uri.parse('$diaChiRelic/api/nhac/$id/lap'), headers: {..._dau, 'Content-Type': 'application/json'}, body: jsonEncode({'lap': lap})));
  }

  Future<String> tinNhom(int id, [String link = '']) async {
    final d = await _goi<Map>(() => http.get(Uri.parse('$diaChiRelic/api/ban-ghi/$id/tin-nhom').replace(queryParameters: {if (link.isNotEmpty) 'link': link}), headers: _dau));
    return '${d['chu'] ?? ''}';
  }

  Future<List<Map>> soanTinSauHop(int id) async {
    await _ghiThu();
    final d = await _goi<Map>(() => http.post(Uri.parse('$diaChiRelic/api/ban-ghi/$id/soan-tin'), headers: _dau));
    return (d['tin'] is List ? d['tin'] as List : const []).whereType<Map>().toList();
  }

  Future<String> hoanTac(int id) async {
    if (xemThu) return 'Bản xem thử: không có gì để hoàn tác.';
    final d = await _goi<Map>(() => http.post(Uri.parse('$diaChiRelic/api/tac-vu/$id/hoan-tac'), headers: _dau));
    return '${d['chu'] ?? 'Đã hoàn tác.'}';
  }

  Future<Map>? _tqChay;
  Future<Map>? _tqSom;

  Future<Map> tongQuan() {
    if (xemThu) return Future.value(_mau());
    final san = _tqSom ?? _tqChay;
    if (san != null) return san;
    final f = _layTongQuan(_ma);
    _tqChay = f;
    f.whenComplete(() { if (identical(_tqChay, f)) _tqChay = null; }).ignore();
    return f;
  }

  void layTruocTongQuan() {
    if (xemThu || _ma == null) return;
    _tqSom = tongQuan()..ignore();
  }

  void boTongQuanSom() => _tqSom = null;

  int doiPhien = 0;

  void _quenTongQuan() { _tqChay = null; _tqSom = null; doiPhien++; }

  Future<Map> _layTongQuan(String? ma) async {
    final d = await _goi<Map>(() => http.get(Uri.parse('$diaChiRelic/api/tong-quan'), headers: {'X-Khoa': ?ma}).timeout(hanDoc));
    if (ma != _ma) throw LoiRelic('Phiên đăng nhập đã hết, bạn đăng nhập lại nha.');
    final nn = d['ai'] is Map ? (d['ai'] as Map)['ngon_ngu'] : null;
    if ((nn == 'vi' || nn == 'en') && nn != ngonNgu.value) datNgonNgu(nn as String);
    for (final b in (d['banGhi'] is List ? d['banGhi'] as List : const [])) {
      if (b is Map && b['id'] is num) tenBanGhi[(b['id'] as num).toInt()] = '${b['tieu_de'] ?? ''}';
    }
    unawaited(capNhatWidget(d));
    return d;
  }

  static String _m(String vi, String en) => laAnh ? en : vi;

  static final _ngayGio = RegExp(r'\d{4}-\d{2}-\d{2} \d{2}:\d{2}(:\d{2})?');
  static Map _mauTheoNgonNgu() {
    final lech = Duration(milliseconds: DateTime.now().toUtc().millisecondsSinceEpoch - mauT0);
    String h(int v) => v.toString().padLeft(2, '0');
    final chu = mauGoc.replaceAllMapped(_ngayGio, (m) {
      final c = m.group(0)!;
      final t = DateTime.utc(int.parse(c.substring(0, 4)), int.parse(c.substring(5, 7)), int.parse(c.substring(8, 10)), int.parse(c.substring(11, 13)), int.parse(c.substring(14, 16))).add(lech);
      return '${t.year}-${h(t.month)}-${h(t.day)} ${h(t.hour)}:${h(t.minute)}${c.length > 16 ? ':00' : ''}';
    });
    return (jsonDecode(chu) as Map)[laAnh ? 'en' : 'vi'] as Map;
  }

  static Map _mau() => _mauTheoNgonNgu()['tq'] as Map;

  Future<void> xongViec(int id) async => xemThu ? null : _goi<dynamic>(() => http.post(Uri.parse('$diaChiRelic/api/loi-hua'),
      headers: {..._dau, 'Content-Type': 'application/json'}, body: jsonEncode({'id': id, 'trang_thai': 'xong'})));

  Future<void> xong(String loai, int id) async => xemThu ? null : _guiJson('/api/xong', {'loai': loai == 'nhac' ? 'nhac' : 'viec', 'id': id});
  Future<void> moLai(String loai, int id) async => xemThu ? null : _guiJson('/api/mo-lai', {'loai': loai == 'nhac' ? 'nhac' : 'viec', 'id': id});
  Future<void> xongNhac(int id) async => xemThu ? null : _goi<dynamic>(() => http.delete(Uri.parse('$diaChiRelic/api/so/nhac/$id'), headers: _dau));

  Future<void> _ghiThu() async { if (xemThu) throw LoiRelic('Bản xem thử chưa lưu được. Đăng nhập để dùng thật nha.'); }

  Future<void> luuSo(String loai, Map du) async {
    await _ghiThu();
    await _goi<Map>(() => http.post(Uri.parse('$diaChiRelic/api/so/$loai'), headers: {..._dau, 'Content-Type': 'application/json'}, body: jsonEncode(du)));
  }

  Future<void> xoaSo(String loai, int id) async {
    await _ghiThu();
    await _goi<Map>(() => http.delete(Uri.parse('$diaChiRelic/api/so/$loai/$id'), headers: _dau));
  }

  Future<void> datNhacTruoc(int phut) => datCaiDatAI({'nhac_truoc': phut});
  Future<void> xongHoiLanDau() => _goi<Map>(() => http.post(Uri.parse('$diaChiRelic/api/hoi-lan-dau'), headers: {..._dau, 'Content-Type': 'application/json'}, body: '{}'));

  Future<void> datCaiDatAI(Map du) async {
    await _ghiThu();
    await _goi<Map>(() => http.post(Uri.parse('$diaChiRelic/api/cai-dat-ai'), headers: {..._dau, 'Content-Type': 'application/json'}, body: jsonEncode(du)));
  }

  Future<void> chonMau(String k) async {
    await _ghiThu();
    await _goi<Map>(() => http.post(Uri.parse('$diaChiRelic/api/cai-dat'), headers: {..._dau, 'Content-Type': 'application/json'}, body: jsonEncode({'mau_tom_tat': k})));
  }

  Future<void> xoaBanGhi(int id, {bool vinhVien = false}) async {
    await _ghiThu();
    await _goi<dynamic>(() => http.delete(Uri.parse('$diaChiRelic/api/ban-ghi/$id${vinhVien ? '?vinh_vien=1' : ''}'), headers: _dau));
  }
  Future<String> hoiBanGhi(int id, String cau, {bool kiemTra = false}) async {
    if (xemThu) return _m('Buổi họp kế hoạch ra mắt chốt ngày ra mắt bản thử và giữ nguyên ngân sách quảng cáo. Nhà cung cấp hứa gửi báo giá thiết bị [#1@0:10].', 'The launch planning meeting set the pilot launch date and kept the ad budget unchanged. The supplier promised the equipment quote [#1@0:10].');
    final d = await _guiJson('/api/ban-ghi/$id/hoi', {'cau': cau, if (kiemTra) 'kiem_tra': true});
    return [ '${d['tra_loi'] ?? d['loi'] ?? ''}', if (d['nhe'] == true) _m('(Trả lời nhanh, ít sâu hơn)', '(Quicker, lighter answer)'), if (d['bao_nhe'] is String) '${d['bao_nhe']}'].join('\n\n');
  }

  Future<void> suaBanGhi(int id, Map du) async { await _ghiThu(); await _guiJson('/api/ban-ghi/$id/sua', du); }
  Future<int> thayTuBanGhi(int id, String tu, String thanh) async { await _ghiThu(); return ((await _guiJson('/api/ban-ghi/$id/thay', {'tu': tu, 'thanh': thanh}))['so_cho'] as num? ?? 0).toInt(); }
  Future<void> tomTatLai(int id) async { await _ghiThu(); await _guiJson('/api/ban-ghi/$id/tom-tat-lai', {}); }
  Future<void> doiThuMuc(int id, String thuMuc) async { await _ghiThu(); await _guiJson('/api/ban-ghi/$id/thu-muc', {'thu_muc': thuMuc}); }
  Future<Map> taoThuMuc(String ten) async { await _ghiThu(); return _guiJson('/api/thu-muc', {'ten': ten}); }
  Future<Map> doiTenThuMuc(int id, String ten) async { await _ghiThu(); return _guiJson('/api/thu-muc/$id', {'ten': ten}); }
  Future<void> xoaThuMuc(int id) async { await _ghiThu(); await _goi<Map>(() => http.delete(Uri.parse('$diaChiRelic/api/thu-muc/$id'), headers: _dau)); }
  Future<void> khoiPhucNhac(int id) async { await _ghiThu(); await _guiJson('/api/thung-rac/nhac/$id/khoi-phuc', {}); }
  Future<void> xoaHanNhac(int id) async { await _ghiThu(); await _goi<Map>(() => http.delete(Uri.parse('$diaChiRelic/api/thung-rac/nhac/$id'), headers: _dau)); }
  Future<void> moLaiViec(int id) async { await _ghiThu(); await _guiJson('/api/loi-hua/mo-lai', {'id': id}); }
  Future<void> khoiPhucBanGhi(int id) async { await _ghiThu(); await _guiJson('/api/ban-ghi/$id/khoi-phuc', {}); }
  Future<Map> boHetViec(int id) async { await _ghiThu(); return _guiJson('/api/ban-ghi/$id/bo-het-viec', {}); }
  Future<void> hoanTacBoHetViec(int id) async { await _ghiThu(); await _guiJson('/api/ban-ghi/$id/bo-het-viec/hoan-tac', {}); }
  Future<String> taoLinkBanGhi(int id) async { await _ghiThu(); return '${(await _guiJson('/api/ban-ghi/$id/link', {}))['link']}'; }
  Future<void> tatLinkBanGhi(int id) async { await _ghiThu(); await _goi<dynamic>(() => http.delete(Uri.parse('$diaChiRelic/api/ban-ghi/$id/link'), headers: _dau)); }
  Future<Uint8List> wordBanGhi(int id) async {
    await _ghiThu();
    final r = await http.get(Uri.parse('$diaChiRelic/api/ban-ghi/$id/word'), headers: _dau);
    if (r.statusCode != 200) throw LoiRelic('Chưa xuất được file Word, thử lại sau nha.');
    return r.bodyBytes;
  }
  Future<String> vietLaiTin(String tin, String kieu, [String yeuCau = '']) async {
    await _ghiThu();
    return '${(await _guiJson('/api/soan-tin/viet-lai', {'tin': tin, 'kieu': kieu, 'yeu_cau': yeuCau}))['chu'] ?? tin}';
  }
  Future<List<Map>> dsTacVu() async => xemThu ? const [] : _dsMap((await _goi<Map>(() => http.get(Uri.parse('$diaChiRelic/api/tac-vu'), headers: _dau)))['ds']);
  Future<Uint8List> pptxBanGhi(int id) async {
    await _ghiThu();
    final r = await http.get(Uri.parse('$diaChiRelic/api/ban-ghi/$id/pptx'), headers: _dau);
    if (r.statusCode != 200) throw LoiRelic('Chưa xuất được file PowerPoint, thử lại sau nha.');
    return r.bodyBytes;
  }
  Future<Map> gioiThieu() async { await _ghiThu(); return _goi<Map>(() => http.get(Uri.parse('$diaChiRelic/api/gioi-thieu'), headers: _dau)); }
  Future<List<Map>> dsGopY() async => xemThu ? const [] : _dsMap((await _goi<Map>(() => http.get(Uri.parse('$diaChiRelic/api/gop-y'), headers: _dau)))['ds']);
  Future<void> guiGopY(String loai, String noiDung) async { await _ghiThu(); await _guiJson('/api/gop-y', {'loai': loai, 'noi_dung': noiDung}); }
  Future<Map> nhatKy() async => xemThu ? {'ngay': 90, 'ds': () {
        String l(int ngay, String gio) { final t = DateTime.now().subtract(Duration(days: ngay)); return '${t.year}-${t.month.toString().padLeft(2, '0')}-${t.day.toString().padLeft(2, '0')} $gio'; }
        return [
          {'luc': l(0, '08:12'), 'loai': 'dang_nhap', 'chi_tiet': 'xem-thu@example.com'},
          {'luc': l(0, '07:40'), 'loai': 'ai_doc', 'chi_tiet': 'Claude: tim_ban_ghi'},
          {'luc': l(1, '21:05'), 'loai': 'ai_noi', 'chi_tiet': 'AI'},
          {'luc': l(1, '09:30'), 'loai': 'lich_link', 'chi_tiet': _m('Lịch Google', 'Google Calendar')},
          {'luc': l(3, '15:06'), 'loai': 'ghep_may', 'chi_tiet': 'RELIC-THE-01'},
          {'luc': l(3, '15:00'), 'loai': 'kich_hoat', 'chi_tiet': _m('Máy Relic, gói Pro', 'Relic device, Pro plan')},
        ];
      }()} : _goi<Map>(() => http.get(Uri.parse('$diaChiRelic/api/nhat-ky'), headers: _dau));
  Future<void> datNhatKy(int ngay) async { await _ghiThu(); await _guiJson('/api/nhat-ky', {'ngay': ngay}); }
  Future<Map> doiMatKhau(String cu, String moi, {bool tatKetNoi = true}) async { await _ghiThu(); return _guiJson('/api/tk/doi-mk', {'mat_khau': cu, 'mat_khau_moi': moi, 'tat_ket_noi': tatKetNoi}); }
  Future<List<Map>> ketNoiKhac() async => xemThu ? const [] : _dsMap((await _guiJson('/api/tk/ket-noi', {}))['ds']);
  Future<void> dangXuatHet() async { await _ghiThu(); await _guiJson('/api/tk/dang-xuat-het', {}); }
  Future<void> xoaTaiKhoan(String matKhau) async { await _ghiThu(); await _guiJson('/api/tk/xoa-tk', {'mat_khau': matKhau}); }
  Future<List<Map>> xoaTuDien(String sai) async { await _ghiThu(); return _dsMap((await _guiJson('/api/tu-dien/xoa', {'sai': sai}))['tuDien']); }
  Future<void> guiLaiXacNhan() async { await _ghiThu(); await _guiJson('/api/xac-nhan-lai', {}); }
  Future<void> datKenhNhac({bool? email, bool? xongBanGhi}) async { await _ghiThu(); await _guiJson('/api/kenh-nhac', {'email': ?email, 'xong_ban_ghi': ?xongBanGhi}); }
  Future<String> hoiHuongDan(String cau, List<Map<String, String>> lichSu) async {
    final d = await _goi<Map>(() => http.post(Uri.parse('$diaChiRelic/api/huong-dan'), headers: {..._dau, 'Content-Type': 'application/json'}, body: jsonEncode({'cau': cau, 'lich_su': lichSu.take(8).toList()})));
    return '${d['tra_loi'] ?? d['loi'] ?? 'Relic chưa trả lời được, bạn thử lại nha.'}';
  }

  Future<String> linkLich() async {
    await _ghiThu();
    final d = await _goi<Map>(() => http.post(Uri.parse('$diaChiRelic/api/lich-google'), headers: {..._dau, 'Content-Type': 'application/json'}, body: '{}'));
    return '${d['link']}';
  }

  Future<Map?> tkNhan() async {
    if (xemThu) return null;
    final d = await _goi<Map>(() => http.get(Uri.parse('$diaChiRelic/api/tk-nhan'), headers: _dau));
    return d['tk'] is Map ? d['tk'] as Map : null;
  }

  Future<Map?> luuTkNhan(Map du) async {
    await _ghiThu();
    final d = await _guiJson('/api/tk-nhan', du);
    return d['tk'] is Map ? d['tk'] as Map : null;
  }

  Future<Map> timDiaDiem(Map du) => _guiJson('/api/dia-diem', du);
  Future<Map> maQR(Map du) => _guiJson('/api/ma-qr', du);
  Future<Map> tienIch(String ten, bool bat) => _guiJson('/api/tien-ich', {'ten': ten, 'bat': bat});

  Future<Map> _guiJson(String duong, Map du) => _goi<Map>(() => http.post(Uri.parse('$diaChiRelic$duong'), headers: {..._dau, 'Content-Type': 'application/json'}, body: jsonEncode(du)));

  Future<List<Map>> dsNhom() async {
    if (xemThu) return [{'id': 1, 'ten': _m('Nhóm vận hành', 'Operations team'), 'la_chu': true, 'thanh_vien': [{'ten': _m('Bạn', 'You'), 'la_ban': true}, {'ten': _m('Nhà cung cấp', 'Supplier')}], 'ban_ghi': []}];
    final d = await _goi<Map>(() => http.get(Uri.parse('$diaChiRelic/api/nhom'), headers: _dau));
    cauThuAI = '${d['cau_thu'] ?? ''}';
    return d['ds'] is List ? [for (final x in d['ds'] as List) if (x is Map) x] : const [];
  }
  String cauThuAI = '';
  List<Map> daNgatAI = const [];
  Future<Map> thuTruoc(int id, String mucTieu, List<Map<String, String>> luot, {bool nhanXet = false}) async {
    if (xemThu) {
      return nhanXet
          ? {'nhan_xet': {'lam_tot': [_m('Bạn nói rõ mục tiêu ngay từ đầu.', 'You stated your goal clearly from the start.')], 'con_thieu': [{'y': _m('Chưa hỏi ngày gửi báo giá.', 'You did not ask when the quote will arrive.'), 'trich': _m('Thứ 6 anh gửi báo giá thiết bị cho em.', "I'll send you the equipment quote on Friday.")}], 'goi_y': _m('Hỏi thẳng: "Thứ 6 em nhận được báo giá chứ anh?"', 'Ask directly: "Will I have the quote by Friday?"')}}
          : {'noi': _m('Bản xem thử: đối phương sẽ hỏi lại điều kiện của bạn ở đây. Đăng nhập để tập với bản ghi thật.', 'Demo: the other side would push back on your terms here. Sign in to rehearse with a real recording.')};
    }
    return _guiJson('/api/ban-ghi/$id/thu-truoc', {'muc_tieu': mucTieu.trim(), 'luot': luot, if (nhanXet) 'nhan_xet': true});
  }

  Future<void> taoNhom(String ten) async { await _ghiThu(); await _guiJson('/api/nhom', {'ten': ten.trim()}); }
  Future<Map> moiNhom(int id, String email) async { await _ghiThu(); return _guiJson('/api/nhom/$id/moi', {'email': email.trim()}); }
  Future<void> roiNhom(int id) async { await _ghiThu(); await _guiJson('/api/nhom/$id/roi', {}); }
  Future<Map> vaoNhom(String ma) async { await _ghiThu(); return _guiJson('/api/nhom/vao', {'ma': ma}); }
  Future<void> chiaSeBanGhi(int id, int? nhomId) async { await _ghiThu(); await _guiJson('/api/ban-ghi/$id/chia-se', {'nhom_id': nhomId}); }

  Future<List<Map>> dsMaAI() async {
    if (xemThu) return const [];
    final d = await _goi<Map>(() => http.get(Uri.parse('$diaChiRelic/api/ma-ai'), headers: _dau));
    if ('${d['cau_thu'] ?? ''}'.isNotEmpty) cauThuAI = '${d['cau_thu']}';
    daNgatAI = d['da_ngat'] is List ? [for (final x in d['da_ngat'] as List) if (x is Map) x] : const [];
    return d['ds'] is List ? [for (final x in d['ds'] as List) if (x is Map) x] : const [];
  }

  Future<Map> triNho() async => xemThu
      ? {'ho_so': [_m('Làm việc ở văn phòng, hay họp với nhà cung cấp', 'Works in an office, often meets suppliers')], 'su_kien': const [], 'nguoi_quen': [{'ten': _m('Nhà cung cấp', 'Supplier'), 'cach_goi': 'anh', 'vai_tro': _m('nhà cung cấp', 'supplier'), 'lan': 3}], 'bai_hoc': const []}
      : await _goi<Map>(() => http.get(Uri.parse('$diaChiRelic/api/tri-nho'), headers: _dau));

  Future<void> xoaTriNho({String? hoSo, int? suKien, bool tatCa = false}) async { await _ghiThu(); await _guiJson('/api/tri-nho/xoa', {'ho_so': ?hoSo, 'su_kien': ?suKien, if (tatCa) 'tat_ca': true}); }

  Future<void> xoaBaiHoc([String? id]) async { await _ghiThu(); await _guiJson('/api/bai-hoc/xoa', {'id': ?id}); }

  String get diaChiDangNhapAI => '$diaChiRelic/mcp';
  Future<bool> quyenAIChiDoc() async {
    if (xemThu) return true;
    return (await _goi<Map>(() => http.get(Uri.parse('$diaChiRelic/api/ai/quyen-mac-dinh'), headers: _dau)))['quyen'] != 'de_xuat';
  }
  Future<void> datQuyenAIChiDoc(bool chiDoc) async {
    if (xemThu) return;
    await _guiJson('/api/ai/quyen-mac-dinh', {'quyen': chiDoc ? 'doc' : 'de_xuat'});
  }
  Future<String> taoMaAI(String ten, {bool chiDoc = false}) async {
    await _ghiThu();
    final d = await _guiJson('/api/ma-ai', {'ten': ten, 'quyen': chiDoc ? 'doc' : 'de_xuat'});
    if (d['link'] is! String) throw LoiRelic('Chưa tạo được link, thử lại sau nha.');
    return d['link'] as String;
  }

  Future<void> khoaMaAI(int id) async { await _ghiThu(); await _guiJson('/api/ma-ai/khoa', {'id': id}); }

  Future<Uint8List> xuatExcel(String loai) async {
    await _ghiThu();
    try {
      final r = await http.get(Uri.parse('$diaChiRelic/api/xuat/excel?loai=$loai'), headers: _dau).timeout(const Duration(seconds: 60));
      if (r.statusCode != 200) throw LoiRelic('Chưa xuất được file Excel, thử lại sau nha.');
      return r.bodyBytes;
    } on LoiRelic {
      rethrow;
    } catch (_) {
      throw LoiRelic('Không kết nối được. Kiểm tra mạng rồi thử lại nha.');
    }
  }

  Future<Map> banGhi(int id) async {
    if (xemThu) return _banGhiMau(id);
    return _goi<Map>(() => http.get(Uri.parse('$diaChiRelic/api/ban-ghi/$id'), headers: _dau).timeout(hanDoc));
  }

  Future<Uri> uriAmWeb(int id, {int? phan, bool goc = false}) async {
    if (xemThu) return uriTuByte(_wavLang(60), 'audio/wav');
    final http.Response r;
    try {
      r = await http.get(Uri.parse('$diaChiRelic/api/ban-ghi/$id/am').replace(queryParameters: {if (phan != null) 'phan': '$phan', if (goc) 'goc': '1'}), headers: _dau).timeout(const Duration(seconds: 120));
    } catch (_) {
      throw LoiRelic('Không kết nối được. Kiểm tra mạng rồi thử lại nha.');
    }
    if (r.statusCode >= 400) _doc(r);
    return uriTuByte(r.bodyBytes, r.headers['content-type'] ?? 'audio/ogg');
  }

  ({Uri uri, Map<String, String> dau}) amBanGhi(int id) => xemThu ? (uri: Uri.dataFromBytes(_wavLang(60), mimeType: 'audio/wav'), dau: const {}) : (uri: Uri.parse('$diaChiRelic/api/ban-ghi/$id/am'), dau: _dau);

  static Uint8List _wavLang(int giay) {
    final b = Uint8List(44 + 8000 * giay)..fillRange(44, 44 + 8000 * giay, 128);
    final v = ByteData.sublistView(b);
    void chu(int i, String t) => b.setRange(i, i + t.length, t.codeUnits);
    chu(0, 'RIFF'); v.setUint32(4, 36 + 8000 * giay, Endian.little); chu(8, 'WAVEfmt '); v.setUint32(16, 16, Endian.little); v.setUint16(20, 1, Endian.little); v.setUint16(22, 1, Endian.little);
    v.setUint32(24, 8000, Endian.little); v.setUint32(28, 8000, Endian.little); v.setUint16(32, 1, Endian.little); v.setUint16(34, 8, Endian.little); chu(36, 'data'); v.setUint32(40, 8000 * giay, Endian.little);
    return b;
  }

  Future<void> datTenNguoi(int id, String nhan, String ten) async {
    if (xemThu) throw LoiRelic('Đây là bản xem thử. Đăng nhập để đặt tên thật nha.');
    await _goi<dynamic>(() => http.post(Uri.parse('$diaChiRelic/api/ban-ghi/$id/nguoi-noi'),
        headers: {..._dau, 'Content-Type': 'application/json'}, body: jsonEncode({'nhan': nhan, 'ten': ten})));
  }

  static List<Map> _dsMap(dynamic v) => (v is List ? v : const []).whereType<Map>().toList();

  Future<List<Map>> xoaNguoiQuen(String ten) async => xemThu ? const [] : _dsMap((await _goi<Map>(() => http.post(Uri.parse('$diaChiRelic/api/nguoi-quen/xoa'),
      headers: {..._dau, 'Content-Type': 'application/json'}, body: jsonEncode({'ten': ten}))))['ds']);

  Future<void> camKet(int id, bool xacNhan) async => xemThu ? null
      : _goi<dynamic>(() => http.post(Uri.parse('$diaChiRelic/api/cam-ket/$id/${xacNhan ? 'xac-nhan' : 'bo'}'),
          headers: {..._dau, 'Content-Type': 'application/json'}, body: '{}'));
  Future<void> traLoiYeuCauAI(int id, bool dongY) async => xemThu ? null
      : _goi<dynamic>(() => http.post(Uri.parse('$diaChiRelic/api/yeu-cau-ai/$id/${dongY ? 'dong-y' : 'bo'}'), headers: {..._dau, 'Content-Type': 'application/json'}, body: '{}'));
  Future<void> hoanTacYeuCauAI(int id) async => xemThu ? null
      : _goi<dynamic>(() => http.post(Uri.parse('$diaChiRelic/api/yeu-cau-ai/$id/hoan-tac'), headers: {..._dau, 'Content-Type': 'application/json'}, body: '{}'));
  Future<void> hoanTacAI(String bang, int id) async => xemThu ? null
      : _goi<dynamic>(() => http.post(Uri.parse('$diaChiRelic/api/hoan-tac-ai/$bang/$id'), headers: {..._dau, 'Content-Type': 'application/json'}, body: '{}'));
  Future<void> hoanTacCamKet(int id) async => xemThu ? null
      : _goi<dynamic>(() => http.post(Uri.parse('$diaChiRelic/api/cam-ket/$id/hoan-tac'), headers: {..._dau, 'Content-Type': 'application/json'}, body: '{}'));

  Future<List<Map>> camKetBanGhi(int id) async => xemThu ? [for (final h in (_mau()['hua'] as List? ?? const []).whereType<Map>()) if (h['nguon'] == 'bản ghi #$id' && h['trang_thai'] == 'mo') h] : _dsMap((await _goi<Map>(() => http.get(Uri.parse('$diaChiRelic/api/ban-ghi/$id/cam-ket'), headers: _dau)))['ds']);

  Future<void> luuHoSo(Map du) async { await _ghiThu(); await _guiJson('/api/ho-so', du); }

  Future<Map> muaThem(String ma) => _goi<Map>(() => http.post(Uri.parse('$diaChiRelic/api/mua-them'), headers: {..._dau, 'Content-Type': 'application/json'}, body: jsonEncode({'ma': ma})));
  Future<Map> donMuaThem(int id) => _goi<Map>(() => http.get(Uri.parse('$diaChiRelic/api/mua-them/$id'), headers: _dau));

  Future<Map> taiKhoan() async {
    if (xemThu) return {'taiKhoan': {'email': 'xem-thu@example.com', 'ten': 'Bạn'}, 'hoSo': {'vai_tro': ['Nhân viên văn phòng'], 'noi_dung': ['Họp ở văn phòng'], 'da_chon': true, 'lua_chon': {'vai_tro': ['Nhân viên văn phòng', 'Sinh viên'], 'noi_dung': ['Họp ở văn phòng', 'Họp online']}}, 'su_dung': _mau()['su_dung'], 'lichSuDung': const [], 'thongKe': const {'ngay': 3, 'so': 3, 'giay': 9360}};
    return _goi<Map>(() => http.get(Uri.parse('$diaChiRelic/api/tai-khoan'), headers: _dau).timeout(hanDoc));
  }

  static Map _banGhiMau(int id) {
    final m = _mauTheoNgonNgu();
    final ds = ((m['tq'] as Map)['banGhi'] as List).whereType<Map>().toList();
    final dong = ds.firstWhere((b) => b['id'] == id, orElse: () => ds.first);
    final x = ((m['bg'] as Map)['${dong['id']}'] as Map?) ?? const {};
    final loi = '${x['chep_loi'] ?? ''}'.split('\n').where((l) => l.trim().isNotEmpty).toList();
    return {...dong, ...x, 'tach_giong': true, 'co_am': true, 'la_cua_ban': true,
      'doan': [for (var i = 0; i < loi.length; i++) [i * 7 + (i > 0 ? 3 : 0), loi[i].replaceFirst(RegExp(r'^\[[^\]]+\]\s*'), '')]]};
  }

  Future<void> guiPhan(Uint8List am, String phien, int i, int giay, {String kieu = 'audio/mp4'}) async {
    if (xemThu) return;
    await _goi<Map>(() => http.post(Uri.parse('$diaChiRelic/api/ghi-am/phan'),
        headers: {..._dau, 'Content-Type': kieu, 'X-Ban-Gui': phien, 'X-Phan': '$i', 'X-Giay': '$giay'}, body: am));
  }

  Future<String> xongPhan(String phien, int soPhan, {String nguon = 'dien-thoai'}) async {
    if (xemThu) return 'Bản xem thử: Relic không gửi bản ghi lên máy chủ.';
    final d = await _guiJson('/api/ghi-am/xong', {'ban_gui': phien, 'so_phan': soPhan, 'nguon': nguon});
    return '${d['chu'] ?? 'Relic đã nhận bản ghi.'}';
  }

  Future<String> guiBanGhi(Uint8List am, int? giay, String maBan, {String kieu = 'audio/mp4', String nguon = 'dien-thoai', String? mau, List<int> moc = const [], List<Map<String, Object>> ghiChu = const [], DateTime? lucGhi, String? maMay}) async {
    if (xemThu) return 'Bản xem thử: Relic không gửi bản ghi lên máy chủ.';
    final d = await _goi<Map>(() => http.post(Uri.parse('$diaChiRelic/api/ghi-am'),
        headers: {..._dau, 'Content-Type': kieu, if (giay != null) 'X-Giay': '$giay', 'X-Ban-Gui': maBan, 'X-Nguon': nguon, 'X-Ma-May': ?maMay,
          'X-Mau': ?mau, if (moc.isNotEmpty) 'X-Moc-Viec': moc.join(','),
          if (ghiChu.isNotEmpty) 'X-Ghi-Chu-Moc': Uri.encodeComponent(jsonEncode(ghiChu)),
          if (lucGhi != null) 'X-Luc-Ghi': '${lucGhi.millisecondsSinceEpoch}'}, body: am));
    return '${d['chu'] ?? 'Relic đã nhận bản ghi, vài phút nữa có biên bản.'}';
  }

  Future<String> xuLyLaiBanGhi() async {
    await _ghiThu();
    final d = await _guiJson('/api/ghi-am/xu-ly-lai', {});
    return '${d['chu'] ?? 'Relic đang xử lý lại bản ghi.'}';
  }

  Future<List<Map>> dsMayCuaToi() async {
    if (xemThu) return const [];
    final d = await _goi<Map>(() => http.get(Uri.parse('$diaChiRelic/api/may'), headers: _dau));
    return d['ds'] is List ? [for (final x in d['ds'] as List) if (x is Map) x] : const [];
  }

  Future<Map> kichHoatMay(String ma) async { await _ghiThu(); return _guiJson('/api/kich-hoat', {'ma': ma.trim()}); }
  Future<void> goMay(int id) async { await _ghiThu(); await _guiJson('/api/may/$id/ngat', {}); }

  static const tocDoCo = [0.75, 1.0, 1.25, 1.5, 2.0];
  Future<double> tocDoPhat() async { final v = double.tryParse(await _kho.read(key: 'relic_toc_do').catchError((_) => null) ?? ''); return tocDoCo.contains(v) ? v! : 1.0; }
  Future<void> datTocDoPhat(double v) => _kho.write(key: 'relic_toc_do', value: '$v').catchError((_) {});
  Future<String> cheDoThe() async => await _kho.read(key: 'relic_che_do_the') ?? 'nhac';
  Future<void> datCheDoThe(String c) => _kho.write(key: 'relic_che_do_the', value: c);
  Future<String?> cheDoTraLoi() => _kho.read(key: 'relic_che_do');
  Future<void> datCheDoTraLoi(String c) => _kho.write(key: 'relic_che_do', value: c);
  Future<void> luuCheDoTraLoi(String c) => xemThu ? Future.value() : _guiJson('/api/che-do-tra-loi', {'che_do': c});
  static const khoaTaiKhoan = ['relic_the', 'relic_the_da_gui', 'relic_co_an_bat_dau', 'relic_co_da_hoi', 'relic_co_nang_cao', 'relic_co_noi_the', 'relic_so_bg_lon_nhat'];
  Future<void> xoaKhoaTaiKhoan({bool Function()? con}) async {
    final ds = {...khoaTaiKhoan};
    try { ds.addAll((await _kho.readAll()).keys.where((k) => k == 'relic_the_da_gui' || k.startsWith('relic_co_') || k.startsWith('relic_so_'))); } catch (_) {}
    for (final k in ds) {
      if (con != null && !con()) return;
      await _kho.delete(key: k).catchError((_) {});
    }
  }

  Future<bool> daKetNoiTelegram() async => xemThu ? false : (await _goi<Map>(() => http.get(Uri.parse('$diaChiRelic/api/telegram'), headers: _dau)))['da_ket_noi'] == true;
  Future<String> linkKetNoiTelegram() async {
    if (xemThu) throw LoiRelic('Bản xem thử chưa kết nối Telegram được. Đăng ký để dùng thật nha.');
    final d = await _goi<Map>(() => http.post(Uri.parse('$diaChiRelic/api/telegram/ket-noi'), headers: {..._dau, 'Content-Type': 'application/json'}, body: '{}'));
    return '${d['link']}';
  }
  Future<void> huyTelegram() => _goi<dynamic>(() => http.post(Uri.parse('$diaChiRelic/api/telegram/huy'), headers: {..._dau, 'Content-Type': 'application/json'}, body: '{}'));

  Future<void> hoanViec(String loai, int id, int phut, {String? goc}) async => xemThu ? null : _goi<dynamic>(() => http.post(Uri.parse('$diaChiRelic/api/cong-viec/hoan'),
      headers: {..._dau, 'Content-Type': 'application/json'}, body: jsonEncode({'loai': loai == 'nhac' ? 'nhac' : 'loi-hua', 'id': id, 'phut': phut, 'luc_goc': ?goc})));



  Future<({List<Map> ds, bool conNua})> dsBanGhi(int truoc) async {
    if (xemThu) return (ds: <Map>[], conNua: false);
    final d = await _goi<Map>(() => http.get(Uri.parse('$diaChiRelic/api/ban-ghi?truoc=$truoc&so=50'), headers: _dau));
    return (ds: (d['ds'] is List ? d['ds'] as List : const []).whereType<Map>().toList(), conNua: d['con_nua'] == true);
  }

  Future<List<Map>> timBanGhi(String q) async {
    if (xemThu || q.trim().length < 2) return [];
    final d = await _goi<Map>(() => http.get(Uri.parse('$diaChiRelic/api/ban-ghi/tim?q=${Uri.encodeQueryComponent(q.trim())}'), headers: _dau));
    return (d['ds'] is List ? d['ds'] as List : const []).whereType<Map>().toList();
  }
}
