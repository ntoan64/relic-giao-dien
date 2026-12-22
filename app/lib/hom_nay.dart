import 'package:flutter/material.dart' hide Text, InputDecoration;
import 'ngon_ngu.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'api.dart';
import 'ban_ghi.dart' show baoBienBanMoi, ChiTietBanGhi;
import 'giao_dien.dart';
import 'thong_bao.dart';
import 'cong_cu.dart' show KhoiTin, moFormSo;
import 'ket_noi_the.dart';
import 'dart:math' as math;
import 'package:url_launcher/url_launcher.dart';

class MucNgay {
  MucNgay({required this.id, required this.loai, required this.tieuDe, required this.luc, this.phu, this.coGio = true, this.cauGoc, this.banGhi, this.giayGoc, this.goc, this.aiSua, this.aiBo = false});
  final String? aiSua;
  final bool aiBo;
  final int id;
  final String? goc;
  final String? cauGoc;
  final int? banGhi, giayGoc;
  final String loai;
  final String tieuDe;
  final DateTime luc;
  final String? phu;
  final bool coGio;
  bool xong = false;
}

String? _aiSua(Map x) => '${x['ai_sua'] ?? ''}'.isEmpty ? null : '${x['ai_sua']}';
bool _aiBo(Map d, String k) => d['aiBo'] is List && (d['aiBo'] as List).contains(k);

final _laBan = RegExp(r'^(bạn|ban|mình|tôi|em|người dùng|you)$', caseSensitive: false);

String? nguoiLam(Map h) {
  final ai = '${h['ai_hua'] ?? ''}'.trim(), cho = '${h['cho_ai'] ?? ''}'.trim(), ban = nn('Bạn', 'You');
  final s = '${ai.isEmpty || _laBan.hasMatch(ai) ? ban : ai}${cho.isEmpty ? '' : ' → ${_laBan.hasMatch(cho) ? nn('bạn', 'you') : cho}'}';
  return s == ban ? null : s;
}

const _thangNgan = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
String _hai(int v) => v.toString().padLeft(2, '0');
bool homNayLa(DateTime t) { final n = DateTime.now(); return t.year == n.year && t.month == n.month && t.day == n.day; }
String gioPhut(DateTime t) => '${_hai(t.hour)}:${_hai(t.minute)}';
String nhanLuc(DateTime t, {required bool coGio}) {
  final ngay = nn('${_hai(t.day)}/${_hai(t.month)}', '${t.day} ${_thangNgan[t.month - 1]}');
  return coGio ? nn('$ngay ${gioPhut(t)}', '$ngay, ${gioPhut(t)}') : ngay;
}

DateTime? docLuc(dynamic v) {
  if (v is! String || v.length < 10) return null;
  return DateTime.tryParse(v.length == 10 ? v : v.substring(0, 16).replaceFirst(' ', 'T'));
}

List<MucNgay> mucCuaNgay(Map d, DateTime ngay, {bool sau = false}) {
  final moc = DateTime(ngay.year, ngay.month, ngay.day + 1);
  bool cungNgay(DateTime t) => sau ? !t.isBefore(moc) : t.year == ngay.year && t.month == ngay.month && t.day == ngay.day;
  final ds = <MucNgay>[];
  for (final h in (d['hua'] is List ? d['hua'] as List : const []).whereType<Map>()) {
    final luc = docLuc(h['han']);
    if (luc == null || !cungNgay(luc) || h['id'] is! num) continue;
    ds.add(MucNgay(id: (h['id'] as num).toInt(), loai: 'viec', tieuDe: '${h['noi_dung'] ?? ''}', luc: luc, goc: '${h['han']}',
        coGio: '${h['han']}'.length > 10, phu: nguoiLam(h), cauGoc: '${h['cau_goc'] ?? ''}'.isEmpty ? null : '${h['cau_goc']}',
        banGhi: int.tryParse(RegExp(r'#(\d+)').firstMatch('${h['nguon'] ?? ''}')?.group(1) ?? ''), giayGoc: h['giay_goc'] is num ? (h['giay_goc'] as num).toInt() : null, aiSua: _aiSua(h), aiBo: _aiBo(d, 'loi_hua:${h['id']}')));
  }
  for (final n in (d['nhacDs'] is List ? d['nhacDs'] as List : d['nhac'] is List ? d['nhac'] as List : const []).whereType<Map>()) {
    final luc = docLuc(n['luc']);
    if (luc == null || !cungNgay(luc) || n['id'] is! num) continue;
    ds.add(MucNgay(id: (n['id'] as num).toInt(), loai: 'nhac', tieuDe: '${n['viec'] ?? ''}', luc: luc, goc: '${n['luc']}', phu: 'Lời nhắc', aiSua: _aiSua(n), aiBo: _aiBo(d, 'nhac:${n['id']}')));
  }
  ds.sort((a, b) => a.luc.compareTo(b.luc));
  return ds;
}

