import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart' hide Text, InputDecoration;
import 'ngon_ngu.dart';
import 'them_tinh_nang.dart';
import 'thu_truoc.dart';
import 'package:just_audio/just_audio.dart';
import 'api.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'url_am.dart' if (dart.library.js_interop) 'url_am_web.dart';
import 'cong_cu.dart' show xuatExcel, moSoanTinSauHop, moTinNhom;
import 'giao_dien.dart';
import 'hom_nay.dart' show docLuc;
import 'nhom_ai.dart' show hoiChac, baoNhanh;
import 'thong_bao.dart';
import 'may/dich_vu_the.dart';

String _ngayGio(dynamic v) {
  final t = docLuc(v);
  if (t == null) return '';
  String h(int x) => x.toString().padLeft(2, '0');
  return '${h(t.day)}/${h(t.month)} · ${h(t.hour)}:${h(t.minute)}';
}

const _coDau = 'àáạảãâầấậẩẫăằắặẳẵèéẹẻẽêềếệểễìíịỉĩòóọỏõôồốộổỗơờớợởỡùúụủũưừứựửữỳýỵỷỹđ';
const _khongDau = 'aaaaaaaaaaaaaaaaaeeeeeeeeeeeiiiiiooooooooooooooooouuuuuuuuuuuyyyyyd';
String boDau(String s) => String.fromCharCodes(s.split('').map((c) {
      final t = c.toLowerCase(), l = t.length == 1 ? t : c, i = _coDau.indexOf(l);
      return (i < 0 ? l : _khongDau[i]).codeUnitAt(0);
    }));

List<int> viTriKhop(String chu, String tim) {
  final q = boDau(tim.trim());
  if (q.isEmpty) return const [];
  final t = boDau(chu), ra = <int>[];
  for (var i = t.indexOf(q); i >= 0; i = t.indexOf(q, i + q.length)) { ra.add(i); }
  return ra;
}

String gioDong(int g) {
  String h(int v) => v.toString().padLeft(2, '0');
  return g >= 3600 ? '${g ~/ 3600}:${h(g % 3600 ~/ 60)}:${h(g % 60)}' : '${h(g ~/ 60)}:${h(g % 60)}';
}

String nhanTocDo(double v) => '${v == v.roundToDouble() ? v.toInt() : v}x';

String thoiLuongNgan(dynamic giay) {
  final g = giay is num ? giay.toInt() : 0;
  if (g <= 0) return '';
  if (g < 60) return '${g}s';
  if (g < 3600) return '${(g / 60).round()}m';
  return '${g ~/ 3600}h${((g % 3600) / 60).round().toString().padLeft(2, '0')}';
}

String _thoiLuong(dynamic giay) {
  final g = giay is num ? giay.toInt() : 0;
  if (g <= 0) return '';
  if (g < 60) return '$g giây';
  final tong = (g / 60).round(), h = tong ~/ 60, p = tong % 60;
  if (h == 0) return '$p phút';
  return p == 0 ? '$h giờ' : '$h giờ $p phút';
}

class DanhSachBanGhi extends StatefulWidget {
  const DanhSachBanGhi({super.key});
  @override
  State<DanhSachBanGhi> createState() => _DanhSachBanGhiState();
}

class _DanhSachBanGhiState extends State<DanhSachBanGhi> {
  List<Map>? _ds;
  String? _loi;
  String _tim = '';
  String? _thuMuc;
  List<Map> _thuMucDs = const [];
  int _soRac = 0;
  int _tong = 0;
  bool _dangTai = false;
  List<Map> _timMayChu = const [];
  Timer? _hen;
  Set<int>? _chon;

