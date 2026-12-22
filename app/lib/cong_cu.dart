import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/material.dart' hide Text, InputDecoration;
import 'giao_dien.dart';
import 'ngon_ngu.dart';
import 'package:file_picker/file_picker.dart';
import 'api.dart';
import 'dang_nhap.dart' show DangNhap;

typedef Truong = (String khoa, String nhan, String kieu, Object? them);

const _thuVi = ['Chủ nhật', 'Thứ 2', 'Thứ 3', 'Thứ 4', 'Thứ 5', 'Thứ 6', 'Thứ 7'], _thuEn = ['Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday'];
List<String> get thuTrongTuan => laAnh ? _thuEn : _thuVi;

final formSo = <String, (String, List<Truong>)>{
  'giao-dich': ('khoản thu chi', [
    ('loai', 'Loại', 'chon', [('chi', 'Chi'), ('thu', 'Thu')]),
    ('so_tien', 'Số tiền', 'chu', '40k hoặc 40000'),
    ('mo_ta', 'Mô tả', 'chu', 'Trưa ăn bún'),
    ('nhom', 'Nhóm', 'goi_y', 'ăn uống'),
  ]),
  'loi-hua': ('việc theo dõi', [
    ('noi_dung', 'Nội dung', 'chu', 'Gửi báo giá'),
    ('han', 'Hạn', 'ngay_gio', null),
  ]),
  'nhac': ('nhắc việc', [('viec', 'Việc', 'chu', 'Gọi khách'), ('luc', 'Lúc', 'ngay_gio', null), ('lap', 'Lặp lại', 'chon', lapNhac)]),
  'lich': ('lịch tuần', [
    ('thu', 'Thứ', 'chon', [for (final i in [1, 2, 3, 4, 5, 6, 0]) ('$i', thuTrongTuan[i])]),
    ('gio_phut', 'Giờ', 'gio', null),
    ('viec', 'Việc', 'chu', 'Học Java'),
  ]),
  'tai-chinh': ('cài đặt tài chính', [
    ('so_du', 'Số dư hiện tại (để trống nếu không đổi)', 'chu', '5tr'),
    ('thu_nhap_thang', 'Thu nhập mỗi tháng', 'chu', '8tr'),
    ('tiet_kiem_thang', 'Muốn để dành mỗi tháng', 'chu', '2tr'),
    ('muc_tieu', 'Mục tiêu tiết kiệm', 'chu', '30tr'),
    ('han', 'Hạn đạt mục tiêu', 'thang', null),
  ]),
};

const gioBanTin = ['', '06:00', '06:30', '07:00', '07:30', '08:00', '08:30', '09:00'];
const lapNhac = [('', 'Một lần'), ('ngay', 'Hằng ngày'), ('ngay_thuong', 'Ngày thường (T2–T6)'), ('tuan', 'Hằng tuần'), ('thang', 'Hằng tháng')];

Future<void> xuatExcel(BuildContext context, String loai) async {
  final tb = ScaffoldMessenger.of(context);
  try {
    final du = await ApiRelic.i.xuatExcel(loai);
    final noi = await FilePicker.saveFile(fileName: 'relic-$loai.xls', bytes: du, mimeType: 'application/vnd.ms-excel');
    if (noi != null) tb.showSnackBar(const SnackBar(content: Text('Đã lưu file Excel.')));
  } on LoiRelic catch (e) {
    tb.showSnackBar(SnackBar(content: Text(e.chu)));
  } catch (_) {
    tb.showSnackBar(const SnackBar(content: Text('Chưa lưu được file, thử lại sau nha.')));
  }
}

String tienVN(Object? v) {
  final n = v is num ? v.round() : int.tryParse('$v') ?? 0;
  final s = n.abs().toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => '.');
  return '${n < 0 ? '-' : ''}$sđ';
}

int docTien(String v) {
  final m = RegExp(r'^(\d+(?:[.,]\d+)*)(k|ng|nghìn|ngàn|tr|triệu|m|tỷ|ty|b)?$').firstMatch(v.trim().toLowerCase().replaceAll(RegExp(r'\s'), ''));
  if (m == null) return 0;
  final so = m[2] != null ? double.tryParse(m[1]!.replaceAll(',', '.')) ?? 0 : double.tryParse(m[1]!.replaceAll(RegExp('[.,]'), '')) ?? 0;
  const he = {'k': 1e3, 'ng': 1e3, 'nghìn': 1e3, 'ngàn': 1e3, 'tr': 1e6, 'triệu': 1e6, 'm': 1e6, 'tỷ': 1e9, 'ty': 1e9, 'b': 1e9};
  return (so * (he[m[2]] ?? 1)).round();
}

String hienNgayGio(String v) {
  final t = DateTime.tryParse(v.replaceFirst(' ', 'T'));
  if (t == null) return v;
  String h(int x) => x.toString().padLeft(2, '0');
  return '${thuTrongTuan[t.weekday % 7]}, ${h(t.day)}/${h(t.month)}/${t.year} · ${h(t.hour)}:${h(t.minute)}';
}