List<MucNgay> viecQuaHan(Map d, DateTime truoc) {
  final ds = <MucNgay>[];
  for (final h in (d['hua'] is List ? d['hua'] as List : const []).whereType<Map>()) {
    final luc = docLuc(h['han']);
    if (luc == null || !luc.isBefore(truoc) || h['id'] is! num) continue;
    ds.add(MucNgay(id: (h['id'] as num).toInt(), loai: 'viec', tieuDe: '${h['noi_dung'] ?? ''}', luc: luc, goc: '${h['han']}',
        coGio: '${h['han']}'.length > 10, phu: nguoiLam(h), cauGoc: '${h['cau_goc'] ?? ''}'.isEmpty ? null : '${h['cau_goc']}',
        banGhi: int.tryParse(RegExp(r'#(\d+)').firstMatch('${h['nguon'] ?? ''}')?.group(1) ?? ''), giayGoc: h['giay_goc'] is num ? (h['giay_goc'] as num).toInt() : null, aiSua: _aiSua(h), aiBo: _aiBo(d, 'loi_hua:${h['id']}')));
  }
  ds.sort((a, b) => a.luc.compareTo(b.luc));
  return ds;
}

List<MucNgay> viecChuaHan(Map d) => [
  for (final h in (d['hua'] is List ? d['hua'] as List : const []).whereType<Map>())
    if ('${h['han'] ?? ''}'.isEmpty && h['id'] is num && (h['trang_thai'] ?? 'mo') == 'mo')
      MucNgay(id: (h['id'] as num).toInt(), loai: 'viec', tieuDe: '${h['noi_dung'] ?? ''}', luc: DateTime(9999), coGio: false,
          phu: nguoiLam(h), cauGoc: '${h['cau_goc'] ?? ''}'.isEmpty ? null : '${h['cau_goc']}',
          banGhi: int.tryParse(RegExp(r'#(\d+)').firstMatch('${h['nguon'] ?? ''}')?.group(1) ?? ''), giayGoc: h['giay_goc'] is num ? (h['giay_goc'] as num).toInt() : null, aiSua: _aiSua(h), aiBo: _aiBo(d, 'loi_hua:${h['id']}')),
];

class HomNay extends StatefulWidget {
  const HomNay({super.key, required this.moHoiRelic});
  final void Function(String goiY) moHoiRelic;
  @override
  State<HomNay> createState() => _HomNayState();
}

class _HomNayState extends State<HomNay> {
  Map? _d;
  String? _loi;
  late final DateTime _ngay = _homNay();
  final _xong = <String>{};
  bool _noiThe = false, _anBatDau = true, _daXong = false;

  static DateTime _homNay() { final n = DateTime.now(); return DateTime(n.year, n.month, n.day); }

  @override
  void initState() { super.initState(); _tai(); lamMoiAction.addListener(_tai); }

  @override
  void dispose() { lamMoiAction.removeListener(_tai); super.dispose(); }

  void _taiLai() { setState(() => _loi = null); _tai(); }

  Future<void> _tai() async {
    try {
      final d = await ApiRelic.i.tongQuan();
      final co = await Future.wait([ApiRelic.i.coCo('noi_the'), ApiRelic.i.coCo('an_bat_dau')]);
      if (mounted) setState(() { _noiThe = co[0]; _anBatDau = co[1]; });
      if (mounted) setState(() { _d = d; _loi = null; });
      if (mounted) baoBienBanMoi(context, d);
      if (!ApiRelic.i.xemThu) ThongBao.xepLich(d);
    } on LoiRelic catch (e) {
      if (mounted) setState(() => _loi = e.chu);
    }
  }