  Future<void> _xoaChon() async {
    final ids = _chon!.toList(), tb = ScaffoldMessenger.of(context);
    if (ids.isEmpty) return;
    final ok = await moHop<bool>(context: context, builder: (c) => AlertDialog(
      title: Text(nn('Bỏ ${ids.length} bản ghi vào thùng rác?', 'Move ${ids.length} recordings to Trash?')),
      content: const Text('Bạn khôi phục được trong Thùng rác trong 30 ngày.'),
      actions: [TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Huỷ')), FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Bỏ vào thùng rác'))]));
    if (ok != true) return;
    var loi = 0;
    for (final id in ids) {
      try { await ApiRelic.i.xoaBanGhi(id); } on LoiRelic { loi++; }
    }
    setState(() => _chon = null);
    tb.showSnackBar(SnackBar(persist: false,
      content: Text(loi > 0 ? 'Còn $loi bản ghi chưa xoá được, thử lại sau nha.' : nn('Đã bỏ ${ids.length} bản ghi vào thùng rác.', 'Moved ${ids.length} recordings to Trash.')),
      duration: const Duration(seconds: 7),
      action: loi < ids.length ? SnackBarAction(label: 'Hoàn tác', onPressed: () async { for (final id in ids) { await ApiRelic.i.khoiPhucBanGhi(id).catchError((_) {}); } await _tai(); }) : null,
    ));
    await _tai();
  }

  @override
  void dispose() { _hen?.cancel(); lamMoiAction.removeListener(_tai); super.dispose(); }

  int get _idNhoNhat => _ds!.map((b) => b['id'] is num ? (b['id'] as num).toInt() : 1 << 31).fold(1 << 31, (a, b) => a < b ? a : b);

  Future<void> _xemThem() async {
    setState(() => _dangTai = true);
    try {
      final kq = await ApiRelic.i.dsBanGhi(_idNhoNhat);
      final co = _ds!.map((b) => b['id']).toSet();
      setState(() { _ds = [..._ds!, ...kq.ds.where((b) => !co.contains(b['id']))]; if (!kq.conNua) _tong = _ds!.length; });
    } on LoiRelic catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.chu)));
    } finally {
      if (mounted) setState(() => _dangTai = false);
    }
  }

  void _doiTim(String v) {
    setState(() { _tim = v; _timMayChu = const []; });
    _hen?.cancel();
    if (v.trim().length < 2 || _tong <= (_ds?.length ?? 0)) return;
    _hen = Timer(const Duration(milliseconds: 350), () async {
      final kq = await ApiRelic.i.timBanGhi(v).catchError((_) => <Map>[]);
      if (mounted && _tim == v) setState(() => _timMayChu = kq);
    });
  }


  @override
  void initState() { super.initState(); _tai(); lamMoiAction.addListener(_tai); }

  int? _idThuMuc(String ten) { for (final t in _thuMucDs) { if ('${t['ten']}' == ten && t['id'] is num) return (t['id'] as num).toInt(); } return null; }
  Future<void> _taoThuMuc() async {
    final t = await hoiChu(context, 'Thư mục mới', goiY: 'Tên thư mục', nut: 'Tạo');
    if (t == null || t.trim().isEmpty || !mounted) return;
    try { final d = await ApiRelic.i.taoThuMuc(t.trim()); await _tai(); final m = d['thu_muc']; if (mounted && m is Map) setState(() => _thuMuc = '${m['ten']}'); } on LoiRelic catch (e) { if (mounted) baoNhanh(context, e.chu); }
  }
  Future<void> _doiTenThuMuc(String ten) async {
    final id = _idThuMuc(ten); if (id == null) return;
    final t = await hoiChu(context, 'Đổi tên thư mục', dau: ten, nut: 'Đổi tên');
    if (t == null || t.trim().isEmpty || t.trim() == ten || !mounted) return;
    try { final d = await ApiRelic.i.doiTenThuMuc(id, t.trim()); await _tai(); final m = d['thu_muc']; if (mounted && m is Map) setState(() => _thuMuc = '${m['ten']}'); } on LoiRelic catch (e) { if (mounted) baoNhanh(context, e.chu); }
  }
  Future<void> _xoaThuMuc(String ten) async {
    final id = _idThuMuc(ten); if (id == null) return;
    if (!await hoiChac(context, nn('Xoá thư mục "$ten"?', 'Delete the folder "$ten"?'), nn('Bản ghi vẫn còn, chuyển về Tất cả bản ghi.', 'Its recordings stay and move back to All recordings.'), 'Xoá thư mục') || !mounted) return;
    try { await ApiRelic.i.xoaThuMuc(id); if (mounted) setState(() => _thuMuc = null); await _tai(); } on LoiRelic catch (e) { if (mounted) baoNhanh(context, e.chu); }
  }

  Future<void> _tai() async {
    try {
      final d = await ApiRelic.i.tongQuan();
      final tk = d['thongKe'] is Map ? d['thongKe'] as Map : const {};
      if (mounted) setState(() { _ds = (d['banGhi'] is List ? d['banGhi'] as List : const []).whereType<Map>().toList(); _thuMucDs = (d['thu_muc'] is List ? d['thu_muc'] as List : const []).whereType<Map>().toList(); _soRac = (d['thung_rac'] ?? d['thungRac']) is List ? ((d['thung_rac'] ?? d['thungRac']) as List).length : 0; _tong = tk['so'] is num ? (tk['so'] as num).toInt() : 0; _loi = null; });
      if (mounted) unawaited(baoBienBanMoi(context, d));
    } on LoiRelic catch (e) {
      if (mounted) setState(() => _loi = e.chu);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    if (_ds == null) return _loi == null ? const Center(child: LogoTho(rong: 56)) : LoiTai(chu: _loi!, thuLai: () { setState(() => _loi = null); _tai(); });
    final q = _tim.toLowerCase();
    final thuMuc = _thuMucDs.isNotEmpty ? [for (final t in _thuMucDs) '${t['ten']}'] : ({for (final b in _ds!) if ('${b['thu_muc'] ?? ''}'.isNotEmpty) '${b['thu_muc']}'}.toList()..sort());
    final loc = thuMuc.contains(_thuMuc) ? _thuMuc : null;
    bool hop(Map b) => loc == null || '${b['thu_muc'] ?? ''}' == loc;
    final ds = _ds!.where((b) => hop(b) && (q.isEmpty || '${b['tieu_de'] ?? ''}'.toLowerCase().contains(q))).toList();
    final daCo = ds.map((b) => b['id']).toSet();
    ds.addAll(_timMayChu.where((b) => hop(b) && !daCo.contains(b['id'])));
    return RefreshIndicator(
      onRefresh: _tai,
      child: ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 24), children: [
        Row(children: [
          const Expanded(child: Text('Record', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600, letterSpacing: -.4))),
          TextButton(onPressed: () => setState(() => _chon = _chon == null ? <int>{} : null), child: Text(_chon == null ? 'Chọn' : 'Xong')),
          PopupMenuButton<String>(
            tooltip: tr('Thêm'), icon: const Icon(Icons.more_horiz),
            onSelected: (v) => v == 'rac' ? Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ManThungRac())).then((_) => _tai()) : xuatExcel(context, 'ban-ghi'),
            itemBuilder: (_) => [
              const PopupMenuItem(value: 'xuat', child: Text('Xuất danh sách')),
              PopupMenuItem(value: 'rac', child: Text(_soRac > 0 ? '${tr('Thùng rác')} $_soRac' : tr('Thùng rác'))),
            ],
          ),
        ]),
        Align(alignment: Alignment.centerLeft, child: PopupMenuButton<String>(
          tooltip: tr('Chọn thư mục'),
          onSelected: (v) => v == '__moi' ? _taoThuMuc() : setState(() => _thuMuc = v.isEmpty ? null : v),
          itemBuilder: (_) => [
            PopupMenuItem<String>(value: '', child: Row(children: [const Expanded(child: Text('Tất cả bản ghi')), Text('${_ds!.length}')])),
            for (final t in thuMuc) PopupMenuItem<String>(value: t, child: Row(children: [Expanded(child: Text.rich(TextSpan(text: t))), Text('${_ds!.where((b) => '${b['thu_muc'] ?? ''}' == t).length}')])),
            const PopupMenuDivider(),
            const PopupMenuItem<String>(value: '__moi', child: Text('Thư mục mới')),
          ],
          child: Padding(padding: const EdgeInsets.symmetric(vertical: 12), child: Row(mainAxisSize: MainAxisSize.min, children: [
            loc == null ? const Text('Tất cả bản ghi', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)) : Text.rich(TextSpan(text: loc), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
            const Icon(Icons.expand_more, size: 20),
          ])),
        )),
        if (loc != null) Row(children: [
          TextButton(onPressed: () => _doiTenThuMuc(loc), child: const Text('Đổi tên')),
          TextButton(onPressed: () => _xoaThuMuc(loc), child: const Text('Xoá thư mục')),
        ]),
        ListenableBuilder(listenable: DichVuThe.i, builder: (_, _) {
          final t = DichVuThe.i.tienDo;
          if (t == null) return const SizedBox.shrink();
          final (xong, tong) = t;
          return Padding(padding: const EdgeInsets.only(top: 4), child: Semantics(liveRegion: true, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(xong < tong ? nn('Đang lấy ${xong + 1}/$tong từ thẻ', 'Getting ${xong + 1}/$tong from the card') : nn('Đã lấy $tong bản ghi từ thẻ', 'Got $tong recording${tong > 1 ? 's' : ''} from the card'),
                style: TextStyle(color: cs.onSurfaceVariant, fontSize: 14)),
            const SizedBox(height: 6),
            ClipRRect(borderRadius: BorderRadius.circular(3), child: TweenAnimationBuilder<double>(tween: Tween(end: xong / tong), duration: ChuanChuyenDong.vua, curve: ChuanChuyenDong.cong,
                builder: (_, v, _) => LinearProgressIndicator(value: v, minHeight: 3, backgroundColor: cs.outlineVariant, color: cs.onSurface))),
          ])));
        }),
        const SizedBox(height: 12),
        TextField(onChanged: _doiTim, decoration: const InputDecoration(hintText: 'Tìm bản ghi', prefixIcon: Icon(Icons.search))),
        const SizedBox(height: 8),
        if (_chon != null) Container(
          margin: const EdgeInsets.only(bottom: 4),
          padding: const EdgeInsets.fromLTRB(14, 4, 6, 4),
          decoration: BoxDecoration(border: Border.all(color: cs.onSurface), borderRadius: BorderRadius.circular(14)),
          child: Row(children: [
            Expanded(child: Text(_chon!.isEmpty ? 'Chạm bản ghi để chọn' : 'Đã chọn ${_chon!.length}', style: const TextStyle(fontWeight: FontWeight.w600))),
            TextButton(onPressed: () {
              final ids = ds.where((b) => b['id'] is num).map((b) => (b['id'] as num).toInt()).toSet();
              setState(() => _chon = _chon!.containsAll(ids) ? <int>{} : ids);
            }, child: const Text('Chọn tất cả')),
            TextButton(onPressed: _chon!.isEmpty ? null : _xoaChon, style: TextButton.styleFrom(foregroundColor: const Color(0xFFC2410C)), child: const Text('Bỏ vào thùng rác')),
          ]),
        ),
        if (ds.isEmpty) Padding(padding: const EdgeInsets.symmetric(vertical: 32),
            child: Text(_ds!.isEmpty ? 'Chưa có bản ghi nào. Bấm nút trên thẻ Relic khi bắt đầu họp, rồi cắm dây hoặc kết nối Bluetooth.' : 'Không thấy bản ghi nào khớp.',
                textAlign: TextAlign.center, style: TextStyle(color: cs.onSurfaceVariant))),
        for (final b in ds) InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: b['id'] is num && _chon != null ? () => setState(() { final id = (b['id'] as num).toInt(); _chon!.contains(id) ? _chon!.remove(id) : _chon!.add(id); }) : b['id'] is num ? () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => ChiTietBanGhi(id: (b['id'] as num).toInt()))).then((_) => _tai()) : null,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
            decoration: BoxDecoration(border: Border(bottom: BorderSide(color: cs.outline))),
            child: Row(children: [
              if (_chon != null) Padding(padding: const EdgeInsets.only(right: 8), child: Icon(_chon!.contains(b['id']) ? Icons.check_box : Icons.check_box_outline_blank, color: cs.onSurface)),
              _KhoiNgay(luc: b['luc']),
              const SizedBox(width: 14),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Hero(tag: 'bg-tieu-${b['id']}', child: Material(type: MaterialType.transparency,
                    child: Text('${b['tieu_de'] ?? 'Bản ghi'}', maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)))),
                const SizedBox(height: 4),
                Text([_ngayGio(b['luc']).split(' · ').last, thoiLuongNgan(b['thoi_luong'])].where((x) => x.isNotEmpty).join('  ·  '),
                    style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13)),
              ])),
              if (_chon == null && b['id'] is num) IconButton(tooltip: tr('Tuỳ chọn'), icon: Icon(Icons.more_horiz, color: cs.onSurfaceVariant),
                  onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => ChiTietBanGhi(id: (b['id'] as num).toInt()))).then((_) => _tai())),
            ]),
          ),
        ),
        if (q.isEmpty && _tong > _ds!.length) Padding(padding: const EdgeInsets.only(top: 12),
            child: OutlinedButton(onPressed: _dangTai ? null : _xemThem, child: Text(_dangTai ? 'Đang tải…' : 'Xem thêm (${_tong - _ds!.length})'))),
      ]),
    );
  }
}

