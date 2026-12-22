import 'package:flutter/material.dart' hide Text, InputDecoration;
import 'giao_dien.dart';
import 'ngon_ngu.dart';
import 'api.dart';
import 'huong_dan_du_lieu.dart';
import 'them_tinh_nang.dart';

Future<void> hoiVaiTroNeuCan(BuildContext context) async {
  if (ApiRelic.i.xemThu) return;
  try {
    final d = await ApiRelic.i.taiKhoan();
    final h = d['hoSo'];
    if (h is! Map || h['da_chon'] == true || !context.mounted) return;
    await moSuaThongTin(context, d, lanDau: true);
  } catch (_) {}
}

Future<bool?> moSuaThongTin(BuildContext context, Map d, {bool lanDau = false}) => moBang<bool>(
      context: context, isScrollControlled: true, showDragHandle: true,
      builder: (_) => _SuaThongTin(d: d, lanDau: lanDau),
    );

class _SuaThongTin extends StatefulWidget {
  const _SuaThongTin({required this.d, required this.lanDau});
  final Map d;
  final bool lanDau;
  @override
  State<_SuaThongTin> createState() => _SuaThongTinState();
}

class _SuaThongTinState extends State<_SuaThongTin> {
  late final Map _h = widget.d['hoSo'] is Map ? widget.d['hoSo'] as Map : const {};
  late final Map _tk = widget.d['taiKhoan'] is Map ? widget.d['taiKhoan'] as Map : const {};
  late final _ten = TextEditingController(text: '${_tk['ten'] ?? ''}');
  late final _sdt = TextEditingController(text: '${_tk['sdt'] ?? ''}');
  late final Set<String> _vt = {...(_h['vai_tro'] as List? ?? []).map((e) => '$e')};
  late final Set<String> _nd = {...(_h['noi_dung'] as List? ?? []).map((e) => '$e')};
  bool _dangLuu = false;

  List<String> _ds(String k) => ((_h['lua_chon'] as Map?)?[k] as List? ?? []).map((e) => '$e').toList();

  Future<void> _luu({bool boQua = false}) async {
    setState(() => _dangLuu = true);
    try {
      await ApiRelic.i.luuHoSo(boQua
          ? {'vai_tro': const <String>[], 'noi_dung': const <String>[]}
          : {'ten': _ten.text, 'sdt': _sdt.text, 'vai_tro': _vt.toList(), 'noi_dung': _nd.toList()});
      if (mounted) Navigator.of(context).pop(true);
    } on LoiRelic catch (e) {
      if (mounted) { setState(() => _dangLuu = false); ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.chu))); }
    }
  }

  Widget _chips(String tieu, List<String> ds, Set<String> chon) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(padding: const EdgeInsets.only(top: 18, bottom: 8), child: Text(tieu, style: const TextStyle(fontWeight: FontWeight.w600))),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final x in ds) FilterChip(label: Text(x), selected: chon.contains(x), showCheckmark: false,
              onSelected: (b) => setState(() => b ? chon.add(x) : chon.remove(x))),
        ]),
      ]);

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.of(context).viewInsets.bottom),
        child: SingleChildScrollView(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(widget.lanDau ? 'Chào bạn! Bạn dùng Relic cho việc gì?' : 'Thông tin của bạn', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
          if (widget.lanDau) Padding(padding: const EdgeInsets.only(top: 4), child: Text('Chọn để Relic gợi ý cho hợp. Đổi lại được trong Hồ sơ.', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant))),
          ...[
            const SizedBox(height: 16),
            TextField(controller: _ten, maxLength: 60, decoration: const InputDecoration(labelText: 'Tên của bạn', counterText: '')),
            const SizedBox(height: 12),
            TextField(controller: _sdt, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'Số điện thoại (không bắt buộc)')),
          ],
          _chips('Vai trò của bạn', _ds('vai_tro'), _vt),
          _chips('Bạn hay dùng Relic khi', _ds('noi_dung'), _nd),
          const SizedBox(height: 22),
          FilledButton(onPressed: _dangLuu ? null : _luu, child: const Text('Lưu')),
          TextButton(onPressed: _dangLuu ? null : () => widget.lanDau ? _luu(boQua: true) : Navigator.of(context).pop(), child: Text(widget.lanDau ? 'Để sau' : 'Huỷ')),
        ])),
      );
}

class TheThongTin extends StatelessWidget {
  const TheThongTin({super.key, required this.d, required this.onDoi});
  final Map? d;
  final VoidCallback onDoi;
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tk = d?['taiKhoan'] is Map ? d!['taiKhoan'] as Map : const {};
    final h = d?['hoSo'] is Map ? d!['hoSo'] as Map : const {};
    String ds(Object? v) => (v as List? ?? []).join(', ');
    Widget dong(String nhan, String gt) => Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(width: 120, child: Text(nhan, style: TextStyle(color: cs.onSurfaceVariant))),
          Expanded(child: Text(gt.isEmpty ? 'Chưa có' : gt, style: TextStyle(color: gt.isEmpty ? cs.onSurfaceVariant : null))),
        ]));
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        const Expanded(child: Text('Thông tin của bạn', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600))),
        TextButton(onPressed: d == null ? null : () async { if (await moSuaThongTin(context, d!) == true) onDoi(); }, child: const Text('Sửa')),
      ]),
      dong(nn('Tên', 'Your name'), '${tk['ten'] ?? ''}'.trim()),
      dong('Email', '${tk['email'] ?? ''}'),
      dong('Số điện thoại', '${tk['sdt'] ?? ''}'),
      dong('Vai trò', ds(h['vai_tro'])),
      dong('Hay dùng khi', ds(h['noi_dung'])),
    ]);
  }
}

class ManHuongDan extends StatefulWidget {
  const ManHuongDan({super.key});
  @override
  State<ManHuongDan> createState() => _ManHuongDanState();
}

class _ManHuongDanState extends State<ManHuongDan> {
  String _q = '';
  @override
  Widget build(BuildContext context) {
    final ds = (laAnh ? huongDanSuDungEn : huongDanSuDung).where((m) => _q.isEmpty || '${m.$1} ${m.$2}'.toLowerCase().contains(_q)).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Hướng dẫn sử dụng')),
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 32), children: [
        const HoiCachDung(),
        const SizedBox(height: 18),
        TextField(decoration: const InputDecoration(hintText: 'Tìm trong hướng dẫn', prefixIcon: Icon(Icons.search)),
            onChanged: (v) => setState(() => _q = v.trim().toLowerCase())),
        const SizedBox(height: 8),
        for (final (cau, tra) in ds) ExpansionTile(tilePadding: EdgeInsets.zero, title: Text(cau, style: const TextStyle(fontWeight: FontWeight.w600)),
            expandedAlignment: Alignment.topLeft, childrenPadding: const EdgeInsets.only(bottom: 14), children: [Text(tra, style: const TextStyle(height: 1.5))]),
        if (ds.isEmpty) const Padding(padding: EdgeInsets.all(24), child: Text('Chưa tìm thấy mục phù hợp.', textAlign: TextAlign.center)),
      ]),
    );
  }
}