String? hienThang(String? v) {
  final p = (v ?? '').split('-');
  if (p.length < 2 || int.tryParse(p[1]) == null) return null;
  return 'Tháng ${int.parse(p[1])}/${p[0]}';
}

const hetPhienGiuChu = 'Phiên đăng nhập đã hết. Đăng nhập lại để lưu, chữ bạn vừa gõ vẫn còn.';

Future<bool> moFormSo(BuildContext context, String loai, {Map cu = const {}}) async {
  final ok = await moBang<bool>(context: context, isScrollControlled: true, showDragHandle: true,
      builder: (_) => _FormSo(loai: loai, cu: cu));
  return ok == true;
}

class _FormSo extends StatefulWidget {
  const _FormSo({required this.loai, required this.cu});
  final String loai;
  final Map cu;
  @override
  State<_FormSo> createState() => _FormSoState();
}

class _FormSoState extends State<_FormSo> {
  late final (String, List<Truong>) _f = formSo[widget.loai]!;
  late final Map<String, String> _gt = {
    for (final t in _f.$2) t.$1: widget.cu[t.$1] == null ? (t.$3 == 'chon' ? ((t.$4 as List).first as (String, String)).$1 : '') : t.$3 == 'ngay_gio' ? '${widget.cu[t.$1]}'.replaceFirst(' ', 'T') : '${widget.cu[t.$1]}',
  };
  late final _o = {for (final t in _f.$2) if (t.$3 == 'chu' || t.$3 == 'goi_y') t.$1: TextEditingController(text: _gt[t.$1])};
  String? _loi;
  bool _gui = false, _hetPhien = false;
  List<String> _nhomCu = [];
  static const _oTien = {'so_tien', 'so_du', 'thu_nhap_thang', 'tiet_kiem_thang', 'muc_tieu'};

  @override
  void initState() {
    super.initState();
    ApiRelic.dangSoan++;
    for (final k in _oTien) { _o[k]?.addListener(() => setState(() {})); }
    if (_f.$2.any((t) => t.$3 == 'goi_y')) {
      ApiRelic.i.tongQuan().then((d) {
        final ds = {for (final g in (d['giaoDich'] as List? ?? const [])) if ('${g['nhom'] ?? ''}'.trim().isNotEmpty) '${g['nhom']}'.trim()};
        if (mounted) setState(() => _nhomCu = ds.toList());
      }).catchError((_) {});
    }
  }

  Future<void> _chonThang(String k) async {
    final p = (_gt[k] ?? '').split('-');
    final cu = p.length >= 2 ? DateTime(int.tryParse(p[0]) ?? DateTime.now().year, int.tryParse(p[1]) ?? 1) : DateTime.now();
    final ngay = await showDatePicker(context: context, initialDate: cu, firstDate: DateTime(2020), lastDate: DateTime(2100),
        initialDatePickerMode: DatePickerMode.year, helpText: 'Chọn tháng đạt mục tiêu');
    if (ngay == null) return;
    setState(() => _gt[k] = '${ngay.year}-${ngay.month.toString().padLeft(2, '0')}');
  }
  int? get _id => widget.cu['id'] is int ? widget.cu['id'] as int : null;