final banGhiDangMo = ValueNotifier<int?>(null);

class ChiTietBanGhi extends StatefulWidget {
  const ChiTietBanGhi({super.key, required this.id, this.giay});
  final int id;
  final int? giay;
  @override
  State<ChiTietBanGhi> createState() => _ChiTietBanGhiState();
}

class _ChiTietBanGhiState extends State<ChiTietBanGhi> {
  Map? _b;
  String? _loi;
  bool _chuSoDo = false;
  AudioPlayer? _phat;
  double _tocDo = 1;
  final _kTom = GlobalKey(), _kChep = GlobalKey(), _kSoDo = GlobalKey();
  final _moRong = ExpansibleController();
  final _blobAm = <Uri>[];
  final _daNhacChot = <String>{};
  int? _truoc;
  int _lanViec = 0;

  Future<void> _boHetViec() async {
    final m = ScaffoldMessenger.of(context);
    final d = await ApiRelic.i.boHetViec(widget.id).catchError((e) => <String, dynamic>{'chu': '$e'});
    if (!mounted) return;
    setState(() => _lanViec++);
    final so = d['so'] is num ? (d['so'] as num).toInt() : 0;
    m.showSnackBar(SnackBar(content: Text(so > 0 ? '${d['chu']}' : tr('Bản ghi này không có việc nào để bỏ.')), duration: const Duration(seconds: 8),
      action: so > 0 ? SnackBarAction(label: tr('Hoàn tác'), onPressed: () async { await ApiRelic.i.hoanTacBoHetViec(widget.id).catchError((_) {}); if (mounted) setState(() => _lanViec++); }) : null));
  }

  @override
  void initState() { super.initState(); _truoc = banGhiDangMo.value; banGhiDangMo.value = widget.id; _tai(); ApiRelic.i.tocDoPhat().then((v) { if (mounted) setState(() => _tocDo = v); }); }

  Future<void> _datTocDo(double v) async {
    setState(() => _tocDo = v);
    await _phat?.setSpeed(v);
    await ApiRelic.i.datTocDoPhat(v);
  }

