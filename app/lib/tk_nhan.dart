import 'package:flutter/material.dart' hide Text, InputDecoration;
import 'tam_an.dart';
import 'giao_dien.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'dart:convert';
import 'ngon_ngu.dart';
import 'ho_so.dart' show moHetCau;
import 'api.dart';

const nganHangVN = [('VCB', 'Vietcombank'), ('BIDV', 'BIDV'), ('ICB', 'VietinBank'), ('VBA', 'Agribank'), ('MB', 'MB Bank'), ('TCB', 'Techcombank'), ('ACB', 'ACB'), ('VPB', 'VPBank'), ('TPB', 'TPBank'), ('STB', 'Sacombank'), ('HDB', 'HDBank'), ('VIB', 'VIB'), ('SHB', 'SHB'), ('EIB', 'Eximbank'), ('MSB', 'MSB'), ('OCB', 'OCB'), ('LPB', 'LPBank'), ('SEAB', 'SeABank'), ('NAB', 'Nam A Bank'), ('CAKE', 'Cake'), ('TIMO', 'Timo')];

const _moTq = 'Tắt sẵn. Bật lên thì khi bạn nhờ tìm quán, tiệm, Relic dùng vị trí của bạn (dữ liệu cá nhân nhạy cảm, làm tròn khoảng 100 m, không lưu) để tìm qua Google Maps. Bật là bạn đồng ý, tắt lúc nào cũng được.';
const _moQr = 'Tắt sẵn. Bật lên thì Relic lưu ngân hàng và số tài khoản của bạn (dữ liệu cá nhân nhạy cảm, được mã hoá) để tự tạo mã VietQR, không gửi cho bên nào khác. Relic không giữ tiền. Tắt là xoá.';

class ManTkNhan extends StatefulWidget {
  const ManTkNhan({super.key});
  @override
  State<ManTkNhan> createState() => _ManTkNhanState();
}

class _ManTkNhanState extends State<ManTkNhan> {
  Map? _tk, _ti;
  String? _nh, _bao;
  bool _dang = false;
  final _so = TextEditingController(), _ten = TextEditingController();

  @override
  void initState() {
    super.initState();
    ApiRelic.i.tkNhan().then((t) { if (mounted) setState(() => _tk = t); }).catchError((_) {});
    ApiRelic.i.taiKhoan().then((d) { final ti = d['ai'] is Map ? d['ai']['tien_ich'] : null; if (mounted && ti is Map) setState(() => _ti = ti); }).catchError((_) {});
  }

