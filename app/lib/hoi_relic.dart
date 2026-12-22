import 'dart:async';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart' hide Text, InputDecoration;
import 'ngon_ngu.dart';
import 'api.dart';
import 'thong_bao.dart';
import 'dang_nhap.dart';
import 'giao_dien.dart';
import 'package:home_widget/home_widget.dart';
import 'widget_relic.dart';
import 'cong_cu.dart' show lapNhac;
import 'ban_ghi.dart' show ChiTietBanGhi;
import 'thong_tin.dart' show ManHuongDan;
import 'tk_nhan.dart' show NutViecNgoai;
import 'ket_noi_the.dart';
import 'che_do_tra_loi.dart';
import 'nhom_ai.dart' show ManKetNoiAI;

final _laLenhViec = RegExp(r'(?<![\p{L}])(?:nhắc|remind|reminder|ghi việc|thêm việc|việc cần làm|add (?:a |new )?(?:task|to-?do)|task:|to-?do)(?![\p{L}])', unicode: true, caseSensitive: false);

final _phuDinh = RegExp(r"(?<![\p{L}])(?:đừng|không cần|chưa cần|khỏi|thôi không|không muốn|don't|do not|no need|never mind|stop)(?![\p{L}])", unicode: true, caseSensitive: false);

class _Nhap {
  _Nhap(this.cau) : ten = cau;
  final String cau;
  String ten;
  String luc = '';
  int trangThai = 0;
  int? id;
}

class _Tin {
  _Tin(this.chu, {this.cuaToi = false, this.hoanTac, this.nhacMoi, this.daLap, this.goiYBaoTruoc = false, this.them, this.nhap});
  final String chu;
  final _Nhap? nhap;
  final Map? them;
  final bool cuaToi;
  final int? hoanTac;
  final int? nhacMoi;
  final bool goiYBaoTruoc;
  final String? daLap;
}


List<TinRelic>? tinThuLai(LoiRelic e, String cau) => e.du?['thu_lai'] == true ? [TinRelic(e.chu, them: {'thu_lai': true, 'cau_lai': cau})] : null;

class HoiRelic extends StatefulWidget {
  const HoiRelic({super.key});
  @override
  State<HoiRelic> createState() => HoiRelicState();
}

class HoiRelicState extends State<HoiRelic> {
  void dienGoiY(String chu, {bool go = false}) { _o.text = chu; _o.selection = TextSelection.collapsed(offset: chu.length); if (go) _fo.requestFocus(); }
  final _fo = FocusNode();


  final _tin = <_Tin>[];
  final _o = TextEditingController();
  final _cuon = ScrollController();
  bool _dangCho = false;
  String? _maGui;
  int _lan = 0;
  String? _tienTrinh;
  bool _xuLyLai = false;

  static const _goiYGoc = ['Mai 9h nhắc mình họp', 'Hôm nay mình có việc gì tới hạn?', 'Buổi họp gần nhất chốt những gì?', 'Soạn email xin dời lịch họp sang thứ 6'];
  List<String> _goiY = _goiYGoc;
  void _napGoiY() {
    ApiRelic.i.tongQuan().then((d) {
      if (!mounted) return;
      final g = d['goiY'];
      setState(() { if (!laAnh && g is List && g.isNotEmpty) _goiY = [for (var i = 0; i < _goiYGoc.length; i++) i < g.length ? '${g[i]}' : _goiYGoc[i]]; });
    }).catchError((_) {});
  }

  StreamSubscription<Uri?>? _bamWidget;