  Widget _batDau(Map d) {
    final cs = Theme.of(context).colorScheme;
    final bd = d['bat_dau'] is Map ? d['bat_dau'] as Map : const {};
    if (ApiRelic.i.xemThu || _anBatDau || bd['an'] == true) return const SizedBox.shrink();
    final mo = TextStyle(color: cs.onSurfaceVariant, fontSize: 13);
    void an() { ApiRelic.i.anBatDau(); setState(() => _anBatDau = true); }
    Widget khung(List<Widget> con) => Container(
      margin: const EdgeInsets.only(top: 14), padding: const EdgeInsets.fromLTRB(16, 12, 8, 6),
      decoration: BoxDecoration(border: Border.all(color: cs.outline), borderRadius: BorderRadius.circular(16)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: con),
    );
    if (bd['xong'] == true) {
      return khung([
        const Text('Xong. Relic đã nghe thấy.', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
        const SizedBox(height: 4),
        Text('Việc vừa nói nằm trong Việc cần làm, kèm câu gốc.', style: mo),
        TextButton(onPressed: an, child: const Text('Xem việc')),
      ]);
    }
    Widget dong(bool ok, String ten, List<Widget> duoi) => Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(width: 22, height: 22, decoration: BoxDecoration(shape: BoxShape.circle, color: ok ? MauRelic.trangThai : null, border: ok ? null : Border.all(color: cs.outline, width: 2)),
          child: ok ? const Icon(Icons.check, size: 14, color: Colors.white) : null),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(ten, style: TextStyle(decoration: ok ? TextDecoration.lineThrough : null, color: ok ? cs.onSurfaceVariant : null)),
        ...duoi,
      ])),
    ]));
    return khung([
      Row(children: [
        const Expanded(child: Text('Bắt đầu với Relic', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16))),
        TextButton(onPressed: an, child: const Text('Ẩn')),
      ]),
      dong(true, 'Mở Relic', const []),
      dong(_noiThe, 'Nối thẻ', _noiThe ? const [] : [
        Text(bd['da_noi_the'] == true ? 'Máy này chưa nối thẻ.' : 'Giữ nút nguồn 3 giây, Relic tự tìm thẻ qua Bluetooth hoặc dây cắm máy tính.', style: mo),
        Align(alignment: Alignment.centerLeft, child: OutlinedButton(onPressed: () async { await Navigator.of(context).push(MaterialPageRoute(builder: (_) => const KetNoiThe())); final c = await ApiRelic.i.coCo('noi_the'); if (mounted) setState(() => _noiThe = c); }, child: const Text('Nối thẻ'))),
        if (kIsWeb && webIos) Text(chuIphoneKhongNoi, style: mo.copyWith(fontSize: 12)),
      ]),
      dong(false, 'Nói một việc', _noiThe ? [
        Text('Bấm nút ghi, nói một việc dưới 20 giây, bấm lại.', style: mo),
        Text('Ví dụ: "Thứ 6 gửi báo giá cho anh Tâm."', style: mo),
      ] : const []),
    ]);
  }


  Future<void> _danhXong(MucNgay m) async {
    final k = '${m.loai}${m.id}';
    HapticFeedback.lightImpact();
    setState(() => _xong.add(k));
    final tb = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
    final gui = ApiRelic.i.xong(m.loai, m.id);
    tb.showSnackBar(SnackBar(content: const Text('Đã xong'), duration: const Duration(seconds: 4), persist: false,
        action: SnackBarAction(label: tr('Hoàn tác'), onPressed: () async {
          if (mounted) setState(() => _xong.remove(k));
          try { await gui; await ApiRelic.i.moLai(m.loai, m.id); lamMoiAction.value++; }
          on LoiRelic catch (e) { if (mounted) { setState(() => _xong.add(k)); tb.showSnackBar(SnackBar(content: Text(e.chu))); } }
        })));
    try {
      await gui;
    } on LoiRelic catch (e) {
      if (!mounted) return;
      setState(() => _xong.remove(k));
      tb.showSnackBar(SnackBar(content: Text(e.chu)));
    }
  }


  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    if (_d == null) {
      return _loi == null ? const Center(child: LogoTho(rong: 56)) : LoiTai(chu: _loi!, thuLai: _taiLai);
    }
    final d = _d!, homNay = _homNay(), laHomNay = _ngay == homNay;
    final muc = mucCuaNgay(d, _ngay);
    for (final m in muc) { m.xong = _xong.contains('${m.loai}${m.id}'); }
    final bayGio = DateTime.now();
    final treNay = laHomNay ? muc.where((m) => m.coGio && m.luc.isBefore(bayGio)).toList() : <MucNgay>[];
    muc.removeWhere(treNay.contains);
    final tre = laHomNay ? [...viecQuaHan(d, homNay), ...treNay] : <MucNgay>[];
    for (final m in tre) { m.xong = _xong.contains('${m.loai}${m.id}'); }
    final deXuat = laHomNay ? _deXuat(d) : <Map>[];
    final yeuCau = laHomNay ? _yeuCau(d) : <Map>[];
    final conLai = muc.where((m) => !m.xong).length;
    final sapToi = laHomNay ? mucCuaNgay(d, homNay, sau: true) : <MucNgay>[];
    for (final m in sapToi) { m.xong = _xong.contains('${m.loai}${m.id}'); }
    final chuaHan = laHomNay ? viecChuaHan(d) : <MucNgay>[];
    for (final m in chuaHan) { m.xong = _xong.contains('${m.loai}${m.id}'); }
    String dem(int n, String vi, String mot, String nhieu) => nn('$n $vi', '$n ${n == 1 ? mot : nhieu}');
    final conSap = sapToi.where((m) => !m.xong).length, conChua = chuaHan.where((m) => !m.xong).length, conTre = tre.where((m) => !m.xong).length;
    final tomTat = [
      muc.isEmpty ? (conSap + conChua + conTre == 0 ? nn('Không có việc', 'Nothing to do') : nn('Hôm nay không có việc', 'Nothing due today')) : conLai == 0 ? nn('Xong hết ${muc.length} việc hôm nay', 'All ${muc.length} done today') : dem(conLai, 'việc hôm nay', 'task today', 'tasks today'),
      if (conTre > 0) nn('$conTre quá hạn', '$conTre overdue'),
      if (conSap > 0) dem(conSap, 'việc sắp tới', 'upcoming task', 'upcoming tasks'),
      if (conChua > 0) dem(conChua, 'việc chưa có hạn', 'task with no due date', 'tasks with no due date'),
    ].join(' · ');

    Widget tab(String chu, bool chon, bool xong) => InkWell(
          onTap: () => setState(() => _daXong = xong),
          child: Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: Text(chu, style: TextStyle(fontSize: 15, fontWeight: chon ? FontWeight.w600 : FontWeight.w400,
              color: chon ? cs.onSurface : cs.onSurfaceVariant, decoration: chon ? TextDecoration.underline : null, decorationThickness: 2))),
        );
    final soMo = conLai + conTre + conSap + conChua;
    final tabs = Semantics(container: true, child: Row(children: [tab('${nn('Đang mở', 'Open')}${soMo > 0 ? '  $soMo' : ''}', !_daXong, false), const SizedBox(width: 18), tab(tr('Đã xong'), _daXong, true)]));
    if (_daXong) {
      final ds = (d['da_xong'] is List ? d['da_xong'] as List : const []).whereType<Map>().toList();
      return RefreshIndicator(onRefresh: _tai, child: ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 24), children: [
        if (_loi != null) DongDuLieuCu(thuLai: _taiLai),
        const Text('Action', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600, letterSpacing: -.4)),
        const SizedBox(height: 8),
        tabs,
        const SizedBox(height: 8),
        if (ds.isEmpty) Padding(padding: const EdgeInsets.symmetric(vertical: 16), child: Text('Việc xong và việc huỷ sẽ nằm ở đây.', style: TextStyle(color: cs.onSurfaceVariant))),
        for (final h in ds) ListTile(
          contentPadding: EdgeInsets.zero,
          leading: IconButton(
            tooltip: '${tr('Mở lại')}: ${h['noi_dung'] ?? ''}',
            icon: Icon(h['trang_thai'] == 'huy' ? Icons.remove : Icons.check_box, color: cs.onSurfaceVariant),
            onPressed: () async { final tb = ScaffoldMessenger.of(context); try { await ApiRelic.i.moLaiViec((h['id'] as num).toInt()); await _tai(); } on LoiRelic catch (e) { tb.showSnackBar(SnackBar(content: Text(e.chu))); } },
          ),
          title: Text('${h['noi_dung'] ?? ''}', style: TextStyle(color: cs.onSurfaceVariant)),
          subtitle: Text('${h['trang_thai'] == 'huy' ? tr('Đã huỷ') : tr('Xong')} ${'${h['xong_luc'] ?? ''}'.length >= 10 ? '${'${h['xong_luc']}'.substring(8, 10)}/${'${h['xong_luc']}'.substring(5, 7)}' : ''}'),
        ),
        if (ds.isNotEmpty) Text('Bấm vào ô để mở lại.', style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13)),
      ]));
    }

    return RefreshIndicator(
      onRefresh: _tai,
      child: ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 24), children: [
        if (_loi != null) DongDuLieuCu(thuLai: _taiLai),
        Text(_tenNgay(_ngay), style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w600, letterSpacing: -.4)),
        const SizedBox(height: 4),
        Text(tomTat, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(color: cs.onSurfaceVariant, fontSize: 14)),
        const SizedBox(height: 10),
        Wrap(spacing: 8, runSpacing: 8, children: [
          FilledButton.tonalIcon(onPressed: () => _them('loi-hua'), icon: const Icon(Icons.add, size: 18), label: const Text('Thêm việc')),
          OutlinedButton(onPressed: () => _them('nhac'), child: const Text('Thêm nhắc')),
        ]),
        const SizedBox(height: 6),
        tabs,
        if (laHomNay) _batDau(d),
        const SizedBox(height: 6),
        if (deXuat.isNotEmpty || yeuCau.isNotEmpty) ...[
          _NhanNhom('Chờ xác nhận', deXuat.length + yeuCau.length),
          for (final y in yeuCau) _DongYeuCau(y: y, onChon: (ok) => _traLoiAI(y, ok)),
          for (final h in deXuat) _DongDeXuat(h: h, onChon: (ok) => _camKet(h, ok)),
        ],
        if (tre.isNotEmpty) ...[
          _NhanNhom('Quá hạn', conTre),
          for (final m in tre) _DongViec(m: m, hienNgay: true, onXong: () => _danhXong(m), onChon: (c) => _chon(m, c)),
        ],
        if (muc.isNotEmpty || (tre.isEmpty && sapToi.isEmpty && chuaHan.isEmpty)) ...[
          _NhanNhom(laHomNay ? 'Hôm nay' : 'Trong ngày', conLai),
          if (muc.isEmpty) Padding(padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text('Chưa có việc. Bấm nút ghi trên thẻ, nói một việc, vd "thứ 6 gửi báo giá".', style: TextStyle(color: cs.onSurfaceVariant))),
        ],
        const _ViecVuaNho(),
        for (final m in muc) _DongViec(m: m, onXong: () => _danhXong(m), onChon: (c) => _chon(m, c)),
        if (sapToi.isNotEmpty) ...[
          _NhanNhom('Sắp tới', conSap),
          for (final m in sapToi) _DongViec(m: m, hienNgay: true, onXong: () => _danhXong(m), onChon: (c) => _chon(m, c)),
        ],
        if (chuaHan.isNotEmpty) ...[
          _NhanNhom('Chưa có hạn', conChua),
          for (final m in chuaHan) _DongViec(m: m, onXong: () => _danhXong(m), onChon: (c) => _chon(m, c)),
        ],
      ]),
    );
  }

  Future<void> _them(String loai) async { if (await moFormSo(context, loai)) await _tai(); }

  Future<void> _chon(MucNgay m, String c) async {
    final tb = ScaffoldMessenger.of(context);
    try {
      if (c == 'sua') {
        final ds = m.loai == 'nhac' ? (_d?['nhacDs'] ?? _d?['nhac']) : _d?['hua'];
        final cu = (ds is List ? ds : const []).whereType<Map>().where((x) => x['id'] == m.id).firstOrNull;
        if (cu != null && await moFormSo(context, m.loai == 'nhac' ? 'nhac' : 'loi-hua', cu: cu)) await _tai();
        return;
      }
      if (c == 'hoi') {
        widget.moHoiRelic(nn('Về việc "${m.tieuDe}": ', 'About the task "${m.tieuDe}": '));
        return;
      }
      if (c == 'lich') {
        String g(DateTime t) => '${t.year}${_hai(t.month)}${_hai(t.day)}T${_hai(t.hour)}${_hai(t.minute)}00';
        await launchUrl(Uri.https('calendar.google.com', '/calendar/render', {'action': 'TEMPLATE', 'text': m.tieuDe, 'dates': '${g(m.luc)}/${g(m.luc.add(const Duration(minutes: 30)))}', 'ctz': 'Asia/Ho_Chi_Minh'}),
            mode: LaunchMode.externalApplication);
        return;
      }
      if (c == 'hoan_tac_ai') {
        await ApiRelic.i.hoanTacAI(m.loai == 'nhac' ? 'nhac' : 'loi_hua', m.id);
        await _tai();
        return;
      }
      await ApiRelic.i.hoanViec(m.loai, m.id, c == 'mai' ? 1440 : 60, goc: m.goc);
      HapticFeedback.lightImpact();
      tb.showSnackBar(SnackBar(content: Text(c == 'mai' ? 'Đã dời thêm 1 ngày.' : 'Đã dời thêm 1 giờ.')));
      await _tai();
    } on LoiRelic catch (e) {
      tb.showSnackBar(SnackBar(content: Text(e.chu)));
    }
  }

  final _daXuLy = <int>{};
  List<Map> _deXuat(Map d) => (d['deXuat'] is List ? d['deXuat'] as List : const []).whereType<Map>()
      .where((h) => h['id'] is num && !_daXuLy.contains((h['id'] as num).toInt())).toList();

  final _daTraLoi = <int>{};
  List<Map> _yeuCau(Map d) => (d['yeuCauAI'] is List ? d['yeuCauAI'] as List : const []).whereType<Map>()
      .where((y) => y['id'] is num && !_daTraLoi.contains((y['id'] as num).toInt())).toList();

  Future<void> _traLoiAI(Map y, bool ok) async {
    final id = (y['id'] as num).toInt(), tb = ScaffoldMessenger.of(context);
    HapticFeedback.lightImpact();
    setState(() => _daTraLoi.add(id));
    try {
      await ApiRelic.i.traLoiYeuCauAI(id, ok);
      await _tai();
      tb.showSnackBar(SnackBar(content: Text(tr(ok ? 'Đã làm theo yêu cầu' : 'Đã bỏ yêu cầu')), duration: const Duration(seconds: 8),
        action: SnackBarAction(label: tr('Hoàn tác'), onPressed: () async { await ApiRelic.i.hoanTacYeuCauAI(id).catchError((_) {}); if (mounted) setState(() => _daTraLoi.remove(id)); await _tai(); })));
    } on LoiRelic catch (e) {
      if (!mounted) return;
      setState(() => _daTraLoi.remove(id));
      tb.showSnackBar(SnackBar(content: Text(e.chu)));
    }
  }

  Future<void> _camKet(Map h, bool ok) async {
    final id = (h['id'] as num).toInt(), tb = ScaffoldMessenger.of(context);
    HapticFeedback.lightImpact();
    setState(() => _daXuLy.add(id));
    try {
      await ApiRelic.i.camKet(id, ok);
      await _tai();
      tb.showSnackBar(SnackBar(content: Text(tr(ok ? 'Đã thêm vào việc đang mở' : 'Đã bỏ việc đề xuất')), duration: const Duration(seconds: 8),
        action: SnackBarAction(label: tr('Hoàn tác'), onPressed: () async { await ApiRelic.i.hoanTacCamKet(id).catchError((_) {}); if (mounted) setState(() => _daXuLy.remove(id)); await _tai(); })));
    } on LoiRelic catch (e) {
      if (!mounted) return;
      setState(() => _daXuLy.remove(id));
      tb.showSnackBar(SnackBar(content: Text(e.chu)));
    }
  }

  static const _thu = ['Thứ Hai', 'Thứ Ba', 'Thứ Tư', 'Thứ Năm', 'Thứ Sáu', 'Thứ Bảy', 'Chủ nhật'];
  static const _thuEn = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
  static const _thangEn = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  static String _tenNgay(DateTime t) => nn('${_thu[t.weekday - 1]}, ${t.day} tháng ${t.month}', '${_thuEn[t.weekday - 1]}, ${t.day} ${_thangEn[t.month - 1]}');
}