  Future<void> _doi(String ten, bool bat) async {
    if (!bat && ten == 'nhan_tien') {
      final ok = await moHop<bool>(context: context, builder: (c) => AlertDialog(content: const Text('Tắt Mã QR nhận tiền sẽ xoá tài khoản nhận tiền đã lưu. Tắt nhé?'),
          actions: [TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Huỷ')), TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Tắt'))]));
      if (ok != true) return;
    }
    try {
      final d = await ApiRelic.i.tienIch(ten, bat);
      if (mounted) setState(() { _ti = d['tien_ich'] is Map ? d['tien_ich'] as Map : _ti; if (ten == 'nhan_tien' && !bat) _tk = null; });
    } on LoiRelic catch (e) {
      if (mounted) setState(() => _bao = e.chu);
    }
  }
  @override
  void dispose() { _so.dispose(); _ten.dispose(); super.dispose(); }

  Future<void> _luu([bool xoa = false]) async {
    setState(() { _dang = true; _bao = null; });
    try {
      final t = await ApiRelic.i.luuTkNhan(xoa ? {} : {'ngan_hang': _nh ?? '', 'so_tk': _so.text, 'ten': _ten.text});
      if (mounted) setState(() { _tk = t; _so.clear(); _bao = xoa ? null : 'Đã lưu.'; });
    } on LoiRelic catch (e) {
      if (mounted) setState(() => _bao = e.chu);
    } finally { if (mounted) setState(() => _dang = false); }
  }

  @override
  Widget build(BuildContext context) {
    final mo = TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 14);
    return Scaffold(
      appBar: AppBar(title: Text(an('nhan_tien') ? 'Tìm quanh đây' : 'Tìm quanh đây, mã QR')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        if (_ti?['tim_quanh'] != true && _ti?['nhan_tien'] != true)
          Text(an('nhan_tien') ? 'Chưa bật. Khi bạn nhờ tìm quán gần đây, Relic sẽ hỏi bạn trước.' : 'Chưa bật gì. Khi bạn nhờ tìm quán gần đây hoặc tạo mã QR, Relic sẽ hỏi bạn trước.', style: mo),
        if (_ti?['tim_quanh'] == true) SwitchListTile(contentPadding: EdgeInsets.zero, value: true, onChanged: (v) => _doi('tim_quanh', v),
            title: const Text('Dùng Tìm quanh đây'), subtitle: Text(_moTq, style: mo)),
        if (_ti?['tim_quanh'] == true && _ti?['nhan_tien'] == true) const Divider(height: 24),
        if (_ti?['nhan_tien'] == true) SwitchListTile(contentPadding: EdgeInsets.zero, value: true, onChanged: (v) => _doi('nhan_tien', v),
            title: const Text('Dùng Mã QR nhận tiền'), subtitle: Text(_moQr, style: mo)),
        if (_ti?['nhan_tien'] == true) ...[
        const SizedBox(height: 8),
        Text('Nói "tạo mã QR 500k tiền cà phê" là Relic hiện mã VietQR để người khác quét và chuyển vào tài khoản này. Relic chỉ tạo mã, không giữ tiền. Số tài khoản được mã hoá.', style: mo),
        const SizedBox(height: 16),
        if (_tk != null) Padding(padding: const EdgeInsets.only(bottom: 12), child: Row(children: [
          Expanded(child: Text('${tr('Đang dùng')}: ${_tk!['ngan_hang']} ${nn('đuôi', 'ending')} ${_tk!['so_tk_cuoi']}${'${_tk!['ten'] ?? ''}'.isEmpty ? '' : ' · ${_tk!['ten']}'}')),
          TextButton(onPressed: _dang ? null : () => _luu(true), child: const Text('Xoá')),
        ])),
        DropdownButtonFormField<String>(
          initialValue: _nh, isExpanded: true,
          decoration: const InputDecoration(labelText: 'Ngân hàng'),
          items: [for (final (ma, ten) in nganHangVN) DropdownMenuItem(value: ma, child: Text(ten))],
          onChanged: (v) => setState(() => _nh = v),
        ),
        const SizedBox(height: 12),
        TextField(controller: _so, keyboardType: TextInputType.number, inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9 ]'))], maxLength: 24, decoration: const InputDecoration(labelText: 'Số tài khoản', counterText: '')),
        const SizedBox(height: 12),
        TextField(controller: _ten, maxLength: 50, textCapitalization: TextCapitalization.characters, decoration: const InputDecoration(labelText: 'Tên chủ tài khoản', hintText: 'NGUYEN VAN A', counterText: '')),
        if (_bao != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(_bao!, style: mo)),
        const SizedBox(height: 16),
        FilledButton(onPressed: _dang ? null : _luu, child: const Text('Lưu tài khoản')),
        ],
        if (_ti?['nhan_tien'] != true && _bao != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(_bao!, style: mo)),
      ]),
    );
  }
}


class NutViecNgoai extends StatelessWidget {
  const NutViecNgoai(this.them, {super.key});
  final Map them;

  @override
  Widget build(BuildContext context) {
    final qr = '${them['qr'] ?? ''}', venmo = '${them['venmo'] ?? ''}';
    if (them['mua_them'] is String) return FilledButton(onPressed: () => moHetCau(context, them['mua_them'] as String), child: const Text('Nạp thêm câu hỏi'));
    if (them['bat_tien_ich'] is Map) return _BatTienIch(them['bat_tien_ich'] as Map);
    if (them['tim_dia_diem'] is Map) return TimQuanh(them['tim_dia_diem'] as Map);
    if (them['tk_nhan_moi'] is Map) return _ThemTkNhan(them['tk_nhan_moi'] as Map);
    if (_laQR.hasMatch(qr)) {
      return Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: ClipRRect(borderRadius: BorderRadius.circular(12),
          child: SvgPicture.memory(base64Decode(qr.substring(qr.indexOf(',') + 1)), width: 240, height: 240, semanticsLabel: tr('Mã QR nhận tiền'))));
    }
    if (venmo.startsWith('https://venmo.com/')) {
      return FilledButton(onPressed: () => launchUrl(Uri.parse(venmo), mode: LaunchMode.externalApplication), child: const Text('Mở Venmo'));
    }
    return const SizedBox.shrink();
  }
}