  Future<void> _chonNgayGio(String k) async {
    final cu = DateTime.tryParse(_gt[k] ?? '') ?? DateTime.now().add(const Duration(hours: 1));
    final ngay = await showDatePicker(context: context, initialDate: cu, firstDate: DateTime(2020), lastDate: DateTime(2100));
    if (ngay == null || !mounted) return;
    final gio = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(cu));
    if (gio == null) return;
    String h(int v) => v.toString().padLeft(2, '0');
    setState(() => _gt[k] = '${ngay.year}-${h(ngay.month)}-${h(ngay.day)}T${h(gio.hour)}:${h(gio.minute)}');
  }

  Future<void> _chonGio(String k) async {
    final p = (_gt[k] ?? '').split(':');
    final gio = await showTimePicker(context: context, initialTime: TimeOfDay(hour: int.tryParse(p.first) ?? 8, minute: p.length > 1 ? int.tryParse(p[1]) ?? 0 : 0));
    if (gio == null) return;
    setState(() => _gt[k] = '${gio.hour.toString().padLeft(2, '0')}:${gio.minute.toString().padLeft(2, '0')}');
  }

  Future<void> _luu() async {
    final du = <String, Object>{for (final e in _gt.entries) e.key: _o[e.key]?.text.trim() ?? e.value};
    if (widget.loai == 'lich') {
      final p = '${du['gio_phut']}'.split(':');
      if (p.length < 2) return setState(() => _loi = 'Chọn giờ nha.');
      du..['gio'] = p[0]..['phut'] = p[1];
    }
    if (_id != null) du['id'] = _id!;
    if (_id != null && widget.loai == 'loi-hua') { for (final k in ['ai_hua', 'cho_ai']) { if (widget.cu[k] != null) du[k] = '${widget.cu[k]}'; } }
    setState(() { _gui = true; _loi = null; });
    try {
      await ApiRelic.i.luuSo(widget.loai, du);
      if (!mounted) return;
      Navigator.pop(context, true);
      if (_hetPhien) ApiRelic.khiDangNhapLai?.call();
    } on LoiRelic catch (e) {
      if (!mounted) return;
      final het = e.du?['het_phien'] == true;
      setState(() { _hetPhien = _hetPhien || het; _loi = het ? hetPhienGiuChu : e.chu; _gui = false; });
    }
  }

  Future<void> _dangNhapLai() async {
    final ok = await Navigator.of(context, rootNavigator: true).push<bool>(MaterialPageRoute(builder: (_) => const DangNhap(quayLai: true)));
    if (ok == true && mounted) await _luu();
  }

  @override
  void dispose() {
    for (final o in _o.values) { o.dispose(); }
    ApiRelic.dangSoan--;
    if (ApiRelic.dangSoan == 0 && !ApiRelic.i.daVao) WidgetsBinding.instance.addPostFrameCallback((_) => ApiRelic.khiHetPhien?.call());
    super.dispose();
  }

  Future<void> _xoa() async {
    final ok = await moHop<bool>(context: context, builder: (c) => AlertDialog(title: const Text('Xoá mục này?'),
        actions: [TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Huỷ')), FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Xoá'))]));
    if (ok != true) return;
    try {
      await ApiRelic.i.xoaSo(widget.loai, _id!);
      if (mounted) Navigator.pop(context, true);
    } on LoiRelic catch (e) {
      if (mounted) setState(() => _loi = e.chu);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tieuDe = widget.loai == 'tai-chinh' ? 'Cài đặt tài chính' : '${_id != null ? 'Sửa' : 'Thêm'} ${_f.$1}';
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, MediaQuery.viewInsetsOf(context).bottom + 20),
      child: SingleChildScrollView(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
        Text(tieuDe, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
        const SizedBox(height: 16),
        for (final (k, nhan, kieu, them) in _f.$2) Padding(padding: const EdgeInsets.only(bottom: 12), child: switch (kieu) {
          'chon' => PopupMenuButton<String>(
              tooltip: '',
              initialValue: _gt[k],
              onSelected: (v) => setState(() => _gt[k] = v),
              itemBuilder: (_) => [for (final (v, t) in them) PopupMenuItem(value: v, child: Text(t))],
              child: InputDecorator(decoration: InputDecoration(labelText: nhan, suffixIcon: const Icon(Icons.expand_more)),
                  child: Text([for (final (v, t) in them as List<(String, String)>) if (v == _gt[k]) t].firstOrNull ?? 'Chưa chọn'))),
          'thang' => InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => _chonThang(k),
              child: InputDecorator(decoration: InputDecoration(labelText: nhan, suffixIcon: const Icon(Icons.calendar_month)),
                  child: Text(hienThang(_gt[k]) ?? 'Chưa chọn', style: TextStyle(color: hienThang(_gt[k]) == null ? cs.onSurfaceVariant : null)))),
          'goi_y' => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              TextField(controller: _o[k], decoration: InputDecoration(labelText: nhan, hintText: them as String?)),
              if (_nhomCu.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 6), child: Wrap(spacing: 6, runSpacing: 4, children: [
                for (final n in _nhomCu.take(12)) ChoiceChip(label: Text(n), selected: _o[k]!.text.trim() == n,
                    onSelected: (_) => setState(() => _o[k]!.text = n)),
              ])),
            ]),
          'ngay_gio' || 'gio' => InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => kieu == 'gio' ? _chonGio(k) : _chonNgayGio(k),
              child: InputDecorator(decoration: InputDecoration(labelText: nhan, suffixIcon: Icon(kieu == 'gio' ? Icons.schedule : Icons.event)),
                  child: Text((_gt[k] ?? '').isEmpty ? 'Chưa chọn' : kieu == 'gio' ? _gt[k]! : hienNgayGio(_gt[k]!), style: TextStyle(color: (_gt[k] ?? '').isEmpty ? cs.onSurfaceVariant : null)))),
          _ => TextField(controller: _o[k],
              decoration: InputDecoration(labelText: nhan, hintText: them as String?,
                  helperText: _oTien.contains(k) && docTien(_o[k]!.text) > 0 ? '= ${tienVN(docTien(_o[k]!.text))}' : null)),
        }),
        if (_loi != null) Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(_loi!, style: TextStyle(color: cs.error))),
        if (_hetPhien) Padding(padding: const EdgeInsets.only(bottom: 8), child: OutlinedButton(onPressed: _dangNhapLai, child: const Text('Đăng nhập lại'))),
        FilledButton(onPressed: _gui ? null : _luu, style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)), child: const Text('Lưu')),
        if (_id != null) TextButton(onPressed: _xoa, child: Text('Xoá', style: TextStyle(color: cs.error))),
      ])),
    );
  }
}

abstract class ManSo extends StatefulWidget {
  const ManSo({super.key});
}