class _DongYeuCau extends StatelessWidget {
  const _DongYeuCau({required this.y, required this.onChon});
  final Map y;
  final void Function(bool) onChon;
  static const _muon = {'huy_nhac': ('muốn huỷ nhắc', 'wants to cancel the reminder'), 'xong_viec': ('muốn đánh dấu xong', 'wants to mark done'), 'ghi_nho': ('muốn Relic nhớ', 'wants Relic to remember')};
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme, m = _muon['${y['loai']}'] ?? ('', ''), luc = docLuc(y['luc_nhac']);
    return _Dong(child: Row(children: [
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('${y['ten_ai'] ?? 'AI'} ${nn(m.$1, m.$2)}: ${y['viec'] ?? ''}', maxLines: 3, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
        if (luc != null) Padding(padding: const EdgeInsets.only(top: 2), child: Text('${luc.day}/${luc.month} ${luc.hour.toString().padLeft(2, '0')}:${luc.minute.toString().padLeft(2, '0')}', style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13))),
      ])),
      const SizedBox(width: 8),
      FilledButton(onPressed: () => onChon(true), style: FilledButton.styleFrom(minimumSize: const Size(0, 36), padding: const EdgeInsets.symmetric(horizontal: 14)), child: const Text('Xác nhận')),
      TextButton(onPressed: () => onChon(false), style: TextButton.styleFrom(minimumSize: const Size(0, 36)), child: const Text('Bỏ')),
    ]));
  }
}