  void _den(GlobalKey k, {bool moRong = false}) {
    if (moRong && !_moRong.isExpanded) _moRong.expand();
    Future.delayed(moRong ? const Duration(milliseconds: 260) : Duration.zero, () {
      final c = k.currentContext;
      if (c != null && c.mounted) Scrollable.ensureVisible(c, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
    });
  }

  Future<void> _nhacChot(String y) async {
    final tb = ScaffoldMessenger.of(context);
    final chuDe = y.split(RegExp(r'\s[(\[]')).first.replaceAll(RegExp(r'[\s:,.;]+$'), '');
    final mai = DateTime.now().add(const Duration(days: 1));
    String h(int x) => x.toString().padLeft(2, '0');
    try {
      await ApiRelic.i.luuSo('loi-hua', {'noi_dung': '${nn('Chốt', 'Decide')}: ${chuDe.length > 90 ? chuDe.substring(0, 90) : chuDe}', 'han': '${mai.year}-${h(mai.month)}-${h(mai.day)} 09:00'});
      if (mounted) setState(() => _daNhacChot.add(y));
      unawaited(ThongBao.lamMoiLich());
    } on LoiRelic catch (e) {
      tb.showSnackBar(SnackBar(content: Text(e.chu)));
    }
  }

  Future<void> _tai() => ApiRelic.i.banGhi(widget.id).then((b) {
        if (!mounted) return;
        setState(() => _b = b);
        if (widget.giay != null) _ngheTu(widget.giay!, goc: true);
      },
      onError: (e) { if (mounted) setState(() => _loi = e is LoiRelic ? e.chu : 'Chưa mở được bản ghi.'); });

  @override
  void dispose() { if (banGhiDangMo.value == widget.id) banGhiDangMo.value = _truoc; _phat?.dispose(); for (final u in _blobAm) { boUriAm(u); } super.dispose(); }

  Future<AudioPlayer?> _moPhat({bool goc = false}) async {
    if (_phat != null) return _phat;
    final a = ApiRelic.i.amBanGhi(widget.id), p = AudioPlayer();
    setState(() => _phat = p);
    try {
      final phan = _daiPhan();
      if (kIsWeb) {
        _blobAm.addAll([for (var i = 0; i < (phan.length > 1 ? phan.length : 1); i++) await ApiRelic.i.uriAmWeb(widget.id, phan: phan.length > 1 ? i : null, goc: goc)]);
        if (_blobAm.length > 1) { await p.setAudioSources([for (final u in _blobAm) AudioSource.uri(u)]); } else { await p.setAudioSource(AudioSource.uri(_blobAm.first)); }
      } else if (phan.length > 1) {
        await p.setAudioSources([for (var i = 0; i < phan.length; i++) AudioSource.uri(a.uri.replace(queryParameters: {'phan': '$i', if (goc) 'goc': '1'}), headers: a.dau.isEmpty ? null : a.dau)]);
      } else {
        await p.setAudioSource(AudioSource.uri(goc ? a.uri.replace(queryParameters: {'goc': '1'}) : a.uri, headers: a.dau.isEmpty ? null : a.dau));
      }
      await p.setSpeed(_tocDo);
      p.playerStateStream.listen((_) { if (mounted) setState(() {}); });
      return p;
    } catch (_) {
      await p.dispose();
      if (mounted) {
        setState(() => _phat = null);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Chưa phát được âm thanh. Kiểm tra mạng rồi thử lại.')));
      }
      return null;
    }
  }

  Future<void> _nghe() async {
    final p = await _moPhat();
    if (p == null) return;
    p.playing ? await p.pause() : unawaited(p.play());
  }

  List<int> _daiPhan() => [for (final x in (_b?['phan_am'] is List ? _b!['phan_am'] as List : const [])) if (x is Map && x['giay'] is num) (x['giay'] as num).round()];

  Future<void> _ngheTu(int giay, {bool goc = false}) async {
    final p = await _moPhat(goc: goc);
    if (p == null) return;
    final phan = _daiPhan();
    var i = 0, dau = 0;
    while (i < phan.length - 1 && dau + phan[i] <= giay) { dau += phan[i]; i++; }
    await p.seek(Duration(seconds: giay - dau), index: phan.length > 1 ? i : null);
    unawaited(p.play());
  }

  Future<void> _xoa() async {
    final nav = Navigator.of(context), tb = ScaffoldMessenger.of(context);
    final ok = await moHop<bool>(context: context, builder: (c) => AlertDialog(
      title: const Text('Bỏ bản ghi vào thùng rác?'), content: const Text('Bạn khôi phục được trong Thùng rác trong 30 ngày.'),
      actions: [TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Huỷ')), FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Bỏ vào thùng rác'))]));
    if (ok != true) return;
    try {
      final id = widget.id;
      await ApiRelic.i.xoaBanGhi(id);
      nav.pop(true);
      tb.showSnackBar(SnackBar(persist: false, content: const Text('Đã bỏ vào thùng rác.'), duration: const Duration(seconds: 7),
          action: SnackBarAction(label: 'Hoàn tác', onPressed: () => ApiRelic.i.khoiPhucBanGhi(id).catchError((_) {}))));
    } on LoiRelic catch (e) {
      tb.showSnackBar(SnackBar(content: Text(e.chu)));
    }
  }

  Future<void> _chiaSe() async {
    final tb = ScaffoldMessenger.of(context);
    final List<Map> nhom;
    try { nhom = await ApiRelic.i.dsNhom(); } on LoiRelic catch (e) { tb.showSnackBar(SnackBar(content: Text(e.chu))); return; }
    if (!mounted) return;
    if (nhom.isEmpty) { tb.showSnackBar(const SnackBar(content: Text('Bạn chưa ở nhóm nào. Tạo nhóm trong mục lục → Nhóm.'))); return; }
    final dang = _b?['nhom_id'];
    final chon = await moBang<(int?,)>(context: context, showDragHandle: true, builder: (c) => SafeArea(child: Column(mainAxisSize: MainAxisSize.min, children: [
      const Padding(padding: EdgeInsets.fromLTRB(20, 0, 20, 8), child: Align(alignment: Alignment.centerLeft, child: Text('Chia sẻ cho nhóm', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)))),
      ListTile(leading: Icon(dang == null ? Icons.radio_button_checked : Icons.radio_button_off), title: const Text('Không chia sẻ'), onTap: () => Navigator.pop(c, (null,))),
      for (final n in nhom) ListTile(leading: Icon(dang == n['id'] ? Icons.radio_button_checked : Icons.radio_button_off), title: Text('${n['ten']}'), onTap: () => Navigator.pop(c, (n['id'] as int?,))),
    ])));
    if (chon == null) return;
    try {
      await ApiRelic.i.chiaSeBanGhi(widget.id, chon.$1);
      await _tai();
      tb.showSnackBar(SnackBar(content: Text(chon.$1 == null ? 'Đã thôi chia sẻ.' : 'Đã chia sẻ cho nhóm.')));
    } on LoiRelic catch (e) {
      tb.showSnackBar(SnackBar(content: Text(e.chu)));
    }
  }

  Future<void> _datTen(Map n, {String? goiY}) async {
    final tb = ScaffoldMessenger.of(context), nhan = '${n['nhan']}';
    final ten = goiY ?? await moHop<String>(context: context, builder: (_) => _HopTen(nhan: nhan, ten: n['ten'] == n['nhan'] ? '' : '${n['ten']}'));
    if (ten == null) return;
    try {
      await ApiRelic.i.datTenNguoi(widget.id, nhan, ten.trim());
      await _tai();
      tb.showSnackBar(SnackBar(content: Text(ten.trim().isEmpty ? 'Đã bỏ tên, giữ là $nhan.' : 'Đã đổi tên ở biên bản và việc theo dõi.')));
    } on LoiRelic catch (e) {
      tb.showSnackBar(SnackBar(content: Text(e.chu)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final b = _b;
    final cua = b?['la_cua_ban'] == true;
    final menu = b == null ? null : MenuBanGhi(b: b, taiLai: _tai,
        thuTruoc: cua ? () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => ManThuTruoc(id: widget.id))) : null,
        soanTin: cua ? () => moSoanTinSauHop(context, widget.id) : null,
        guiNhom: cua ? () => moTinNhom(context, widget.id) : null,
        chiaSeNhom: cua ? _chiaSe : null);
    final chiTiet = [if (b?['tach_giong'] == true && _nguoi(b!).isNotEmpty) 'Ai nói gì', if ('${b?['dan_y'] ?? ''}'.trim().isNotEmpty) 'Sơ đồ ý'];
    return Scaffold(
      appBar: AppBar(title: const Text('Record'), actions: [
        if (b?['la_cua_ban'] != false && b != null) IconButton(tooltip: tr('Bỏ vào thùng rác'), icon: const Icon(Icons.delete_outline), onPressed: _xoa),
        if (b?['la_cua_ban'] != false && menu != null) menu,
      ]),
      bottomNavigationBar: b == null ? null : Column(mainAxisSize: MainAxisSize.min, children: [
        if (_phat != null) _ThanhTua(p: _phat!, tocDo: _tocDo, datTocDo: _datTocDo, nghe: _nghe),
        _OHoiGhim(id: widget.id),
      ]),
      body: b == null
          ? (_loi == null ? const _KhungXuong() : LoiTai(chu: _loi!, thuLai: () { setState(() => _loi = null); _tai(); }))
          : SingleChildScrollView(padding: const EdgeInsets.fromLTRB(16, 0, 16, 32), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              if (_loi != null) DongDuLieuCu(thuLai: () { setState(() => _loi = null); _tai(); }),
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(child: Hero(tag: 'bg-tieu-${widget.id}', child: Material(type: MaterialType.transparency,
                    child: Text('${b['tieu_de'] ?? ''}', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w600, letterSpacing: -.4, height: 1.3))))),
                if (cua && menu != null) IconButton(tooltip: tr('Đổi tiêu đề'), icon: const Icon(Icons.edit_outlined, size: 20), onPressed: () => menu.chon(context, 'ten')),
              ]),
              const SizedBox(height: 6),
              Text([_ngayGio(b['luc']), _thoiLuong(b['thoi_luong']), if (_nguoi(b).length > 1) '${_nguoi(b).length} ${nn('người', 'people')}', if ('${b['ai_sua'] ?? ''}'.isNotEmpty) nn('do AI ${b['ai_sua']}', 'by ${b['ai_sua']}')].where((x) => x.isNotEmpty).join(' · '), style: TextStyle(color: cs.onSurfaceVariant)),
              Padding(padding: const EdgeInsets.only(top: 6), child: Wrap(spacing: 4, children: [
                TextButton(onPressed: () => _den(_kTom), child: const Text('Tóm tắt')),
                if ('${b['chep_loi'] ?? ''}'.trim().isNotEmpty) TextButton(onPressed: () => _den(_kChep), child: const Text('Lời chép')),
                if ('${b['dan_y'] ?? ''}'.trim().isNotEmpty) TextButton(onPressed: () => _den(_kSoDo, moRong: true), child: const Text('Sơ đồ ý')),
              ])),
              if (b['ai_bo'] == true) Container(
                margin: const EdgeInsets.only(top: 14), padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(border: Border.all(color: MauRelic.action), borderRadius: BorderRadius.circular(12)),
                child: Row(children: [
                  Expanded(child: Text(nn('Thay đổi gần nhất do AI ${b['ai_sua'] ?? 'AI'}.', 'Latest change by ${b['ai_sua'] ?? 'AI'}.'))),
                  TextButton(onPressed: () async {
                    final tb = ScaffoldMessenger.of(context);
                    try { await ApiRelic.i.hoanTacAI('ban_ghi', widget.id); await _tai(); } on LoiRelic catch (e) { tb.showSnackBar(SnackBar(content: Text(e.chu))); }
                  }, child: const Text('Hoàn tác')),
                ]),
              ),
              if (b['co_am'] == true) Padding(padding: const EdgeInsets.only(top: 14), child: OutlinedButton.icon(
                onPressed: _nghe,
                icon: Icon(_phat?.playing == true ? Icons.pause : Icons.play_arrow),
                label: Text(_phat?.playing == true ? 'Tạm dừng' : 'Nghe lại bản ghi'),
                style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(46), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
              )),
              if (b['tom_tat_cu'] == true && b['la_cua_ban'] == true) Container(
                margin: const EdgeInsets.only(top: 14), padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(border: Border.all(color: MauRelic.action), borderRadius: BorderRadius.circular(12)),
                child: Row(children: [
                  const Expanded(child: Text('Lời chép đã được sửa. Tóm tắt bên dưới có thể chưa khớp.')),
                  TextButton(onPressed: () async {
                    final tb = ScaffoldMessenger.of(context);
                    try { await ApiRelic.i.tomTatLai(widget.id); await _tai(); } on LoiRelic catch (e) { tb.showSnackBar(SnackBar(content: Text(e.chu))); }
                  }, child: const Text('Tóm tắt lại')),
                ]),
              ),
              _Muc(key: _kTom, 'Tóm tắt', Text('${b['tom_tat'] ?? ''}', style: const TextStyle(fontSize: 15, height: 1.6))),
              if (_yChinh(b, mo: false).isNotEmpty)
                _Muc('Ý chính', Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  for (final y in _yChinh(b, mo: false)) _Gach(y),
                ])),
              if (_yChinh(b, mo: true).isNotEmpty || _kiemSo(b).isNotEmpty)
                _Muc('Cần chốt', Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  for (final y in _yChinh(b, mo: true)) ...[
                    _Gach(y),
                    if (b['la_cua_ban'] == true) Padding(padding: const EdgeInsets.only(left: 15, bottom: 8), child: OutlinedButton(
                      onPressed: _daNhacChot.contains(y) ? null : () => _nhacChot(y),
                      child: Text(_daNhacChot.contains(y) ? 'Mai 9h Relic nhắc' : 'Nhắc mình chốt'))),
                  ],
                  for (final x in _kiemSo(b)) _KiemSo(x),
                ])),
              if (cua) _Muc('Việc cần làm', Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                ViecBanGhi(key: ValueKey(_lanViec), id: widget.id, goiY: [for (final v in (b['viec'] is List ? b['viec'] as List : const [])) if (v is Map) v], nghe: b['co_am'] == true ? (g) => _ngheTu(g, goc: true) : null),
                TextButton(onPressed: _boHetViec, child: Text(tr('Bỏ hết việc của bản ghi này'))),
              ]))
              else if (b['viec'] is List && (b['viec'] as List).isNotEmpty)
                _Muc('Việc cần làm', Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  for (final v in (b['viec'] as List).whereType<Map>())
                    _Gach('${v['viec'] ?? ''}${(v['nguoi'] ?? '') != '' ? ' — ${v['nguoi']}' : ''}${(v['han'] ?? '') != '' ? ' (${nn('hạn', 'due')} ${_ngayGio(v['han']).isEmpty ? v['han'] : _ngayGio(v['han'])})' : ''}'),
                ])),
              if (b['la_cua_ban'] == true) Align(alignment: Alignment.centerLeft, child: TextButton(onPressed: () => baoAISai(context, widget.id), child: const Text('Relic hiểu sai chỗ nào? Báo cho đội Relic'))),
              if ((b['tach_giong'] == true && _nguoi(b).isNotEmpty) || '${b['dan_y'] ?? ''}'.trim().isNotEmpty)
                Theme(data: Theme.of(context).copyWith(dividerColor: Colors.transparent), child: ExpansionTile(
                  controller: _moRong,
                  tilePadding: EdgeInsets.zero, childrenPadding: EdgeInsets.zero,
                  title: Text(chiTiet.map(tr).join(', '), style: TextStyle(fontSize: 14, color: cs.onSurfaceVariant)),
                  children: [
                    if (b['tach_giong'] == true && _nguoi(b).isNotEmpty)
                      _Muc('Ai nói gì', Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        for (final n in _nguoi(b)) _NguoiNoi(n: n, coAm: b['co_am'] == true, sua: b['la_cua_ban'] == true && n['nhan'] != null, nghe: _ngheTu, datTen: _datTen),
                      ])),
                    if ('${b['dan_y'] ?? ''}'.trim().isNotEmpty)
                      _Muc(key: _kSoDo, 'Sơ đồ ý', _chuSoDo ? SelectableText(danYChu('${b['dan_y']}'), style: const TextStyle(height: 1.7)) : CaySoDo(goc: '${b['tieu_de'] ?? ''}', danY: '${b['dan_y']}'),
                          them: TextButton(onPressed: () => setState(() => _chuSoDo = !_chuSoDo), child: Text(_chuSoDo ? 'Dạng cây' : 'Dạng chữ'))),
                  ],
                )),
              if ('${b['chep_loi'] ?? ''}'.trim().isNotEmpty)
                _Muc(key: _kChep, 'Lời chép', LoiChepDep(chu: chepCoTen(b), doan: b['doan'] is List ? b['doan'] as List : null, nghe: b['co_am'] == true ? (g) => _ngheTu(g) : null),
                    them: cua && menu != null ? Row(mainAxisSize: MainAxisSize.min, children: [
                      TextButton(onPressed: () => menu.chon(context, 'chep'), child: const Text('Sửa')),
                      TextButton(onPressed: () => menu.chon(context, 'thay'), child: const Text('Thay từ')),
                    ]) : null),
              if (cua && menu != null) Padding(padding: const EdgeInsets.only(top: 10), child: Wrap(alignment: WrapAlignment.center, spacing: 8, children: [
                TextButton(onPressed: () => menu.chon(context, 'tom'), child: const Text('Tóm tắt lại từ lời chép')),
                TextButton(onPressed: () => menu.chon(context, 'muc'), child: Text('${b['thu_muc'] ?? ''}'.isNotEmpty ? '${tr('Thư mục')}: ${b['thu_muc']}' : tr('Chuyển thư mục'))),
              ])),
            ].indexed.map((e) => _HienDan(thu: e.$1, child: e.$2)).toList())),
    );
  }
}