  @override
  void initState() {
    super.initState();
    _napGoiY();
    void moTu(Uri? u) => WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && const {'the', 'ghi', 'listen', 'action'}.contains(u?.host)) {
        Navigator.of(context).push(MaterialPageRoute(builder: (_) => const KetNoiThe()));
      }
    });
    ApiRelic.i.cheDoTraLoi().then((c) { final m = c?.replaceAll('-', '_'); if (mounted && cheDoSan.containsKey(m)) setState(() => _cd.chon = m!); }, onError: (_) {});
    ApiRelic.i.taiKhoan().then((d) { final q = (d['su_dung'] as Map?)?['quyen']; if (mounted && q is Map) setState(() { _cd.cao = q['che_do_cao'] == true; _cd.khoaRieng = q['khoa_rieng'] == true; }); }, onError: (_) {});
    _taiCheDo();
    ApiRelic.i.tongQuan().then((d) {
      final kq = d['ghi_am_ket_qua'];
      if (mounted && kq is Map && kq['loi'] == true && kq['xu_ly_lai'] == true) setState(() => _xuLyLai = true);
    }, onError: (_) {});
    if (!kIsWeb) {
      HomeWidget.initiallyLaunchedFromHomeWidget().then(moTu, onError: (_) {});
      _bamWidget = HomeWidget.widgetClicked.listen(moTu, onError: (_) {});
    }
  }

  @override
  void dispose() { _bamWidget?.cancel(); _o.dispose(); _cuon.dispose(); super.dispose(); }

  void _them(_Tin t) {
    setState(() => _tin.add(t));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_cuon.hasClients) _cuon.animateTo(_cuon.position.maxScrollExtent, duration: const Duration(milliseconds: 260), curve: Curves.easeOut);
    });
  }

  Future<void> _xuLy(Future<List<TinRelic>> Function() goi) async {
    final lan = ++_lan;
    setState(() => _dangCho = true);
    try {
      final ds = await goi();
      unawaited(ThongBao.lamMoiLich());
      if (lan != _lan) return;
      for (final t in ds) {
        _them(_Tin(t.chu, nhacMoi: t.nhacMoi, them: t.them));
      }
    } on LoiRelic catch (e) {
      if (lan != _lan) return;
      _them(_Tin(e.chu));
      if (!ApiRelic.i.daVao && mounted) _veDangNhap();
    } finally {
      if (mounted && lan == _lan) setState(() => _dangCho = false);
    }
  }

  void _dung() => setState(() { _lan++; _dangCho = false; _tin.removeWhere((t) => t.nhap?.trangThai == 0); });

  void _dienNhap(_Nhap n, Map d) {
    final v = (d['viec_moi'] is List ? d['viec_moi'] as List : const []).whereType<Map>().firstOrNull;
    if (!mounted) return;
    setState(() {
      if (v != null) { n..ten = '${v['chu'] ?? n.ten}'..luc = '${v['luc'] ?? ''}'..trangThai = 1; lamMoiAction.value++; return; }
      if (d['nhap_id'] is num) { n..id = (d['nhap_id'] as num).toInt()..trangThai = 2; lamMoiAction.value++; return; }
      _tin.removeWhere((t) => t.nhap == n);
    });
  }

  void _gui([String? chu, _Nhap? lai]) {
    ApiRelic.i.datCo('da_hoi');
    final c = (chu ?? _o.text).trim();
    if (c.isEmpty || _dangCho) return;
    if (lai == null) { _o.clear(); _them(_Tin(c, cuaToi: true)); }
    final n = lai ?? (_laLenhViec.hasMatch(c) && !c.contains('?') && !_phuDinh.hasMatch(c.replaceAll(RegExp(r"(?:đừng|don't)\s+(?:quên|forget)", caseSensitive: false, unicode: true), '')) ? _Nhap(c) : null);
    if (lai != null) {
      setState(() => lai.trangThai = 0);
    } else if (n != null) {
      _them(_Tin('', nhap: n));
    }
    _xuLy(() async {
      try {
        final d = await ApiRelic.i.nhanDu(c, cheDo: _cd.header, nhap: n?.id, hoiThoai: _htId, maGui: _maGui = ApiRelic.maNgauNhien());
        if (d['hoi_thoai'] is num) _htId = (d['hoi_thoai'] as num).toInt();
        if (n != null) _dienNhap(n, d);
        if (d['viec_moi'] is List && (d['viec_moi'] as List).isNotEmpty) lamMoiAction.value++;
        unawaited(_taiCheDo());
        final ghiChu = [if (d['model_du_phong'] == true) tr('Câu này trả lời bằng model dự phòng.'), if (d['suy_nghi_hoan'] == true) tr('Lần này chưa suy nghĩ kỹ được, không trừ lượt.')].join(' ');
        return [for (final t in ApiRelic.docTin(d['tin'])) t.them?['thu_lai'] == true ? TinRelic(t.chu, am: t.am, nhacMoi: t.nhacMoi, them: {...t.them!, 'cau_lai': c}) : t, if (ghiChu.isNotEmpty) TinRelic(ghiChu)];
      } on LoiRelic catch (e) {
        if (n != null && mounted) setState(() { n..id = e.du?['nhap_id'] is num ? (e.du!['nhap_id'] as num).toInt() : n.id..trangThai = 2; });
        return tinThuLai(e, c) ?? (throw e);
      }
    });
  }


  Future<void> _choBienBan(int lucGui) async {
    final kq = await choBienBan(lucGui, theoDoi: true);
    if (!mounted) return;
    setState(() => _tienTrinh = null);
    if (kq == null) {
      _them(_Tin('Relic vẫn đang xử lý bản ghi, lát nữa bạn xem ở mục Bản ghi nha.'));
    } else {
      _them(_Tin(kq.loi ? (kq.chu.isEmpty ? 'Relic chưa xử lý được bản ghi này, bạn gửi lại sau nha.' : kq.chu) : 'Biên bản đã sẵn sàng. Xem ở mục Bản ghi.'));
      if (!kq.loi) unawaited(ThongBao.xongBanGhi());
      if (kq.xuLyLai) setState(() => _xuLyLai = true);
    }
  }

  Future<void> _batXuLyLai() async {
    setState(() => _xuLyLai = false);
    final lucGui = DateTime.now().millisecondsSinceEpoch;
    var ok = false;
    await _xuLy(() async { final chu = await ApiRelic.i.xuLyLaiBanGhi(); ok = true; return [TinRelic(chu)]; });
    if (!ok) return;
    if (mounted) setState(() => _tienTrinh = buocGhi['bien_ban']);
    unawaited(_choBienBan(lucGui));
  }


  Future<void> _chonLap(_Tin t, String lap) async {
    final i = _tin.indexOf(t), id = t.nhacMoi;
    if (i < 0 || id == null) return;
    try {
      await ApiRelic.i.datLapNhac(id, lap);
      final ten = lapNhac.firstWhere((x) => x.$1 == lap).$2.toLowerCase();
      final ai = (await ApiRelic.i.taiKhoan().catchError((_) => <dynamic, dynamic>{}))['ai'];
      final goiY = ai is Map && (ai['nhac_truoc'] ?? 0) == 0;
      if (mounted) setState(() => _tin[i] = _Tin(t.chu, hoanTac: t.hoanTac, daLap: lap.isEmpty ? 'Nhắc một lần' : 'Sẽ nhắc $ten', goiYBaoTruoc: goiY));
    } on LoiRelic catch (e) {
      _them(_Tin(e.chu));
    }
  }

  Future<void> _batBaoTruoc(_Tin t) async {
    final i = _tin.indexOf(t);
    if (i < 0) return;
    try {
      await ApiRelic.i.datNhacTruoc(15);
      if (mounted) setState(() => _tin[i] = _Tin(t.chu, hoanTac: t.hoanTac, daLap: '${t.daLap} · các nhắc sau báo trước 15 phút'));
    } on LoiRelic catch (e) {
      _them(_Tin(e.chu));
    }
  }

  Future<void> _hoanTac(_Tin t) async {
    final i = _tin.indexOf(t), id = t.hoanTac;
    if (i < 0 || id == null) return;
    setState(() => _tin[i] = _Tin(t.chu));
    try {
      _them(_Tin(await ApiRelic.i.hoanTac(id)));
    } on LoiRelic catch (e) {
      _them(_Tin(e.chu));
    }
  }

  final _cd = CheDo();
  int? _htId;

  Future<void> _ganDay() async {
    final cs = Theme.of(context).colorScheme, tb = ScaffoldMessenger.of(context);
    final List<Map> ds;
    try { ds = await ApiRelic.i.dsHoiThoai(); } on LoiRelic catch (e) { tb.showSnackBar(SnackBar(content: Text(e.chu))); return; }
    if (!mounted) return;
    final homNay = DateTime.now(), homQua = homNay.subtract(const Duration(days: 1));
    String ngay(String l) {
      final t = DateTime.tryParse(l.length >= 10 ? l.substring(0, 10) : '');
      if (t == null) return '';
      if (t.year == homNay.year && t.month == homNay.month && t.day == homNay.day) return tr('Hôm nay');
      if (t.year == homQua.year && t.month == homQua.month && t.day == homQua.day) return tr('Hôm qua');
      return '${t.day.toString().padLeft(2, '0')}/${t.month.toString().padLeft(2, '0')}';
    }
    final chon = await moBang<int>(context: context, showDragHandle: true, builder: (c) => SafeArea(child: ListView(shrinkWrap: true, children: [
      ListTile(title: const Text('Cuộc trò chuyện mới'), onTap: () => Navigator.pop(c, 0)),
      if (ds.isEmpty) Padding(padding: const EdgeInsets.fromLTRB(16, 8, 16, 16), child: Text('Chưa có cuộc trò chuyện nào.', style: TextStyle(color: cs.onSurfaceVariant)))
      else for (final h in ds) if (h['id'] is num) ListTile(title: Text('${h['tieu_de'] ?? ''}', maxLines: 1, overflow: TextOverflow.ellipsis), subtitle: Text(ngay('${h['luc_cuoi'] ?? ''}')),
          selected: (h['id'] as num).toInt() == _htId, onTap: () => Navigator.pop(c, (h['id'] as num).toInt())),
    ])));
    if (chon == null || !mounted) return;
    if (chon == 0) { setState(() { _tin.clear(); _htId = null; }); return; }
    try {
      final h = await ApiRelic.i.moHoiThoai(chon);
      if (!mounted) return;
      setState(() {
        _htId = chon;
        _tin..clear()..addAll([for (final t in (h['tin'] is List ? h['tin'] as List : const []).whereType<Map>()) if ('${t['chu'] ?? ''}'.isNotEmpty) _Tin('${t['chu']}', cuaToi: t['vai'] == 'toi')]);
      });
    } on LoiRelic catch (e) { tb.showSnackBar(SnackBar(content: Text(e.chu))); }
  }
  Future<void> _taiCheDo() async {
    try {
      final d = await ApiRelic.i.tongQuan();
      if (mounted) setState(() => _cd.napDuLieu(d));
    } catch (_) {}
  }

  void _doiCheDo(String m) {
    setState(() => _cd.chon = m);
    ApiRelic.i.datCheDoTraLoi(m).catchError((_) {});
    ApiRelic.i.luuCheDoTraLoi(m).catchError((_) {});
  }

  void _veDangNhap() => Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const DangNhap()));

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(nn('Hỏi Relic', 'Ask Relic'), style: TextStyle(fontFamily: 'Lexend', fontSize: 24, fontWeight: FontWeight.w600, fontVariations: const [FontVariation('wght', 600)], letterSpacing: -.96, height: 1, color: Theme.of(context).colorScheme.onSurface)),
        centerTitle: true,
        actions: [if (!ApiRelic.i.xemThu) TextButton(onPressed: _dangCho ? null : _ganDay, child: const Text('Gần đây'))],
      ),
      body: SafeArea(
        child: Column(children: [
          Expanded(
            child: _tin.isEmpty
                ? _ManTrong(goiY: _goiY, onChon: _gui)
                : ListView.builder(
                    controller: _cuon,
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                    itemCount: _tin.length + (_dangCho ? 1 : 0),
                    itemBuilder: (_, i) => i == _tin.length ? _DangNghi(ma: _maGui) : _tin[i].nhap != null ? _DongNhap(_tin[i].nhap!, onLai: (n) => _gui(n.cau, n))
                        : _BongTin(_tin[i], onHoanTac: _hoanTac, onLap: _chonLap, onBaoTruoc: _batBaoTruoc, onChon: (c) => _gui(c)),
                  ),
          ),
          if (_xuLyLai && !_dangCho)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
              child: Row(children: [
                Expanded(child: Text('Bản ghi chưa xử lý được. File vẫn được giữ.', style: TextStyle(color: cs.error, fontWeight: FontWeight.w600))),
                FilledButton(onPressed: _batXuLyLai, child: const Text('Xử lý lại')),
              ]),
            )
          else if (_tienTrinh != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: AnimatedSwitcher(duration: const Duration(milliseconds: 250),
                  child: Text('$_tienTrinh…', key: ValueKey(_tienTrinh), style: TextStyle(color: cs.onSurfaceVariant, fontWeight: FontWeight.w600))),
            ),
          if (!ApiRelic.i.xemThu) Padding(padding: const EdgeInsets.fromLTRB(16, 4, 16, 0), child: Align(alignment: Alignment.centerLeft, child: ChonCheDo(cd: _cd, doi: _doiCheDo))),
          Container(
            margin: const EdgeInsets.fromLTRB(16, 4, 16, 4),
            padding: const EdgeInsets.fromLTRB(10, 2, 6, 6),
            decoration: BoxDecoration(color: cs.surface, borderRadius: BorderRadius.circular(20), border: Border.all(color: cs.outlineVariant)),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              TextField(controller: _o, focusNode: _fo, minLines: 1, maxLines: 4, textInputAction: TextInputAction.send, onSubmitted: (_) => _gui(), readOnly: ApiRelic.i.xemThu,
                  decoration: InputDecoration(hintText: ApiRelic.i.xemThu ? ApiRelic.chuXemThu : 'Nhắn cho Relic…', border: InputBorder.none, enabledBorder: InputBorder.none, focusedBorder: InputBorder.none, filled: false, contentPadding: EdgeInsets.fromLTRB(2, 8, 2, 4))),
              Row(children: [
                if (_cd.khoaRieng) TextButton(onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ManKetNoiAI())),
                    style: TextButton.styleFrom(visualDensity: VisualDensity.compact, textStyle: const TextStyle(fontSize: 12)), child: const Text('Dùng AI của bạn')),
                const Spacer(),
                IconButton.filled(onPressed: _dangCho ? _dung : _gui, tooltip: tr(_dangCho ? 'Dừng' : 'Gửi'),
                    icon: MoCheo(child: Icon(_dangCho ? Icons.stop_rounded : Icons.arrow_upward, key: ValueKey(_dangCho), size: 18)),
                    style: IconButton.styleFrom(backgroundColor: cs.onSurface, foregroundColor: cs.surface, minimumSize: const Size(32, 32), fixedSize: const Size(32, 32))),
              ]),
            ]),
          ),
          if (!ApiRelic.i.xemThu) Padding(padding: const EdgeInsets.fromLTRB(20, 0, 20, 8), child: Semantics(liveRegion: true,
              child: Text(_cd.dong, style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)))),
        ]),
      ),
    );
  }
}

