import 'dart:async';
import 'package:flutter/material.dart' hide Text, InputDecoration;
import 'ngon_ngu.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';
import 'giao_dien.dart';
import 'api.dart';
import 'may/dich_vu_the.dart';
import 'hoi_relic.dart';
import 'hom_nay.dart';
import 'ban_ghi.dart';
import 'ho_so.dart';
import 'ket_noi_the.dart';
import 'icon_relic.dart';
import 'con_lam.dart';
import 'nhom_ai.dart' show ManKetNoiAI;

class KhungRelic extends StatefulWidget {
  const KhungRelic({super.key});
  static final khung = GlobalKey<ScaffoldState>();
  @override
  State<KhungRelic> createState() => _KhungRelicState();
}

String duongDauRelic = '/';
const _duongTab = ['/action', '/hoi', '/record', '/ho-so'];
const _mucCoDuong = {'thong-tin', 'goi', 'thong-bao', 'noi-chuyen', 'lich', 'con-lam', 'tro-giup'};

({int tab, String? muc}) docDuongRelic(String duong) {
  final p = duong.split('/').where((x) => x.isNotEmpty).toList();
  final tab = p.isEmpty ? 0 : _duongTab.indexOf('/${p.first}');
  if (tab < 0) return (tab: 0, muc: null);
  return (tab: tab, muc: tab == 3 && p.length > 1 && _mucCoDuong.contains(p[1]) ? p[1] : null);
}

int? banGhiTrongDuong(String duong) {
  final p = duong.split('/').where((x) => x.isNotEmpty).toList();
  return p.length == 2 && p.first == 'record' ? int.tryParse(p[1]) : null;
}

String duongRelic(int tab, String? muc, [int? banGhi]) => banGhi != null ? '/record/$banGhi' : tab == 3 && muc != null && _mucCoDuong.contains(muc) ? '/ho-so/$muc' : _duongTab[tab];

class _KhungRelicState extends State<KhungRelic> {
  int _o = 0;
  final _hoi = GlobalKey<HoiRelicState>();

  void _sangHoi() { if (_o != 1) _chonTab(1); }

  void _chonTab(int i) { setState(() => _o = i); _baoDuong(); }

  void _baoDuong() {
    if (kIsWeb) SystemNavigator.routeInformationUpdated(uri: Uri(path: duongRelic(_o, mucHoSo.value, banGhiDangMo.value)), replace: true);
  }

  void _quayLai() {
    if (_o == 3 && mucHoSo.value != null) { mucHoSo.value = null; } else { _chonTab(0); }
  }

  late final AppLifecycleListener _vongDoi;
  @override
  void dispose() { _vongDoi.dispose(); mucHoSo.removeListener(_baoDuong); banGhiDangMo.removeListener(_baoDuong); DichVuThe.i.removeListener(_xemGhepLai); super.dispose(); }