class _DongDeXuat extends StatelessWidget {
  const _DongDeXuat({required this.h, required this.onChon});
  final Map h;
  final void Function(bool) onChon;
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final ai = '${h['ai_hua'] ?? ''}', cho = '${h['cho_ai'] ?? ''}', han = docLuc(h['han']), nguon = '${h['nguon'] ?? ''}';
    final tu = nguon == 'tin nhắn' ? nn('Từ tin nhắn', 'From chat') : nguon.startsWith('AI: ') ? '${nn('Từ', 'From')} ${nguon.substring(4)}' : '';
    final phu = [ai.isEmpty ? nn('Chưa rõ ai làm', 'Owner unclear') : ai, if (cho.isNotEmpty && cho != 'Bạn' && cho != 'You') '→ $cho', han != null ? '· ${nn('hạn', 'due')} ${han.day}/${han.month}' : nn('· chưa có hạn', '· no due date'), if (tu.isNotEmpty) '· $tu'].join(' ');
    return _Dong(child: Row(children: [
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('${h['noi_dung'] ?? ''}', maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
        if (phu.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 2), child: Text(phu, style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13))),
      ])),
      const SizedBox(width: 8),
      FilledButton(onPressed: () => onChon(true), style: FilledButton.styleFrom(minimumSize: const Size(0, 36), padding: const EdgeInsets.symmetric(horizontal: 14)), child: const Text('Xác nhận')),
      TextButton(onPressed: () => onChon(false), style: TextButton.styleFrom(minimumSize: const Size(0, 36)), child: const Text('Bỏ')),
    ]));
  }
}