abstract class ManSoState<T extends ManSo> extends State<T> {
  Map? d;
  String? loi;
  String get tieuDe;
  List<Widget> noiDung(Map d);

  @override
  void initState() { super.initState(); tai(); }

  Future<void> tai() async {
    try {
      final m = await ApiRelic.i.tongQuan();
      if (mounted) setState(() { d = m; loi = null; });
    } on LoiRelic catch (e) {
      if (mounted) setState(() => loi = e.chu);
    }
  }

  Future<void> sua(String loai, [Map cu = const {}]) async { if (await moFormSo(context, loai, cu: cu)) await tai(); }

  String? get loaiExcel => null;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(tieuDe), actions: [
          if (loaiExcel != null) IconButton(tooltip: tr('Xuất Excel'), icon: const Icon(Icons.file_download_outlined), onPressed: () => xuatExcel(context, loaiExcel!)),
        ]),
        body: d == null
            ? Center(child: loi == null ? const CircularProgressIndicator() : Text(loi!))
            : RefreshIndicator(onRefresh: tai, child: ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 40), children: noiDung(d!))),
      );
}

class TheSo extends StatelessWidget {
  const TheSo({super.key, required this.child, this.tieuDe});
  final Widget child;
  final String? tieuDe;
  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(18), border: Border.all(color: Theme.of(context).colorScheme.outline)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (tieuDe != null) Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(tieuDe!, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600))),
          child,
        ]),
      );
}

Widget trongSo(BuildContext context, String tieu, String goiY) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(children: [
        Text(tieu, style: const TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 4),
        Text(goiY, textAlign: TextAlign.center, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 13)),
      ]),
    );

List<Map> dsSo(Map d, String k) => d[k] is List ? [for (final x in d[k] as List) if (x is Map) x] : const [];

class ManTaiChinh extends ManSo {
  const ManTaiChinh({super.key});
  @override
  State<ManTaiChinh> createState() => _ManTaiChinhState();
}

class _ManTaiChinhState extends ManSoState<ManTaiChinh> {
  @override
  String get tieuDe => 'Tài chính';
  @override
  String? get loaiExcel => 'giao-dich';

  num _so(Map t, String k) => t[k] is num ? t[k] as num : 0;

  @override
  List<Widget> noiDung(Map d) {
    final cs = Theme.of(context).colorScheme;
    final t = d['tien'] is Map ? d['tien'] as Map : const {};
    final muc = _so(t, 'MUC_TIEU'), tk = _so(t, 'tietKiem');
    final gd = dsSo(d, 'giaoDich');
    return [
      Text('Ghi chi tiêu bằng một câu: "trưa ăn bún 40k".', style: TextStyle(color: cs.onSurfaceVariant)),
      const SizedBox(height: 14),
      TheSo(tieuDe: 'Hôm nay còn được chi', child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(tienVN((_so(t, 'nganSachNgay') - _so(t, 'chiHomNay')).clamp(0, double.infinity)), style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w600, letterSpacing: -.5)),
        Text('Đã chi ${tienVN(_so(t, 'chiHomNay'))} / ${tienVN(_so(t, 'nganSachNgay'))} · tháng này ${tienVN(_so(t, 'chiThang'))}', style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13)),
      ])),
      TheSo(tieuDe: 'Mục tiêu tiết kiệm', child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('${tienVN(tk)} / ${tienVN(muc)}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        ClipRRect(borderRadius: BorderRadius.circular(99), child: LinearProgressIndicator(value: muc > 0 ? (tk / muc).clamp(0.0, 1.0).toDouble() : 0, minHeight: 6, color: cs.onSurface, backgroundColor: cs.surfaceContainerHighest)),
        const SizedBox(height: 6),
        Text('Còn thiếu ${tienVN(_so(t, 'conThieu'))} · cần để dành khoảng ${tienVN(_so(t, 'canDeDanhThang'))}/tháng', style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13)),
      ])),
      Row(children: [
        Expanded(child: FilledButton.icon(onPressed: () => sua('giao-dich'), icon: const Icon(Icons.add), label: const Text('Thêm thu chi'))),
        const SizedBox(width: 10),
        Expanded(child: OutlinedButton(onPressed: () {
          final c = d['taiChinh'] is Map ? d['taiChinh'] as Map : const {};
          sua('tai-chinh', {
            'thu_nhap_thang': c['THU_NHAP_THANG'] ?? t['THU_NHAP_THANG'], 'tiet_kiem_thang': c['TIET_KIEM_THANG'] ?? t['TIET_KIEM_THANG'],
            'muc_tieu': c['MUC_TIEU'] ?? t['MUC_TIEU'], 'han': '${c['HAN'] ?? t['HAN'] ?? ''}'.padRight(7).substring(0, 7).trim(),
          });
        }, child: const Text('Cài đặt tài chính'))),
      ]),
      const SizedBox(height: 12),
      if ('${d['nhom'] ?? ''}'.isNotEmpty) TheSo(tieuDe: 'Chi theo nhóm tháng này', child: Text('${d['nhom']}', style: const TextStyle(height: 1.5))),
      TheSo(tieuDe: 'Giao dịch gần đây', child: gd.isEmpty
          ? trongSo(context, 'Chưa có giao dịch', 'Bấm "Thêm thu chi" hoặc nói "trưa ăn bún 40k".')
          : Column(children: [for (final g in gd.take(30)) ListTile(
              contentPadding: EdgeInsets.zero,
              onTap: () => sua('giao-dich', g),
              title: Text('${g['mo_ta'] ?? g['nhom'] ?? ''}'),
              subtitle: Text('${'${g['luc'] ?? ''}'.length >= 10 ? '${g['luc']}'.substring(5, 10).split('-').reversed.join('/') : ''} · ${g['nhom'] ?? ''}'),
              trailing: Text('${g['loai'] == 'thu' ? '+' : '−'}${tienVN(g['so_tien'])}',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: g['loai'] == 'thu' ? Colors.green.shade700 : null)),
            )])),
    ];
  }
}