class _DongNhap extends StatelessWidget {
  const _DongNhap(this.n, {required this.onLai});
  final _Nhap n;
  final void Function(_Nhap) onLai;

  String get _gio {
    if (n.luc.length < 16) return '';
    final nay = DateTime.now(), hom = '${nay.year}-${nay.month.toString().padLeft(2, '0')}-${nay.day.toString().padLeft(2, '0')}';
    return n.luc.startsWith(hom) ? n.luc.substring(11, 16) : '${n.luc.substring(8, 10)}/${n.luc.substring(5, 7)} ${n.luc.substring(11, 16)}';
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme, mo = TextStyle(color: cs.onSurfaceVariant, fontSize: 13);
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(color: cs.surface, borderRadius: BorderRadius.circular(ChuanBoGoc.vua), border: Border.all(color: cs.outlineVariant)),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(width: 20, height: 20, margin: const EdgeInsets.only(top: 1),
            decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: cs.onSurfaceVariant, width: 1.6))),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(n.ten, style: const TextStyle(fontWeight: FontWeight.w500)),
          MoCheo(child: switch (n.trangThai) {
            1 => _gio.isEmpty ? const SizedBox.shrink(key: ValueKey(1)) : Padding(key: const ValueKey(1), padding: const EdgeInsets.only(top: 6),
                child: Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2), decoration: BoxDecoration(color: cs.surfaceContainerHighest, borderRadius: BorderRadius.circular(6)),
                    child: Text(_gio, style: mo.copyWith(fontSize: 12)))),
            2 => Column(key: const ValueKey(2), crossAxisAlignment: CrossAxisAlignment.start, children: [
                Padding(padding: const EdgeInsets.only(top: 6), child: Text(n.id != null ? 'Relic chưa đọc được ngày giờ. Việc vẫn được giữ trong Action.' : 'Chưa gửi được. Bấm Thử lại.', style: mo)),
                Padding(padding: const EdgeInsets.only(top: 8), child: OutlinedButton(onPressed: () => onLai(n), child: const Text('Thử lại'))),
              ]),
            _ => Padding(key: const ValueKey(0), padding: const EdgeInsets.only(top: 6), child: Text('Relic đang đọc ngày giờ…', style: mo)),
          }),
        ])),
      ]),
    );
  }
}