final _linkMaps = RegExp(r'^https://(?:maps\.google\.com/|www\.google\.com/maps/)');
final _linkAnh = RegExp(r'^data:image/(?:jpeg|png|webp);base64,[A-Za-z0-9+/=]+$');
final _laQR = RegExp(r'^data:image/svg\+xml;base64,[A-Za-z0-9+/=]+$');
Future<void> _mo(String link) => launchUrl(Uri.parse(link), mode: LaunchMode.externalApplication);

class TimQuanh extends StatefulWidget {
  const TimQuanh(this.viec, {super.key});
  final Map viec;
  @override
  State<TimQuanh> createState() => _TimQuanhState();
}

class _TimQuanhState extends State<TimQuanh> {
  Map? _kq;
  bool _coViTri = false, _xong = false;
  String get _q => '${widget.viec['tu_khoa'] ?? ''}';
  String get _kv => '${widget.viec['khu_vuc'] ?? ''}';

  @override
  void initState() { super.initState(); _tim(); }

  Future<Position?> _viTri() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return null;
      var q = await Geolocator.checkPermission();
      if (q == LocationPermission.denied) q = await Geolocator.requestPermission();
      if (q == LocationPermission.denied || q == LocationPermission.deniedForever) return null;
      return await Geolocator.getCurrentPosition(locationSettings: const LocationSettings(accuracy: LocationAccuracy.low, timeLimit: Duration(seconds: 12)));
    } catch (_) {
      return null;
    }
  }

  Future<void> _tim() async {
    final p = _kv.isEmpty ? await _viTri() : null;
    Map? kq;
    try {
      kq = await ApiRelic.i.timDiaDiem({'q': _q, 'khu_vuc': _kv, if (p != null) 'lat': (p.latitude * 1000).round() / 1000, if (p != null) 'lng': (p.longitude * 1000).round() / 1000, 'en': laAnh});
    } catch (_) {}
    if (mounted) setState(() { _kq = kq; _coViTri = p != null; _xong = true; });
  }

  String _dong(Map p) {
    final sao = p['sao'], so = p['so_danh_gia'] ?? 0, km = p['km'], mo = p['mo_cua'];
    return [
      sao is num ? '★ ${sao.toStringAsFixed(1)} · $so ${nn('đánh giá', 'reviews')}' : nn('Chưa có đánh giá', 'No reviews yet'),
      if (km is num) '${laAnh ? km : km.toString().replaceAll('.', ',')} km',
      if (mo == true) nn('Đang mở', 'Open now') else if (mo == false) nn('Đang đóng', 'Closed'),
    ].join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final mo = TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 13);
    if (!_xong) return Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: Text(_kv.isEmpty ? 'Relic cần vị trí của bạn để tìm chỗ gần nhất. Bấm Cho phép khi được hỏi nha.' : 'Relic đang tìm…', style: mo));
    final ds = ((_kq?['ds'] as List?) ?? const []).whereType<Map>().toList();
    final maps = _linkMaps.hasMatch('${_kq?['maps'] ?? ''}') ? '${_kq!['maps']}' : 'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(_kv.isEmpty ? _q : '$_q $_kv')}';
    final ghi = _kq == null
        ? 'Chưa tìm được, bạn mở Google Maps xem nha.'
        : _kq!['het_luot'] == true
            ? 'Hôm nay bạn đã tìm nhiều lần, mở Google Maps để xem tiếp nha.'
            : _kv.isEmpty && !_coViTri
                ? 'Relic chưa có vị trí của bạn nên kết quả có thể không gần. Bật quyền vị trí cho Relic trong Cài đặt điện thoại, hoặc nói kèm khu vực, vd "tiệm cắt tóc ở quận 3".'
                : ds.isEmpty ? 'Mở Google Maps để xem các chỗ gần bạn, xếp theo đánh giá.' : '';
    return Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      for (final p in ds) Padding(padding: const EdgeInsets.only(bottom: 14), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (_linkAnh.hasMatch('${p['anh'] ?? ''}')) Padding(padding: const EdgeInsets.only(right: 12), child: ClipRRect(borderRadius: BorderRadius.circular(12),
            child: Image.memory(base64Decode('${p['anh']}'.substring('${p['anh']}'.indexOf(',') + 1)), width: 84, height: 84, fit: BoxFit.cover, semanticLabel: '${p['ten'] ?? ''}', errorBuilder: (_, _, _) => const SizedBox(width: 84, height: 84)))),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          GestureDetector(onTap: _linkMaps.hasMatch('${p['link'] ?? ''}') ? () => _mo('${p['link']}') : null, child: Text('${p['ten'] ?? ''}', style: const TextStyle(fontWeight: FontWeight.w600))),
          Text(_dong(p), style: mo),
          if ('${p['dia_chi'] ?? ''}'.isNotEmpty) Text('${p['dia_chi']}', style: mo),
          if ('${p['anh'] ?? ''}'.isNotEmpty && '${p['anh_tac_gia'] ?? ''}'.isNotEmpty) Text('${nn('Ảnh', 'Photo')}: ${p['anh_tac_gia']}', style: mo),
          Wrap(spacing: 8, children: [
            if (_linkMaps.hasMatch('${p['chi_duong'] ?? ''}')) OutlinedButton(onPressed: () => _mo('${p['chi_duong']}'), child: const Text('Chỉ đường')),
            if ('${p['dt'] ?? ''}'.isNotEmpty) OutlinedButton(onPressed: () => _mo('tel:${'${p['dt']}'.replaceAll(RegExp(r'[^\d+]'), '')}'), child: Text('${nn('Gọi', 'Call')} ${p['dt']}')),
          ]),
        ])),
      ])),
      if (ds.isNotEmpty) Padding(padding: const EdgeInsets.only(bottom: 6), child: Text(nn('Nguồn: Google Maps', 'Source: Google Maps'), style: mo)),
      if (ghi.isNotEmpty) Padding(padding: const EdgeInsets.only(bottom: 6), child: Text(ghi, style: mo)),
      OutlinedButton(onPressed: () => _mo(maps), child: const Text('Xem thêm trên Google Maps')),
    ]));
  }
}