class ManViecTheoDoi extends ManSo {
  const ManViecTheoDoi({super.key});
  @override
  State<ManViecTheoDoi> createState() => _ManViecTheoDoiState();
}

class _ManViecTheoDoiState extends ManSoState<ManViecTheoDoi> {
  @override
  String get tieuDe => 'Việc theo dõi';
  @override
  String? get loaiExcel => 'loi-hua';

  Future<void> _xong(int id) async {
    try { await ApiRelic.i.xongViec(id); await tai(); } on LoiRelic catch (e) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.chu))); }
  }

  @override
  List<Widget> noiDung(Map d) => [
        Text('Relic nhắc trước hạn 2 tiếng, tới hạn thì hỏi lại.', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
        const SizedBox(height: 14),
        FilledButton.icon(onPressed: () => sua('loi-hua'), icon: const Icon(Icons.add), label: const Text('Thêm việc theo dõi'),
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48))),
        const SizedBox(height: 14),
        ...dsViecTheoDoi(context, d, sua, _xong),
      ];
}

List<Widget> dsViecTheoDoi(BuildContext context, Map d, Future<void> Function(String, [Map]) sua, Future<void> Function(int) xong) {
    final cs = Theme.of(context).colorScheme;
    final bayGio = DateTime.now().toString().substring(0, 16);
    final hua = dsSo(d, 'hua');
    return [
      if (hua.isEmpty) TheSo(child: trongSo(context, 'Không có việc nào đang theo dõi', 'Relic tự ghi việc từ bản ghi. Hoặc nói "thứ 6 nhà cung cấp gửi báo giá".')),
      for (final h in hua) TheSo(child: InkWell(
        onTap: () => sua('loi-hua', h),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text.rich(TextSpan(children: [
              TextSpan(text: '${h['ai_hua'] ?? 'Bạn'}', style: const TextStyle(fontWeight: FontWeight.w600)),
              if ('${h['cho_ai'] ?? ''}'.isNotEmpty) TextSpan(text: ' → ${h['cho_ai']}', style: TextStyle(color: cs.onSurfaceVariant)),
            ])),
            const SizedBox(height: 2),
            Text('${h['noi_dung'] ?? ''}'),
            const SizedBox(height: 6),
            Text(h['han'] == null ? nn('chưa có hạn', 'no due date') : '${'${h['han']}'.compareTo(bayGio) < 0 ? nn('quá hạn', 'overdue') : nn('hạn', 'due')} ${h['han']}',
                style: TextStyle(fontSize: 12, color: h['han'] != null && '${h['han']}'.compareTo(bayGio) < 0 ? cs.error : cs.onSurfaceVariant)),
          ])),
          if (h['id'] is int) OutlinedButton(onPressed: () => xong(h['id'] as int), child: const Text('Xong')),
        ]),
      )),
    ];
}

class ManLichNhac extends ManSo {
  const ManLichNhac({super.key});
  @override
  State<ManLichNhac> createState() => _ManLichNhacState();
}

class _ManLichNhacState extends ManSoState<ManLichNhac> {
  @override
  String get tieuDe => 'Việc và lịch';
  @override
  String? get loaiExcel => 'loi-hua';