class _Dong extends StatelessWidget {
  const _Dong({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: Theme.of(context).colorScheme.outline))),
      child: child);
}

class _NhanNhom extends StatelessWidget {
  const _NhanNhom(this.chu, this.so);
  final String chu;
  final int so;
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.fromLTRB(0, 22, 0, 2),
      child: Text('$chu  $so', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 13, fontWeight: FontWeight.w600)));
}

class _DongViec extends StatefulWidget {
  const _DongViec({required this.m, required this.onXong, required this.onChon, this.hienNgay = false});
  final MucNgay m;
  final VoidCallback onXong;
  final void Function(String) onChon;
  final bool hienNgay;
  @override
  State<_DongViec> createState() => _DongViecState();
}

class _DongViecState extends State<_DongViec> {
  bool _mo = false;
  MucNgay get m => widget.m;
  bool get hienNgay => widget.hienNgay;
  void _moBanGhi() => Navigator.of(context).push(MaterialPageRoute(builder: (_) => ChiTietBanGhi(id: m.banGhi!, giay: m.giayGoc)));

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme, onXong = widget.onXong, onChon = widget.onChon;
    final now = DateTime.now(), tre = !m.xong && m.luc.isBefore(now);
    final sap = !m.xong && !tre && m.coGio && m.luc.difference(now) <= const Duration(hours: 2);
    final mauHan = tre ? MauRelic.quaHan : sap ? MauRelic.sapToi : null;
    final tat = MediaQuery.of(context).disableAnimations;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: m.xong ? 1 : 0), duration: tat ? Duration.zero : ChuanChuyenDong.vua * 2,
      builder: (_, t, child) {
        final thu = ChuanChuyenDong.cong.transform(((t - .5) * 2).clamp(0.0, 1.0));
        return ClipRect(child: Align(alignment: Alignment.topCenter, heightFactor: 1 - thu, child: Opacity(opacity: 1 - thu * .9, child: child)));
      },
      child: _Dong(child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Semantics(button: true, label: tr(m.xong ? 'Đã xong' : 'Đánh dấu xong'),
          child: InkResponse(onTap: m.xong ? null : onXong, radius: 22, child: SizedBox(width: 44, height: 44, child: Align(alignment: const Alignment(-.4, -.55), child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: m.xong ? 1 : 0), duration: tat ? Duration.zero : ChuanChuyenDong.vua,
            builder: (_, t, child) => Transform.scale(scale: 1 - .1 * math.sin(math.pi * t), child: child),
            child: AnimatedContainer(
            duration: tat ? Duration.zero : ChuanChuyenDong.nhanh, curve: ChuanChuyenDong.cong, width: 26, height: 26,
            decoration: BoxDecoration(shape: BoxShape.circle, color: m.xong ? cs.onSurface : Colors.transparent, border: Border.all(color: cs.onSurface, width: 1.6)),
            child: m.xong ? Icon(Icons.check, size: 16, color: cs.surface) : null)))))),
        const SizedBox(width: 2),
        Expanded(child: Semantics(button: true, expanded: _mo, onTapHint: _mo ? 'Thu gọn' : 'Mở', child: InkWell(
          key: ValueKey('mo-viec-${m.loai}${m.id}'),
          onTap: () => setState(() => _mo = !_mo), borderRadius: BorderRadius.circular(8),
          child: Padding(padding: const EdgeInsets.only(top: 3), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (m.coGio || hienNgay) Text('${hienNgay && !homNayLa(m.luc) ? nhanLuc(m.luc, coGio: m.coGio) : m.coGio ? gioPhut(m.luc) : ''}  ',
                style: TextStyle(fontWeight: FontWeight.w600, color: mauHan ?? cs.onSurface)),
            Expanded(child: Text(m.tieuDe, maxLines: _mo ? null : 2, overflow: _mo ? null : TextOverflow.ellipsis,
                style: TextStyle(fontWeight: FontWeight.w500, decoration: m.xong ? TextDecoration.lineThrough : null))),
          ]),
          if (m.phu != null || m.aiSua != null || ((tre || sap) && !hienNgay)) Padding(padding: const EdgeInsets.only(top: 4),
              child: Text([if (tre && !hienNgay) 'Đã quá giờ', if (sap) 'Sắp tới hạn', ?m.phu, if (m.aiSua != null) nn('do AI ${m.aiSua}', 'by ${m.aiSua}')].join(' · '), style: TextStyle(color: mauHan ?? cs.onSurfaceVariant, fontSize: 13))),
          if (coSoTien(m.tieuDe)) const DongSoTien(),
          if (m.cauGoc != null) Padding(padding: const EdgeInsets.only(top: 4), child: InkWell(
            onTap: m.banGhi == null ? null : _moBanGhi,
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              if (m.banGhi != null && m.giayGoc != null) Padding(padding: const EdgeInsets.only(right: 4), child: Icon(Icons.play_arrow, size: 16, color: cs.onSurfaceVariant, semanticLabel: tr('Nghe lại đoạn gốc'))),
              Expanded(child: Text('"${m.cauGoc}"', maxLines: _mo ? null : 2, overflow: _mo ? null : TextOverflow.ellipsis, style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13, fontStyle: FontStyle.italic))),
            ]))),
          AnimatedSize(duration: MediaQuery.of(context).disableAnimations ? Duration.zero : ChuanChuyenDong.vua, curve: ChuanChuyenDong.cong, alignment: Alignment.topLeft,
            child: !_mo || m.xong ? const SizedBox(width: double.infinity) : Padding(padding: const EdgeInsets.only(top: 8), child: Wrap(spacing: 8, runSpacing: 4, children: [
              if (m.aiBo) OutlinedButton(onPressed: () => onChon('hoan_tac_ai'), child: const Text('Hoàn tác')),
              OutlinedButton(onPressed: () => onChon('gio'), child: const Text('+1 giờ')),
              OutlinedButton(onPressed: () => onChon('mai'), child: const Text('+1 ngày')),
              OutlinedButton(onPressed: () => onChon('sua'), child: const Text('Sửa')),
              OutlinedButton(onPressed: () => onChon('hoi'), child: const Text('Hỏi Relic')),
              if (m.coGio) OutlinedButton(onPressed: () => onChon('lich'), child: const Text('Google Calendar')),
              if (m.banGhi != null) TextButton(onPressed: _moBanGhi, child: Text(nn('Bản ghi #${m.banGhi}', 'Recording #${m.banGhi}'))),
            ]))),
        ]))))),
        if (!m.xong) PopupMenuButton<String>(
          tooltip: tr('Thêm thao tác'), icon: Icon(Icons.more_horiz, color: cs.onSurfaceVariant), onSelected: onChon,
          itemBuilder: (_) => [
            const PopupMenuItem(value: 'gio', child: Text('+1 giờ')),
            const PopupMenuItem(value: 'mai', child: Text('+1 ngày')),
            const PopupMenuItem(value: 'sua', child: Text('Sửa')),
            const PopupMenuItem(value: 'hoi', child: Text('Hỏi Relic')),
            if (m.coGio) const PopupMenuItem(value: 'lich', child: Text('Google Calendar')),
          ],
        ),
      ])),
    );
  }
}