  Future<void> _xemGhepLai() async {
    final dv = DichVuThe.i;
    if (!dv.canGhepLai || !mounted) return;
    dv.canGhepLai = false;
    if (dv.loi != null) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(dv.loi!)));
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => const KetNoiThe()));
    if (dv.daKetNoi && !dv.theBiTuChoi) unawaited(dv.layBanGhi());
  }

  @override
  void initState() {
    super.initState();
    final dau = docDuongRelic(duongDauRelic);
    _o = dau.tab;
    mucHoSo.value = dau.muc;
    mucHoSo.addListener(_baoDuong);
    banGhiDangMo.addListener(_baoDuong);
    final id = banGhiTrongDuong(duongDauRelic);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ApiRelic.i.boTongQuanSom();
      _baoDuong();
      if (id != null && mounted) Navigator.of(context).push(MaterialPageRoute(builder: (_) => ChiTietBanGhi(id: id)));
    });
    DichVuThe.i.addListener(_xemGhepLai);
    sangHoiRelic = _sangHoi;
    _vongDoi = AppLifecycleListener(onResume: () => lamMoiAction.value++);
    ApiRelic.i.coCo('nang_cao').then((v) => nangCao.value = v);
    if (!ApiRelic.i.xemThu) ApiRelic.i.tongQuan().then((d) { if (d['hoiLanDau'] == true && mounted) moHoiLanDau(context, moMuc: _moMuc); }, onError: (_) {});
  }

  void _moMuc(String muc) {
    if (!mounted) return;
    if (muc == 'hoi') { _sangHoi(); return; }
    if (muc == 'ai') { Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ManKetNoiAI())); return; }
    mucHoSo.value = muc;
    _chonTab(3);
  }

  @override
  Widget build(BuildContext context) => PopScope(
      canPop: _o == 0,
      onPopInvokedWithResult: (daRoi, _) { if (!daRoi) _quayLai(); },
      child: Scaffold(
        key: KhungRelic.khung,
        extendBody: true,
        appBar: _o == 1 ? null : AppBar(automaticallyImplyLeading: false, title: const _TieuDe()),
        body: IndexedStack(index: _o, children: [
          SafeArea(top: false, child: HomNay(moHoiRelic: (goiY) { _sangHoi(); _hoi.currentState?.dienGoiY(goiY); })),
          HoiRelic(key: _hoi),
          const SafeArea(top: false, child: DanhSachBanGhi()),
          const SafeArea(top: false, child: HoSo()),
        ]),
        bottomNavigationBar: SafeArea(
          minimum: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: _ThanhNoi(
            chon: _o,
            onChon: (i) {
              HapticFeedback.selectionClick();
              if (i == 0 && _o != 0) lamMoiAction.value++;
              if (i == 3 && _o == 3) mucHoSo.value = null;
              _chonTab(i);
            },
          ),
        ),
      ));
}

class _ThanhNoi extends StatelessWidget {
  const _ThanhNoi({required this.chon, required this.onChon});
  final int chon;
  final void Function(int) onChon;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    Widget muc(int i, String icon, String ten) =>
        Expanded(child: _Muc(chon: chon == i, icon: icon, ten: ten, onTap: () => onChon(i)));
    return Container(
      height: 68,
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: cs.outline),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .08), blurRadius: 24, offset: const Offset(0, 8))],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Row(children: [
        muc(0, 'trang_chu', 'Action'),
        muc(2, 'ban_ghi', 'Record'),
        muc(1, 'tin_nhan', 'Hỏi Relic'),
        muc(3, 'ho_so', 'Hồ sơ'),
      ]),
    );
  }
}

class _Muc extends StatelessWidget {
  const _Muc({required this.chon, required this.icon, required this.ten, required this.onTap});
  final bool chon;
  final String icon;
  final String ten;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final mau = chon ? cs.onSurface : cs.onSurfaceVariant;
    return Semantics(selected: chon, button: true, label: tr(ten), excludeSemantics: true, child: InkResponse(
      onTap: onTap, radius: 32,
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 200), curve: Curves.easeOut,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          decoration: BoxDecoration(color: chon ? cs.surfaceContainerHighest : Colors.transparent, borderRadius: BorderRadius.circular(99)),
          child: IconRelic(icon, co: 24, mau: mau, donSac: !chon),
        ),
        const SizedBox(height: 3),
        Text(ten, maxLines: 1, overflow: TextOverflow.fade, softWrap: false,
            style: TextStyle(fontSize: 11, color: mau, fontWeight: chon ? FontWeight.w600 : FontWeight.w500)),
      ]),
    ));
  }
}

class _TieuDe extends StatelessWidget {
  const _TieuDe();
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ListenableBuilder(listenable: DichVuThe.i, builder: (context, _) {
      final noi = DichVuThe.i.daKetNoi;
      return Semantics(button: true, label: tr(noi ? 'Thẻ Relic: đã nối' : 'Thẻ Relic: chưa nối'), child: GestureDetector(
        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const KetNoiThe())),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const ChuRelic(co: 24),
          const SizedBox(width: 8),
          MoCheo(child: Container(key: ValueKey(noi), width: 9, height: 9, decoration: BoxDecoration(shape: BoxShape.circle, color: noi ? cs.onSurface : null, border: noi ? null : Border.all(color: cs.onSurfaceVariant, width: 1.5)))),
        ]),
      ));
    });
  }
}