class _BongTin extends StatelessWidget {
  const _BongTin(this.t, {required this.onHoanTac, required this.onLap, required this.onBaoTruoc, required this.onChon});
  final void Function(String) onChon;
  final _Tin t;
  final void Function(_Tin) onHoanTac;
  final void Function(_Tin, String) onLap;
  final void Function(_Tin) onBaoTruoc;
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final bong = Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * .82),
      decoration: BoxDecoration(
        color: t.cuaToi ? cs.onSurface : cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(18),
      ),
      child: t.cuaToi || !t.chu.contains('[#')
          ? SelectableText(t.chu, style: TextStyle(color: t.cuaToi ? cs.surface : cs.onSurface, fontSize: 15, height: 1.5))
          : Text.rich(TextSpan(style: TextStyle(color: cs.onSurface, fontSize: 15, height: 1.5), children: [
              for (final p in tachNguon(t.chu))
                if (p.id == null) TextSpan(text: p.chu)
                else WidgetSpan(alignment: PlaceholderAlignment.middle, child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: ActionChip(
                    visualDensity: VisualDensity.compact, materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    avatar: p.giay == null ? null : const Icon(Icons.play_arrow, size: 16),
                    label: Text(p.chu, style: const TextStyle(fontSize: 12)),
                    onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => ChiTietBanGhi(id: p.id!, giay: p.giay))),
                  ),
                )),
            ])),
    );
    return Align(
      alignment: t.cuaToi ? Alignment.centerRight : Alignment.centerLeft,
      child: t.hoanTac == null && t.nhacMoi == null && t.daLap == null && t.them == null ? bong : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        bong,
        if (t.them?['nhe'] == true) Padding(padding: const EdgeInsets.only(left: 4, top: 2, bottom: 4), child: Text('Trả lời nhanh, ít sâu hơn', style: TextStyle(color: cs.onSurfaceVariant, fontSize: 12)))
        else if (t.them?['thu_lai'] == true && t.them?['cau_lai'] is String) Padding(padding: const EdgeInsets.only(left: 4, top: 2, bottom: 4), child: OutlinedButton(onPressed: () => onChon(t.them!['cau_lai'] as String), child: Text(tr('Thử lại'))))
        else if (t.them?['lua_chon'] is List) Padding(padding: const EdgeInsets.only(left: 4, top: 2, bottom: 4), child: Wrap(spacing: 8, runSpacing: 6, children: [
          for (final x in (t.them!['lua_chon'] as List).take(4)) OutlinedButton(onPressed: () => onChon(['${t.them!['cau_goc'] ?? ''}', '$x'].where((s) => s.isNotEmpty).join(' — ')), child: Text.rich(TextSpan(text: '$x'))),
        ]))
        else if (t.them != null) NutViecNgoai(t.them!),
        if (t.daLap != null) ...[
          Padding(padding: const EdgeInsets.only(left: 4, bottom: 4), child: Text('✓ ${t.daLap}', style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13))),
          if (t.goiYBaoTruoc) ChipNut(chu: 'Báo trước 15 phút', onPressed: () => onBaoTruoc(t)),
        ]
        else if (t.nhacMoi != null) ...[
          Padding(padding: const EdgeInsets.only(left: 4, top: 2), child: Text('Muốn nhắc mấy lần?', style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13))),
          Wrap(spacing: 6, children: [for (final l in lapNhac) ChipNut(chu: l.$2, onPressed: () => onLap(t, l.$1))]),
        ],
        if (t.hoanTac != null) TextButton.icon(onPressed: () => onHoanTac(t), icon: const Icon(Icons.undo, size: 18), label: const Text('Hoàn tác')),
      ]),
    );
  }
}