final _moBan = RegExp(r'^\s*(?:Mới bàn|Chưa chốt|Còn treo|Under discussion|Not decided|Undecided|Open|Pending)\s*:\s*', caseSensitive: false);

List<String> _yChinh(Map b, {required bool mo}) => (b['y_chinh'] is List ? b['y_chinh'] as List : const [])
    .map((y) => '$y').where((y) => _moBan.hasMatch(y) == mo).map((y) => y.replaceFirst(_moBan, '')).map((y) => y.isEmpty ? y : y[0].toUpperCase() + y.substring(1)).toList();

class _KhoiNgay extends StatelessWidget {
  const _KhoiNgay({required this.luc});
  final dynamic luc;
  static const _thangEn = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  @override
  Widget build(BuildContext context) {
    final t = docLuc(luc), cs = Theme.of(context).colorScheme;
    if (t == null) return const SizedBox(width: 44);
    return SizedBox(width: 44, child: Column(children: [
      Text('${t.day}', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600, height: 1, color: cs.onSurface, fontFeatures: const [FontFeature.tabularFigures()])),
      const SizedBox(height: 3),
      Text(nn('TH${t.month}', _thangEn[t.month - 1].toUpperCase()), style: TextStyle(fontSize: 11, letterSpacing: .6, color: cs.onSurfaceVariant)),
    ]));
  }
}

List<Map> _nguoi(Map b) => (b['nguoi_tham_gia'] is List ? b['nguoi_tham_gia'] as List : const []).whereType<Map>().toList();

String chepCoTen(Map b) {
  final ten = {for (final n in _nguoi(b)) if (n['nhan'] != null && n['ten'] != n['nhan']) '${n['nhan']}': '${n['ten']}'};
  return '${b['chep_loi'] ?? ''}'.replaceAllMapped(RegExp(r'^\[(Người \d+)\]', multiLine: true), (x) => ten.containsKey(x[1]) ? '[${ten[x[1]]}]' : x[0]!);
}

const _loaiBangChung = {'tu_gioi_thieu': 'tự giới thiệu', 'duoc_goi': 'được gọi tên rồi đáp lời', 'lenh_relic': 'ra lệnh cho Relic'};

class _NguoiNoi extends StatelessWidget {
  const _NguoiNoi({required this.n, required this.coAm, required this.sua, required this.nghe, required this.datTen});
  final Map n;
  final bool coAm, sua;
  final Future<void> Function(int giay) nghe;
  final Future<void> Function(Map n, {String? goiY}) datTen;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme, phu = TextStyle(color: cs.onSurfaceVariant, fontSize: 13, height: 1.45);
    final bc = n['bang_chung'] is Map ? n['bang_chung'] as Map : null, giay = bc?['giay'] is num ? (bc!['giay'] as num).toInt() : null;
    final goiY = '${n['goi_y'] ?? ''}', vaiTro = '${n['vai_tro'] ?? ''}', yKien = '${n['y_kien'] ?? ''}';
    return Padding(padding: const EdgeInsets.only(bottom: 12), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text.rich(TextSpan(children: [
          TextSpan(text: '${n['ten'] ?? ''}', style: const TextStyle(fontWeight: FontWeight.w600)),
          if (vaiTro.isNotEmpty) TextSpan(text: '  $vaiTro', style: phu),
        ]), style: const TextStyle(fontSize: 15)),
        if (yKien.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 2), child: Text(yKien, style: const TextStyle(fontSize: 15, height: 1.5))),
        if (bc != null)
          Padding(padding: const EdgeInsets.only(top: 4), child: InkWell(
            onTap: coAm && giay != null ? () => nghe(giay) : null,
            child: Text.rich(TextSpan(style: phu, children: [
              if (coAm && giay != null) TextSpan(text: '▶ ${giay ~/ 60}:${(giay % 60).toString().padLeft(2, '0')}  ', style: TextStyle(color: cs.primary, fontWeight: FontWeight.w600)),
              TextSpan(text: '“${bc['trich'] ?? ''}” · ${_loaiBangChung[bc['loai']] ?? ''}'),
            ])),
          ))
        else if (n['ban_dat'] == true)
          Padding(padding: const EdgeInsets.only(top: 4), child: Text('Bạn đã đặt tên này', style: phu)),
        if (sua && goiY.isNotEmpty) Row(children: [
          Flexible(child: Text('Có thể là $goiY?', style: phu)),
          if (!goiY.contains(' hoặc ')) TextButton(onPressed: () => datTen(n, goiY: goiY), child: const Text('Đúng rồi')),
        ]),
      ])),
      if (sua) TextButton(onPressed: () => datTen(n), child: Text(n['ten'] == n['nhan'] ? 'Đặt tên' : 'Sửa tên')),
    ]));
  }
}