  Future<void> _xong(int id) async {
    try { await ApiRelic.i.xongViec(id); await tai(); } on LoiRelic catch (e) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.chu))); }
  }

  @override
  List<Widget> noiDung(Map d) {
    final cs = Theme.of(context).colorScheme;
    final nhac = dsSo(d, 'nhacDs').isNotEmpty ? dsSo(d, 'nhacDs') : dsSo(d, 'nhac'), lich = dsSo(d, 'lichDs');
    String hai(Object? v) => '${v ?? 0}'.padLeft(2, '0');
    return [
      Text('Lời nhắc của bạn, việc người khác hứa làm, lịch hằng tuần. Thêm bằng cách nói với Relic, ví dụ "thứ 6 nhà cung cấp gửi báo giá".', style: TextStyle(color: cs.onSurfaceVariant)),
      const SizedBox(height: 14),
      Row(children: [
        Expanded(child: FilledButton.icon(onPressed: () => sua('nhac'), icon: const Icon(Icons.add), label: const Text('Nhắc việc'))),
        const SizedBox(width: 10),
        Expanded(child: OutlinedButton.icon(onPressed: () => sua('lich'), icon: const Icon(Icons.add), label: const Text('Lịch tuần'))),
      ]),
      const SizedBox(height: 8),
      TheSo(tieuDe: 'Nhắc sắp tới', child: nhac.isEmpty
          ? trongSo(context, 'Chưa có nhắc việc', 'Bấm "Nhắc việc" hoặc nói "mai 9h nhắc mình họp", "sáng nào cũng 7h nhắc uống thuốc" (nhắc lặp, gói Pro).')
          : Column(children: [for (final n in nhac) ListTile(
              contentPadding: EdgeInsets.zero, onTap: () => sua('nhac', n),
              leading: Text('${n['luc'] ?? ''}'.length >= 16 ? '${n['luc']}'.substring(5, 16).replaceFirst('-', '/') : '${n['luc'] ?? ''}', style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13)),
              title: Text('${n['viec'] ?? ''}'),
              subtitle: '${n['lap'] ?? ''}'.isEmpty ? null : Text('Lặp ${lapNhac.firstWhere((x) => x.$1 == n['lap'], orElse: () => ('', '')).$2.toLowerCase()}'),
            )])),
      const SizedBox(height: 6),
      Row(children: [
        const Expanded(child: Text('Người khác hứa làm', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600))),
        TextButton.icon(onPressed: () => sua('loi-hua'), icon: const Icon(Icons.add, size: 18), label: const Text('Thêm việc theo dõi')),
      ]),
      Text('Relic nhắc trước hạn 2 tiếng, tới hạn thì hỏi lại.', style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13)),
      const SizedBox(height: 8),
      ...dsViecTheoDoi(context, d, sua, _xong),
      const SizedBox(height: 6),
      TheSo(tieuDe: 'Lịch trong tuần', child: lich.isEmpty
          ? trongSo(context, 'Chưa có lịch tuần', 'Bấm "Lịch tuần" hoặc nói "T2 8h học Java".')
          : Column(children: [for (final l in lich) ListTile(
              contentPadding: EdgeInsets.zero,
              onTap: () => sua('lich', {...l, 'gio_phut': '${hai(l['gio'])}:${hai(l['phut'])}'}),
              leading: Text('${thuTrongTuan[(l['thu'] is int ? l['thu'] as int : 0) % 7]} ${hai(l['gio'])}:${hai(l['phut'])}', style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13)),
              title: Text('${l['viec'] ?? ''}'),
            )])),
    ];
  }
}

const thuVienMau = [
  ('tu_dong', 'Chung', 'Tự động', 'Relic tự nhận ra đây là họp, gọi điện hay bài giảng rồi chọn cách viết.'),
  ('hop', 'Công việc', 'Biên bản họp', 'Quyết định đã chốt, con số, ai làm gì trước khi nào.'),
  ('dao_tao', 'Công việc', 'Đào tạo nội bộ', 'Quy trình, quy định, mẹo thực hành, viết thành tài liệu hướng dẫn.'),
  ('phong_van', 'Công việc', 'Phỏng vấn', 'Từng câu hỏi chính và ý trả lời, điểm mạnh, điểm cần làm rõ.'),
  ('gap_khach', 'Bán hàng', 'Gặp khách hàng', 'Khách cần gì, băn khoăn gì, mình nhận gửi gì.'),
  ('cuoc_goi', 'Bán hàng', 'Cuộc gọi', 'Lý do gọi, giá, số lượng, ngày giờ đã chốt, ai gọi lại.'),
  ('tu_van', 'Bán hàng', 'Buổi tư vấn', 'Tình huống, các phương án kèm ưu nhược điểm, khuyến nghị.'),
  ('bai_giang', 'Học tập', 'Bài giảng', 'Khái niệm, công thức, ví dụ, lời dặn về bài thi, dàn ý để ôn.'),
  ('kham_benh', 'Sức khoẻ', 'Buổi khám', 'Triệu chứng, chẩn đoán, thuốc và liều dùng đúng lời bác sĩ, ngày tái khám.'),
  ('y_tuong', 'Cá nhân', 'Ghi ý tưởng', 'Nói một mình: tách từng ý, nhóm theo chủ đề, việc tự nhắc mình làm.'),
  ('nho_giup', 'Cá nhân', 'Nhớ giùm', 'Một thông tin ngắn cần nhớ (chỗ gửi xe, mật mã cửa), sau hỏi Relic là ra.'),
  ('nhat_ky', 'Cá nhân', 'Nhật ký', 'Kể lại một ngày: đã làm gì, thấy sao, mai làm gì.'),
];

class ManMauTomTat extends ManSo {
  const ManMauTomTat({super.key});
  @override
  State<ManMauTomTat> createState() => _ManMauTomTatState();
}