class _ViecVuaNho extends StatefulWidget {
  const _ViecVuaNho();
  @override
  State<_ViecVuaNho> createState() => _ViecVuaNhoState();
}

class _ViecVuaNhoState extends State<_ViecVuaNho> {
  late final Future<List<Map>> _ds = ApiRelic.i.dsTacVu().catchError((_) => <Map>[]);
  static const _nhan = {'SUCCEEDED': 'Xong', 'NEEDS_INPUT': 'Relic cần bạn trả lời', 'RUNNING': 'Đang làm', 'FAILED': 'Chưa làm được'};

  @override
  Widget build(BuildContext context) => FutureBuilder<List<Map>>(
        future: _ds,
        builder: (context, s) {
          final cs = Theme.of(context).colorScheme;
          final homNay = DateTime.now().toString().substring(0, 10);
          final ds = (s.data ?? const <Map>[]).where((t) => _nhan.containsKey(t['trang_thai']) && '${t['luc_tao'] ?? ''}'.startsWith(homNay)
              && '${t['cau_lenh'] ?? ''}'.isNotEmpty && !'${t['cau_lenh']}'.endsWith('lệnh giọng nói')).take(3).toList();
          if (ds.isEmpty) return const SizedBox.shrink();
          return Container(
            margin: const EdgeInsets.only(top: 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(border: Border.all(color: cs.outlineVariant), borderRadius: BorderRadius.circular(14)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Việc vừa nhờ Relic', style: TextStyle(fontWeight: FontWeight.w600)),
              for (final t in ds) Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('${t['cau_lenh']}', style: const TextStyle(fontWeight: FontWeight.w500)),
                  Text('${_nhan[t['trang_thai']]} · ${'${t['luc_tao'] ?? ''}'.length >= 16 ? '${t['luc_tao']}'.substring(11, 16) : ''}', style: TextStyle(color: cs.onSurfaceVariant, fontSize: 12)),
                  for (final x in (t['tin'] is List ? t['tin'] as List : const []).whereType<Map>())
                    if ('${x['chu'] ?? ''}'.isNotEmpty && !'${x['chu']}'.startsWith('🎤'))
                      if (RegExp(r'^(?:✍️ )?(?:Tin nhắn gửi |Message for |Tin nhắn soạn sẵn|Draft message)[^\n]*\n\n([\s\S]+)$').firstMatch('${x['chu']}') case final m?)
                        Padding(padding: const EdgeInsets.only(top: 6), child: KhoiTin(chu: m[1]!))
                      else
                        Padding(padding: const EdgeInsets.only(top: 4), child: Text('${x['chu']}'.replaceAll('**', ''), style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13))),
                ]),
              ),
            ]),
          );
        },
      );
}