class _DangNghi extends StatefulWidget {
  const _DangNghi({this.ma});
  final String? ma;
  @override
  State<_DangNghi> createState() => _DangNghiState();
}

class _DangNghiState extends State<_DangNghi> {
  static const _cau = ['Relic đang suy nghĩ, bạn đợi xíu nha', 'Relic đang xem lại bản ghi và việc của bạn', 'Sắp xong rồi, thêm chút nữa nha'];
  int _i = 0;
  String? _that;
  late final _h = [Timer(const Duration(seconds: 4), () => _doi(1)), Timer(const Duration(seconds: 10), () => _doi(2))];
  Timer? _hoi;
  void _doi(int i) { if (mounted) setState(() => _i = i); }
  static String? _chu(Map d) {
    if (d['buoc'] == 'doc') { final t = d['ban_ghi'] is num ? ApiRelic.i.tenBanGhi[(d['ban_ghi'] as num).toInt()] : null; return t != null && t.isNotEmpty ? '${tr('Relic đang đọc')} «$t»' : tr('Relic đang đọc bản ghi'); }
    return {'hieu': tr('Relic đang hiểu câu hỏi'), 'tim': tr('Relic đang tìm trong bản ghi'), 'viet': tr('Relic đang viết câu trả lời')}[d['buoc']];
  }
  @override
  void initState() {
    super.initState(); _h;
    final ma = widget.ma;
    if (ma != null && !ApiRelic.i.xemThu) {
      _hoi = Timer.periodic(const Duration(milliseconds: 800), (_) async {
        final c = _chu(await ApiRelic.i.tienDo(ma).catchError((_) => const {}));
        if (c != null && mounted) { for (final t in _h) { t.cancel(); } setState(() => _that = c); }
      });
    }
  }
  @override
  void dispose() { for (final t in _h) { t.cancel(); } _hoi?.cancel(); super.dispose(); }
  @override
  Widget build(BuildContext context) => Align(alignment: Alignment.centerLeft,
      child: Padding(padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4), child: Semantics(liveRegion: true, child: Row(mainAxisSize: MainAxisSize.min, children: [
        const _LogoNhip(), const SizedBox(width: 10),
        Flexible(child: AnimatedSwitcher(duration: const Duration(milliseconds: 250),
            child: Text(_that ?? tr(_cau[_i]), key: ValueKey(_that ?? _i), style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 14)))),
      ]))));
}