class _ManMauTomTatState extends ManSoState<ManMauTomTat> {
  String _nhom = 'Tất cả';
  @override
  String get tieuDe => 'Mẫu tóm tắt';

  Future<void> _chon(String k) async {
    try { await ApiRelic.i.chonMau(k); await tai(); } on LoiRelic catch (e) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.chu))); }
  }

  @override
  List<Widget> noiDung(Map d) {
    final cs = Theme.of(context).colorScheme;
    final dang = '${d['mau'] ?? 'tu_dong'}';
    final nhom = ['Tất cả', ...{for (final m in thuVienMau) m.$2}];
    return [
      Text('Chọn cách Relic viết biên bản cho bản ghi mới.', style: TextStyle(color: cs.onSurfaceVariant)),
      const SizedBox(height: 12),
      Wrap(spacing: 8, runSpacing: 8, children: [for (final n in nhom) ChoiceChip(label: Text(n), selected: n == _nhom, onSelected: (_) => setState(() => _nhom = n))]),
      const SizedBox(height: 14),
      for (final (k, n, ten, mo) in thuVienMau) if (_nhom == 'Tất cả' || n == _nhom) TheSo(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(n, style: TextStyle(color: cs.onSurfaceVariant, fontSize: 12)),
        Text(ten, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        const SizedBox(height: 4),
        Text(mo, style: TextStyle(color: cs.onSurfaceVariant, height: 1.45)),
        const SizedBox(height: 10),
        dang == k
            ? OutlinedButton(onPressed: null, child: const Text('Đang dùng'))
            : FilledButton(onPressed: () => _chon(k), child: const Text('Dùng mẫu này')),
      ])),
    ];
  }
}

class KhoiTin extends StatefulWidget {
  const KhoiTin({super.key, required this.chu, this.khung = true, this.vietLai = true, this.nhom = false});
  final String chu;
  final bool khung, vietLai, nhom;
  @override
  State<KhoiTin> createState() => _KhoiTinState();
}

class _KhoiTinState extends State<KhoiTin> {
  late String _chu = widget.chu;
  bool _dang = false;

  Future<void> _vietLai(String kieu) async {
    var yeuCau = '';
    if (kieu.isEmpty) {
      final o = TextEditingController();
      final kq = await moHop<String>(context: context, builder: (c) => AlertDialog(
        title: const Text('Bạn muốn sửa tin thế nào?'),
        content: TextField(controller: o, autofocus: true, minLines: 1, maxLines: 3, decoration: const InputDecoration(hintText: 'Vd: thêm là em gửi kèm file báo giá')),
        actions: [TextButton(onPressed: () => Navigator.pop(c), child: const Text('Thôi')), FilledButton(onPressed: () => Navigator.pop(c, o.text), child: const Text('Viết lại'))],
      ));
      if (kq == null || kq.trim().isEmpty) return;
      yeuCau = kq;
    }
    setState(() => _dang = true);
    try {
      final moi = await ApiRelic.i.vietLaiTin(_chu, kieu, yeuCau);
      if (mounted) setState(() => _chu = moi);
    } on LoiRelic catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.chu)));
    } finally {
      if (mounted) setState(() => _dang = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final chu = SelectableText(_chu, style: TextStyle(height: 1.5, color: _dang ? cs.onSurfaceVariant : cs.onSurface));
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      widget.khung ? Container(width: double.infinity, padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: cs.surfaceContainerHighest, borderRadius: BorderRadius.circular(10)), child: chu) : chu,
      const SizedBox(height: 8),
      nutGuiTin(context, _chu, nhom: widget.nhom),
      if (widget.vietLai) Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: 2, children: [
        Text('Viết lại:', style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13)),
        for (final (k, t) in const [('trang_trong', 'Trang trọng hơn'), ('than', 'Thân hơn'), ('ngan', 'Ngắn hơn'), ('', 'Theo ý bạn…')])
          TextButton(onPressed: _dang ? null : () => _vietLai(k), child: Text(t, style: const TextStyle(fontSize: 13))),
      ]),
    ]);
  }
}