class _HopTen extends StatefulWidget {
  const _HopTen({required this.nhan, required this.ten});
  final String nhan, ten;
  @override
  State<_HopTen> createState() => _HopTenState();
}

class _HopTenState extends State<_HopTen> {
  late final _o = TextEditingController(text: widget.ten);

  @override
  void dispose() { _o.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text('${widget.nhan} là ai?'),
        content: TextField(controller: _o, autofocus: true, textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(hintText: 'Vd: khách, đối tác, hoặc Bạn', helperText: 'Để trống nếu không rõ'),
            onSubmitted: (v) => Navigator.pop(context, v)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Huỷ')),
          FilledButton(onPressed: () => Navigator.pop(context, _o.text), child: const Text('Lưu')),
        ],
      );
}

class _Muc extends StatelessWidget {
  const _Muc(this.tieu, this.noi, {super.key, this.them});
  final String tieu;
  final Widget noi;
  final Widget? them;
  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(top: 14),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(18), border: Border.all(color: Theme.of(context).colorScheme.outline)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [Expanded(child: Text(tieu, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600))), ?them]),
          const SizedBox(height: 8),
          noi,
        ]),
      );
}

List<Map> _kiemSo(Map b) => [for (final x in (b['kiem_so'] is List ? b['kiem_so'] as List : const [])) if (x is Map && x['ban_ghi_cu'] is Map) x];

class _KiemSo extends StatelessWidget {
  const _KiemSo(this.x);
  final Map x;
  @override
  Widget build(BuildContext context) {
    final cu = x['ban_ghi_cu'] as Map, mo = Theme.of(context).colorScheme.onSurfaceVariant;
    return Padding(padding: const EdgeInsets.only(bottom: 10), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _Gach('${tr('Khác bản ghi trước')}: ${x['gia_nay']} ${tr('ở bản này')}, ${x['gia_cu']} ${tr('ở')} «${cu['tieu_de'] ?? ''}» (${'${cu['luc'] ?? ''}'.padRight(10).substring(0, 10).trim()})'),
      Padding(padding: const EdgeInsets.only(left: 15), child: Text('“${x['cau_nay']}” · “${x['cau_cu']}”', style: TextStyle(color: mo, fontSize: 13))),
      if (cu['id'] is num) Padding(padding: const EdgeInsets.only(left: 7), child: TextButton(
        onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => ChiTietBanGhi(id: (cu['id'] as num).toInt()))),
        child: Text(tr('Mở bản ghi đó')))),
    ]));
  }
}

class _Gach extends StatelessWidget {
  const _Gach(this.chu);
  final String chu;
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.only(bottom: 6), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(padding: const EdgeInsets.only(top: 9, right: 10), child: Container(width: 5, height: 5, decoration: BoxDecoration(color: Theme.of(context).colorScheme.onSurface, shape: BoxShape.circle))),
        Expanded(child: Text(chu, style: const TextStyle(fontSize: 15, height: 1.55))),
      ]));
}

class _NutSo {
  _NutSo(this.chu, this.cap, this.cha, this.mau);
  final String chu;
  final int cap, cha;
  final Color mau;
  final con = <_NutSo>[];
  double w = 0, h = 0, x = 0, y = 0;
  double? _cao;
}

class CaySoDo extends StatelessWidget {
  const CaySoDo({super.key, required this.goc, required this.danY});
  final String goc, danY;
  static const _mauNhanh = [Color(0xFF7A7A7A)];

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme, toi = Theme.of(context).brightness == Brightness.dark, scaler = MediaQuery.textScalerOf(context);
    final hep = MediaQuery.sizeOf(context).width < 520;
    final nut = [_NutSo(goc, 0, -1, MauRelic.thuongHieu)];
    final ngan = <(int, int)>[(-1, 0)];
    for (final l in danY.split('\n')) {
      final chu = l.trim().replaceFirst(RegExp(r'^[-*•]\s*'), '');
      if (chu.isEmpty) continue;
      final muc = (l.length - l.trimLeft().length) ~/ 2;
      while (ngan.length > 1 && ngan.last.$1 >= muc) { ngan.removeLast(); }
      final cha = ngan.last.$2, cap = nut[cha].cap + 1;
      final n = _NutSo(chu, cap, cha, cap == 1 ? _mauNhanh[nut.where((x) => x.cap == 1).length % _mauNhanh.length] : nut[cha].mau);
      nut[cha].con.add(n);
      nut.add(n);
      ngan.add((muc, nut.length - 1));
    }

    TextStyle kieu(int cap) => switch (cap) {
          0 => TextStyle(fontSize: 15, fontWeight: FontWeight.w600, height: 1.4, color: toi ? const Color(0xFF0A0A0A) : Colors.white),
          1 => TextStyle(fontSize: 14, fontWeight: FontWeight.w600, height: 1.4, color: cs.onSurface),
          2 => TextStyle(fontSize: 14, height: 1.4, color: cs.onSurface),
          _ => TextStyle(fontSize: 13, height: 1.4, color: cs.onSurfaceVariant),
        };
    EdgeInsets dem(int cap) => switch (cap) {
          0 => const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          1 => const EdgeInsets.symmetric(horizontal: 13.5, vertical: 8.5),
          _ => EdgeInsets.fromLTRB(2, 2, 2, cap == 2 ? 6 : 5.5),
        };
    double toiDa(int cap) => switch (cap) { 0 => hep ? 130 : 170, 1 => hep ? 150 : 190, _ => hep ? 180 : 220 };

    final kieuNen = DefaultTextStyle.of(context).style;
    for (final n in nut) {
      final p = dem(n.cap), tp = TextPainter(text: TextSpan(text: n.chu, style: kieuNen.merge(kieu(n.cap))), textDirection: TextDirection.ltr, textScaler: scaler)
        ..layout(maxWidth: toiDa(n.cap) - p.horizontal);
      n.w = tp.width.ceilToDouble() + 1 + p.horizontal;
      n.h = tp.height.ceilToDouble() + p.vertical;
      tp.dispose();
    }
    final rong = <int, double>{};
    for (final n in nut) { rong[n.cap] = max(rong[n.cap] ?? 0, n.w); }
    final xCot = <double>[0];
    for (var c = 0; c < rong.length; c++) { xCot.add(xCot[c] + rong[c]! + (c == 0 ? 44 : 32)); }
    double cach(_NutSo n) => n.cap == 0 ? 14 : 8;
    late final double Function(_NutSo) cao;
    double tongCon(_NutSo n) => n.con.fold(0.0, (s, c) => s + cao(c)) + (n.con.length > 1 ? cach(n) * (n.con.length - 1) : 0);
    cao = (n) => n._cao ??= max(n.h, tongCon(n));
    void dat(_NutSo n, double y) {
      n.x = xCot[n.cap];
      n.y = y + (cao(n) - n.h) / 2;
      var yc = y + (cao(n) - tongCon(n)) / 2;
      for (final c in n.con) { dat(c, yc); yc += cao(c) + cach(n); }
    }
    dat(nut[0], 0);
    final rongHet = nut.map((n) => n.x + n.w).reduce(max).ceilToDouble(), caoHet = cao(nut[0]).ceilToDouble();