class _LogoNhip extends StatefulWidget {
  const _LogoNhip();
  @override
  State<_LogoNhip> createState() => _LogoNhipState();
}

class _LogoNhipState extends State<_LogoNhip> with SingleTickerProviderStateMixin {
  late final _n = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..repeat(reverse: true);
  @override
  void dispose() { _n.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => FadeTransition(opacity: Tween(begin: .35, end: 1.0).animate(_n), child: const LogoRelic(rong: 32));
}

class _ManTrong extends StatelessWidget {
  const _ManTrong({required this.goiY, required this.onChon});
  final List<String> goiY;
  final void Function(String) onChon;
  @override
  Widget build(BuildContext context) {
    final mo = Theme.of(context).colorScheme.onSurfaceVariant;
    return LayoutBuilder(builder: (context, k) => SingleChildScrollView(padding: const EdgeInsets.fromLTRB(24, 16, 24, 16), child: ConstrainedBox(
      constraints: BoxConstraints(minHeight: k.maxHeight - 32),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const Center(child: LogoTho(rong: 64)),
      const SizedBox(height: 16),
      const Text('Bạn đang nghĩ gì?', textAlign: TextAlign.center, style: TextStyle(fontSize: 28, fontWeight: FontWeight.w600, letterSpacing: -.6)),
      const SizedBox(height: 10),
      Text('Hỏi Relic về bản ghi, công việc và lịch hẹn, hoặc nhờ Relic đặt lời nhắc bằng một câu. Muốn ghi âm thì bấm nút trên thẻ Relic.',
          textAlign: TextAlign.center, style: TextStyle(color: mo, fontSize: 15, height: 1.5)),
      Center(child: TextButton(onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ManHuongDan())), child: const Text('Mới dùng Relic? Xem hướng dẫn'))),
      const SizedBox(height: 16),
      Wrap(alignment: WrapAlignment.center, spacing: 8, runSpacing: 8, children: [
        for (final g in goiY) ChipNut(chu: g, onPressed: () => onChon(g), vien: true),
      ]),
    ]))));
  }
}

List<({String chu, int? id, int? giay})> tachNguon(String s) {
  final kq = <({String chu, int? id, int? giay})>[];
  var dau = 0;
  for (final m in RegExp(r'\[#(\d+)(?:@(\d+):(\d{2}))?\]').allMatches(s)) {
    if (m.start > dau) kq.add((chu: s.substring(dau, m.start), id: null, giay: null));
    final giay = m[2] == null ? null : int.parse(m[2]!) * 60 + int.parse(m[3]!);
    kq.add((chu: giay == null ? '#${m[1]}' : '#${m[1]} · ${m[2]}:${m[3]}', id: int.parse(m[1]!), giay: giay));
    dau = m.end;
  }
  if (dau < s.length) kq.add((chu: s.substring(dau), id: null, giay: null));
  return kq;
}