Widget nutGuiTin(BuildContext context, String chu, {bool nhom = false}) {
  final tb = ScaffoldMessenger.of(context);
  Future<void> chep([String bao = 'Đã chép tin nhắn.']) async { await Clipboard.setData(ClipboardData(text: chu)); tb.showSnackBar(SnackBar(content: Text(bao))); }
  return Wrap(spacing: 8, runSpacing: 4, children: [
    FilledButton.icon(style: FilledButton.styleFrom(minimumSize: const Size(72, 40)), onPressed: () => SharePlus.instance.share(ShareParams(text: chu)), icon: const Icon(Icons.ios_share, size: 18), label: const Text('Gửi…')),
    OutlinedButton(style: OutlinedButton.styleFrom(minimumSize: const Size(72, 40)), onPressed: () => launchUrl(Uri.parse('sms:${Theme.of(context).platform == TargetPlatform.iOS ? '&' : '?'}body=${Uri.encodeComponent(chu)}')), child: const Text('iMessage / SMS')),
    OutlinedButton(style: OutlinedButton.styleFrom(minimumSize: const Size(72, 40)), onPressed: () async {
      await chep(nhom ? 'Đã chép tin. Chọn nhóm rồi dán.' : 'Đã chép tin, chọn người nhận trong Zalo rồi dán vào nha.');
      if (!await launchUrl(Uri.parse('zalo://'), mode: LaunchMode.externalApplication)) await launchUrl(Uri.parse('https://chat.zalo.me/'), mode: LaunchMode.externalApplication);
    }, child: const Text('Zalo')),
    OutlinedButton(style: OutlinedButton.styleFrom(minimumSize: const Size(72, 40)), onPressed: () => launchUrl(Uri.parse('https://t.me/share/url?url=%20&text=${Uri.encodeComponent(chu)}'), mode: LaunchMode.externalApplication), child: const Text('Telegram')),
    OutlinedButton(style: OutlinedButton.styleFrom(minimumSize: const Size(72, 40)), onPressed: () => launchUrl(Uri.parse('https://wa.me/?text=${Uri.encodeComponent(chu)}'), mode: LaunchMode.externalApplication), child: const Text('WhatsApp')),
    OutlinedButton(style: OutlinedButton.styleFrom(minimumSize: const Size(72, 40)), onPressed: () => launchUrl(Uri.parse('https://mail.google.com/mail/?view=cm&fs=1&body=${Uri.encodeComponent(chu)}'), mode: LaunchMode.externalApplication), child: const Text('Gmail')),
    TextButton(onPressed: chep, child: const Text('Chép')),
  ]);
}

Future<void> moTinNhom(BuildContext context, int id) {
  var link = '';
  var tin = ApiRelic.i.tinNhom(id);
  return moBang(context: context, isScrollControlled: true, showDragHandle: true,
    builder: (c) => StatefulBuilder(builder: (c, datLai) => DraggableScrollableSheet(expand: false, initialChildSize: .7, builder: (c, cuon) => FutureBuilder<String>(
      key: ValueKey(link),
      future: tin,
      builder: (c, s) {
        final cs = Theme.of(c).colorScheme;
        return ListView(controller: cuon, padding: const EdgeInsets.fromLTRB(20, 0, 20, 24), children: [
          const Text('Gửi vào nhóm Zalo', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text('Relic không tự gửi. Bấm Zalo, chọn nhóm rồi dán.', style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13)),
          const SizedBox(height: 12),
          if (s.hasError) Text(s.error is LoiRelic ? (s.error as LoiRelic).chu : 'Relic chưa dựng được tin, thử lại sau chút nha.')
          else if (!s.hasData) const Text('Đang dựng tin…')
          else KhoiTin(key: ValueKey(s.data), chu: s.data!, vietLai: false, nhom: true),
          CheckboxListTile(contentPadding: EdgeInsets.zero, controlAffinity: ListTileControlAffinity.leading, value: link.isNotEmpty,
            title: const Text('Kèm link xem đủ (hết hạn sau 30 ngày)', style: TextStyle(fontSize: 14)),
            onChanged: s.connectionState == ConnectionState.waiting ? null : (bat) async {
              try { link = bat == true ? await ApiRelic.i.taoLinkBanGhi(id) : ''; } on LoiRelic catch (e) { if (c.mounted) ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(e.chu))); return; }
              datLai(() => tin = ApiRelic.i.tinNhom(id, link));
            }),
        ]);
      },
    ))));
}

Future<void> moSoanTinSauHop(BuildContext context, int id) => moBang(context: context, isScrollControlled: true, showDragHandle: true,
    builder: (c) => DraggableScrollableSheet(expand: false, initialChildSize: .7, builder: (c, cuon) => FutureBuilder<List<Map>>(
      future: ApiRelic.i.soanTinSauHop(id),
      builder: (c, s) {
        final cs = Theme.of(c).colorScheme;
        if (s.hasError) return Padding(padding: const EdgeInsets.all(20), child: Text(s.error is LoiRelic ? (s.error as LoiRelic).chu : 'Relic chưa soạn được, thử lại sau chút nha.'));
        if (!s.hasData) return const Padding(padding: EdgeInsets.all(20), child: Text('Relic đang soạn tin cho từng người…'));
        final ds = s.data!;
        return ListView(controller: cuon, padding: const EdgeInsets.fromLTRB(20, 0, 20, 24), children: [
          const Text('Tin cho từng người', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text(ds.isEmpty ? 'Cuộc này chưa có việc nào giao qua lại với người khác để soạn tin.' : 'Relic không tự gửi. Xem lại rồi bấm gửi nha.', style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13)),
          for (final t in ds) Card(margin: const EdgeInsets.only(top: 12), child: Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${t['nguoi']}', style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            KhoiTin(chu: '${t['chu']}', khung: false),
          ]))),
        ]);
      },
    )));