    Widget hop(_NutSo n) {
      final chu = Text(n.chu, style: kieu(n.cap), textScaler: scaler);
      return switch (n.cap) {
        0 => Container(padding: dem(0), decoration: BoxDecoration(color: toi ? Colors.white : const Color(0xFF111111), borderRadius: BorderRadius.circular(14)), child: chu),
        1 => Container(padding: dem(1) - const EdgeInsets.all(1.5),
            decoration: BoxDecoration(color: Color.alphaBlend(n.mau.withValues(alpha: .12), cs.surface), borderRadius: BorderRadius.circular(10),
                border: Border.all(color: n.mau.withValues(alpha: .55), width: 1.5)), child: chu),
        _ => Container(padding: dem(n.cap) - EdgeInsets.only(bottom: n.cap == 2 ? 2 : 1.5),
            decoration: BoxDecoration(border: Border(bottom: BorderSide(color: n.mau.withValues(alpha: .7), width: n.cap == 2 ? 2 : 1.5))), child: chu),
      };
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: SizedBox(width: rongHet, height: caoHet, child: Stack(children: [
        Positioned.fill(child: CustomPaint(painter: _DayNoi(nut))),
        for (final n in nut) Positioned(left: n.x, top: n.y, width: n.w, height: n.h, child: hop(n)),
      ])),
    );
  }
}

class _DayNoi extends CustomPainter {
  _DayNoi(this.nut);
  final List<_NutSo> nut;

  Offset _neo(_NutSo n, bool phai) => Offset(n.x + (phai ? n.w : 0), n.cap >= 2 ? n.y + n.h - 1 : n.y + n.h / 2);

  @override
  void paint(Canvas c, Size size) {
    for (final n in nut.skip(1)) {
      final a = _neo(nut[n.cha], true), b = _neo(n, false), m = (b.dx - a.dx) / 2;
      c.drawPath(Path()..moveTo(a.dx, a.dy)..cubicTo(a.dx + m, a.dy, b.dx - m, b.dy, b.dx, b.dy),
          Paint()..color = n.mau..style = PaintingStyle.stroke..strokeWidth = 1.75..strokeCap = StrokeCap.round);
    }
  }

  @override
  bool shouldRepaint(_DayNoi cu) => cu.nut != nut;
}

class _ThanhTua extends StatelessWidget {
  const _ThanhTua({required this.p, required this.tocDo, required this.datTocDo, required this.nghe});
  final AudioPlayer p;
  final double tocDo;
  final void Function(double) datTocDo;
  final VoidCallback nghe;

  void _lui(int giay) {
    final dai = p.duration ?? Duration.zero, toi = p.position + Duration(seconds: giay);
    p.seek(toi < Duration.zero ? Duration.zero : (dai > Duration.zero && toi > dai ? dai : toi));
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme, mo = cs.onSurfaceVariant;
    final so = TextStyle(color: mo, fontSize: 12, fontFeatures: const [FontFeature.tabularFigures()]);
    return Material(color: cs.surface, child: Container(
      decoration: BoxDecoration(border: Border(top: BorderSide(color: cs.outline))),
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: StreamBuilder<Duration>(stream: p.positionStream, builder: (_, _) {
        final dai = p.duration ?? Duration.zero, vt = p.position > dai ? dai : p.position;
        return Column(mainAxisSize: MainAxisSize.min, children: [
          SizedBox(height: 28, child: Slider(
            value: vt.inMilliseconds.toDouble(),
            max: dai.inMilliseconds > 0 ? dai.inMilliseconds.toDouble() : 1,
            onChanged: dai > Duration.zero ? (v) => p.seek(Duration(milliseconds: v.round())) : null,
          )),
          Row(children: [
            Text(gioDong(vt.inSeconds), style: so),
            const Spacer(),
            IconButton(tooltip: tr('Lùi 10 giây'), icon: const Icon(Icons.replay_10), onPressed: () => _lui(-10)),
            IconButton(tooltip: tr(p.playing ? 'Tạm dừng' : 'Phát'), icon: Icon(p.playing ? Icons.pause : Icons.play_arrow), onPressed: nghe),
            IconButton(tooltip: tr('Tới 10 giây'), icon: const Icon(Icons.forward_10), onPressed: () => _lui(10)),
            PopupMenuButton<double>(
              tooltip: tr('Tốc độ phát'), onSelected: datTocDo, initialValue: tocDo,
              itemBuilder: (_) => [for (final v in ApiRelic.tocDoCo) PopupMenuItem(value: v, child: Text(nhanTocDo(v)))],
              child: Padding(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12), child: Text(nhanTocDo(tocDo), style: const TextStyle(fontWeight: FontWeight.w600))),
            ),
            const Spacer(),
            Text(gioDong(dai.inSeconds), style: so),
          ]),
        ]);
      }),
    ));
  }
}

String danYChu(String danY) => [
      for (final l in danY.split('\n'))
        if (l.trim().isNotEmpty) '${'    ' * (RegExp(r'^\s*').stringMatch(l)!.length ~/ 2)}${RegExp(r'^\s').hasMatch(l) ? '·  ' : ''}${l.trim().replaceFirst(RegExp(r'^[-*•]\s*'), '')}',
    ].join('\n');

Future<void> baoBienBanMoi(BuildContext context, Map d) async {
  if (ApiRelic.i.xemThu) return;
  final ds = [for (final b in (d['banGhi'] as List? ?? const [])) if (b is Map && b['id'] is num) b];
  if (ds.isEmpty) return;
  final lon = ds.map((b) => (b['id'] as num).toInt()).reduce(max), cu = await ApiRelic.i.docSo('bg_lon_nhat');
  if (lon > cu) await ApiRelic.i.ghiSo('bg_lon_nhat', lon);
  if (cu == 0 || !context.mounted) return;
  final moi = ds.where((b) => (b['id'] as num).toInt() > cu).toList();
  if (moi.isEmpty) return;
  final mot = moi.length == 1;
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(persist: false,
    behavior: SnackBarBehavior.floating,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    duration: const Duration(seconds: 9),
    content: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
      Text(mot ? 'Biên bản đã sẵn sàng' : nn('${moi.length} biên bản đã sẵn sàng', '${moi.length} notes are ready'), style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
      Text(mot ? '${moi.first['tieu_de'] ?? ''}' : moi.take(2).map((b) => '${b['tieu_de'] ?? ''}').join(', '), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13)),
    ]),
    action: mot ? SnackBarAction(label: 'Xem biên bản', onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => ChiTietBanGhi(id: (moi.first['id'] as num).toInt())))) : null,
  ));
}

class _KhungXuong extends StatelessWidget {
  const _KhungXuong();
  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme.surfaceContainerHighest;
    Widget o(double w, double h) => Container(width: w, height: h, margin: const EdgeInsets.only(bottom: 12), decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(h > 40 ? 18 : 7)));
    return Padding(padding: const EdgeInsets.fromLTRB(16, 4, 16, 0), child: LayoutBuilder(builder: (_, k) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      o(k.maxWidth * .72, 26), o(k.maxWidth * .4, 14), const SizedBox(height: 6), o(k.maxWidth, 96), o(k.maxWidth, 96), o(k.maxWidth, 64),
    ])));
  }
}

class _HienDan extends StatefulWidget {
  const _HienDan({required this.thu, required this.child});
  final int thu;
  final Widget child;
  @override
  State<_HienDan> createState() => _HienDanState();
}

class _HienDanState extends State<_HienDan> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: ChuanChuyenDong.vua);
  late final _a = CurvedAnimation(parent: _c, curve: ChuanChuyenDong.cong);
  @override
  void initState() {
    super.initState();
    Future.delayed(Duration(milliseconds: 60 * widget.thu.clamp(0, 8)), () { if (mounted) _c.forward(); });
  }
  @override
  void didChangeDependencies() { super.didChangeDependencies(); if (MediaQuery.of(context).disableAnimations) _c.value = 1; }
  @override
  void dispose() { _c.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => AnimatedBuilder(animation: _a, child: widget.child,
      builder: (_, c) => Opacity(opacity: _a.value, child: Transform.translate(offset: Offset(0, 6 * (1 - _a.value)), child: c)));
}

class _OHoiGhim extends StatefulWidget {
  const _OHoiGhim({required this.id});
  final int id;
  @override
  State<_OHoiGhim> createState() => _OHoiGhimState();
}