class _ThemTkNhan extends StatefulWidget {
  const _ThemTkNhan(this.viec);
  final Map viec;
  @override
  State<_ThemTkNhan> createState() => _ThemTkNhanState();
}

class _ThemTkNhanState extends State<_ThemTkNhan> {
  Map? _qr;
  String? _bao;

  Future<void> _them() async {
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ManTkNhan()));
    try {
      if (await ApiRelic.i.tkNhan() == null) return;
      final q = await ApiRelic.i.maQR(widget.viec);
      if (mounted) setState(() { _qr = q; _bao = null; });
    } on LoiRelic catch (e) {
      if (mounted) setState(() => _bao = e.chu);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_qr != null) return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('${_qr!['chu'] ?? ''}'), NutViecNgoai(_qr!)]);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      FilledButton(onPressed: _them, child: const Text('Thêm tài khoản nhận tiền')),
      if (_bao != null) Text(_bao!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
    ]);
  }
}

class _BatTienIch extends StatefulWidget {
  const _BatTienIch(this.moi);
  final Map moi;
  @override
  State<_BatTienIch> createState() => _BatTienIchState();
}

class _BatTienIchState extends State<_BatTienIch> {
  Widget? _sau;
  String? _bao;
  bool _dang = false;
  String get _ten => '${widget.moi['ten'] ?? ''}';
  Map get _viec => widget.moi['viec'] is Map ? widget.moi['viec'] as Map : const {};

  Future<void> _bat() async {
    setState(() { _dang = true; _bao = null; });
    try {
      await ApiRelic.i.tienIch(_ten, true);
      if (_ten == 'tim_quanh') {
        if (mounted) setState(() => _sau = TimQuanh(_viec['tim_dia_diem'] is Map ? _viec['tim_dia_diem'] as Map : const {}));
        return;
      }
      final q = await ApiRelic.i.maQR(_viec['nhan_tien'] is Map ? _viec['nhan_tien'] as Map : const {});
      if (mounted) setState(() => _sau = q['tk_nhan_moi'] is Map ? _ThemTkNhan(q['tk_nhan_moi'] as Map) : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('${q['chu'] ?? ''}'), NutViecNgoai(q)]));
    } on LoiRelic catch (e) {
      if (mounted) setState(() { _bao = e.chu; _dang = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_sau != null) return _sau!;
    if (_ten != 'tim_quanh' && _ten != 'nhan_tien') return const SizedBox.shrink();
    return Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      OutlinedButton(onPressed: _dang ? null : _bat, child: Text(_ten == 'tim_quanh' ? 'Đồng ý, bật Tìm quanh đây' : 'Đồng ý, bật Mã QR nhận tiền')),
      if (_bao != null) Text(_bao!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
    ]));
  }
}