class _OHoiGhimState extends State<_OHoiGhim> {
  final _o = TextEditingController();
  @override
  void dispose() { _o.dispose(); super.dispose(); }
  void _gui() {
    final cau = _o.text.trim();
    if (cau.isEmpty) return;
    _o.clear();
    FocusScope.of(context).unfocus();
    hoiVeBanGhi(context, widget.id, cau);
  }
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return SafeArea(child: Padding(padding: EdgeInsets.fromLTRB(16, 6, 16, 10 + MediaQuery.viewInsetsOf(context).bottom), child: Container(
      padding: const EdgeInsets.fromLTRB(16, 2, 6, 2),
      decoration: BoxDecoration(color: cs.surface, borderRadius: BorderRadius.circular(999), border: Border.all(color: cs.outlineVariant),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .08), blurRadius: 18, offset: const Offset(0, 6))]),
      child: Row(children: [
        Expanded(child: TextField(controller: _o, textInputAction: TextInputAction.send, onSubmitted: (_) => _gui(), readOnly: ApiRelic.i.xemThu,
            decoration: InputDecoration(hintText: ApiRelic.i.xemThu ? ApiRelic.chuXemThu : 'Hỏi về buổi này…', border: InputBorder.none, enabledBorder: InputBorder.none, focusedBorder: InputBorder.none, filled: false, contentPadding: EdgeInsets.symmetric(vertical: 12)))),
        IconButton.filled(onPressed: _gui, tooltip: tr('Hỏi'), icon: const Icon(Icons.arrow_upward, size: 18),
            style: IconButton.styleFrom(backgroundColor: cs.onSurface, foregroundColor: cs.surface, minimumSize: const Size(36, 36), fixedSize: const Size(36, 36))),
      ]),
    )));
  }
}

class LoiChepDep extends StatefulWidget {
  const LoiChepDep({super.key, required this.chu, this.doan, this.nghe});
  final String chu;
  final List? doan;
  final void Function(int giay)? nghe;
  @override
  State<LoiChepDep> createState() => _LoiChepDepState();
}

class _LoiChepDepState extends State<LoiChepDep> {
  static String _bo(String x) => x.toLowerCase().replaceAll(RegExp(r'[^\p{L}\p{N}]+', unicode: true), ' ').trim();
  static const _mau = [Color(0xFF3B6BFF), Color(0xFFFF8A1F), Color(0xFF2BD46B), Color(0xFFA855F7), Color(0xFFE11D48), Color(0xFF0EA5E9)];
  static const _toiDaGon = 8;
  static final _the = RegExp(r'^\[([^\]]+)\] ([\s\S]*)$');
  bool _het = false;
  final _tim = TextEditingController();
  final _khoa = <int, GlobalKey>{};
  int _dang = 0;
  List<(int, int)> _khop = const [];

  @override
  void dispose() { _tim.dispose(); super.dispose(); }

  void _toi(int buoc) {
    if (_khop.isEmpty) return;
    setState(() => _dang = (_dang + buoc) % _khop.length);
    _cuon();
  }

  void _cuon() => WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_khop.isEmpty || !mounted) return;
        final c = _khoa[_khop[_dang.clamp(0, _khop.length - 1)].$1]?.currentContext;
        if (c != null && c.mounted) Scrollable.ensureVisible(c, alignment: .3, duration: const Duration(milliseconds: 250));
      });

  List<TextSpan> _to(String chu, int dong, TextStyle kieu, ColorScheme cs) {
    final q = _tim.text.trim().length, vt = q == 0 ? const <int>[] : viTriKhop(chu, _tim.text);
    if (vt.isEmpty) return [TextSpan(text: chu, style: kieu)];
    final ra = <TextSpan>[];
    var dau = 0;
    for (final v in vt) {
      final laDang = _khop.isNotEmpty && _khop[_dang] == (dong, v);
      ra
        ..add(TextSpan(text: chu.substring(dau, v), style: kieu))
        ..add(TextSpan(text: chu.substring(v, v + q), style: kieu.copyWith(color: laDang ? cs.surface : cs.onSurface, backgroundColor: laDang ? cs.onSurface : cs.surfaceContainerHighest)));
      dau = v + q;
    }
    ra.add(TextSpan(text: chu.substring(dau), style: kieu));
    return ra;
  }

  Widget _gio(int g, TextSpan noi) => Semantics(button: widget.nghe != null, label: widget.nghe != null ? tr('Nghe từ đây') : null,
      child: InkWell(onTap: widget.nghe == null ? null : () => widget.nghe!(g), child: Padding(padding: const EdgeInsets.only(bottom: 2), child: Text.rich(noi))));

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme, ten = <String, Color>{};
    final dong = widget.chu.split(RegExp(r'\n(?=\[[^\]]+\] )')).map((l) => l.trim()).where((l) => l.isNotEmpty).toList();
    final dangTim = _tim.text.trim().isNotEmpty;
    final hien = _het || dangTim ? dong : dong.take(_toiDaGon).toList();
    final doan = [for (final d in widget.doan ?? const []) if (d is List && d.length > 1 && d[0] is num) (giay: (d[0] as num).floor(), chu: _bo('${d[1]}'))];
    var k = 0;
    int? moc(String chu) {
      if (doan.length < 2) return null;
      final dau = _bo(chu).split(' ').take(4).join(' ');
      if (dau.length < 4) return null;
      for (var j = k; j < doan.length; j++) { if (doan[j].chu.contains(dau)) { k = j; return doan[j].giay; } }
      return null;
    }
    final cac = [for (final l in hien) (l: l, m: _the.firstMatch(l))];
    _khop = [for (final (i, x) in cac.indexed) for (final v in viTriKhop(x.m == null ? x.l : x.m![2]!, _tim.text)) (i, v)];
    if (_dang >= _khop.length) _dang = 0;
    final kieu = TextStyle(color: cs.onSurface, height: 1.6), kieuGio = TextStyle(color: cs.onSurfaceVariant, fontSize: 12, fontFeatures: const [FontFeature.tabularFigures()]);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Expanded(child: TextField(controller: _tim, textInputAction: TextInputAction.search,
            onChanged: (_) { setState(() => _dang = 0); _cuon(); }, onSubmitted: (_) => _toi(1),
            decoration: const InputDecoration(hintText: 'Tìm trong lời chép', prefixIcon: Icon(Icons.search, size: 20), isDense: true))),
        if (dangTim) ...[
          Padding(padding: const EdgeInsets.symmetric(horizontal: 8), child: Text(_khop.isEmpty ? 'Không thấy' : '${_dang + 1}/${_khop.length}', style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13))),
          IconButton(tooltip: tr('Kết quả trước'), icon: const Icon(Icons.keyboard_arrow_up), onPressed: _khop.isEmpty ? null : () => _toi(-1)),
          IconButton(tooltip: tr('Kết quả sau'), icon: const Icon(Icons.keyboard_arrow_down), onPressed: _khop.isEmpty ? null : () => _toi(1)),
        ],
      ]),
      const SizedBox(height: 10),
      for (final (i, x) in cac.indexed)
        if (x.m case final m?)
          Builder(key: _khoa.putIfAbsent(i, GlobalKey.new), builder: (_) {
            final mau = ten.putIfAbsent(m[1]!, () => _mau[ten.length % _mau.length]);
            final g = moc(m[2]!);
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.only(left: 10, top: 2, bottom: 2),
              decoration: BoxDecoration(border: Border(left: BorderSide(color: mau, width: 3))),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                if (g != null) _gio(g, TextSpan(children: [
                  TextSpan(text: '${m[1]}  ', style: TextStyle(color: mau, fontSize: 13, fontWeight: FontWeight.w600)),
                  TextSpan(text: gioDong(g), style: kieuGio),
                ])),
                SelectableText.rich(TextSpan(children: [
                  if (g == null) TextSpan(text: '${m[1]}  ', style: TextStyle(color: mau, fontSize: 13, fontWeight: FontWeight.w600)),
                  ..._to(m[2]!, i, kieu, cs),
                ])),
              ]),
            );
          })
        else
          Builder(key: _khoa.putIfAbsent(i, GlobalKey.new), builder: (_) {
            final g = moc(x.l);
            return Padding(padding: const EdgeInsets.only(bottom: 8), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              if (g != null) _gio(g, TextSpan(text: gioDong(g), style: kieuGio)),
              SelectableText.rich(TextSpan(children: _to(x.l, i, kieu, cs))),
            ]));
          }),
      if (!_het && !dangTim && dong.length > _toiDaGon)
        TextButton(onPressed: () => setState(() => _het = true), child: Text('Xem hết lời chép (${dong.length - _toiDaGon} đoạn nữa)')),
    ]);
  }
}
