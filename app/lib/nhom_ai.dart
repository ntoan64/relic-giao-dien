import 'package:flutter/material.dart' hide Text, InputDecoration;
import 'ngon_ngu.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'api.dart';
import 'giao_dien.dart';
import 'ban_ghi.dart';
import 'cong_cu.dart';

void baoNhanh(BuildContext context, String chu) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(chu)));

Future<bool> hoiChac(BuildContext context, String tieu, String noiDung, String nut) async =>
    await moHop<bool>(context: context, builder: (c) => AlertDialog(title: Text(tieu), content: Text(noiDung), actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Huỷ')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(nut)),
        ])) ==
    true;

class ManNhom extends StatefulWidget {
  const ManNhom({super.key});
  @override
  State<ManNhom> createState() => _ManNhomState();
}

class _ManNhomState extends State<ManNhom> {
  List<Map>? _ds;
  String? _loi;
  final _ten = TextEditingController(), _ma = TextEditingController();
  final _email = <int, TextEditingController>{};
  final _link = <int, (String, String)>{};

  @override
  void initState() { super.initState(); _tai(); }

  @override
  void dispose() { _ten.dispose(); _ma.dispose(); for (final o in _email.values) { o.dispose(); } super.dispose(); }

  Future<void> _tai() async {
    try {
      final d = await ApiRelic.i.dsNhom();
      if (mounted) setState(() { _ds = d; _loi = null; });
    } on LoiRelic catch (e) {
      if (mounted) setState(() => _loi = e.chu);
    }
  }

  Future<void> _lam(Future<void> Function() viec) async {
    try { await viec(); await _tai(); } on LoiRelic catch (e) { if (mounted) baoNhanh(context, e.chu); }
  }

  Future<void> _moi(int id, bool quaEmail) async {
    final email = quaEmail ? _email[id]!.text.trim() : '';
    if (quaEmail && !email.contains('@')) return baoNhanh(context, 'Nhập Gmail của người muốn mời nha.');
    try {
      final d = await ApiRelic.i.moiNhom(id, email);
      final link = '${d['link'] ?? ''}';
      await Clipboard.setData(ClipboardData(text: link));
      setState(() => _link[id] = (link, d['da_gui'] == true
          ? 'Đã gửi thư mời tới ${d['email']}. Link hết hạn sau 7 ngày.'
          : '${d['email'] ?? ''}'.isNotEmpty
              ? 'Đã chép link. Gửi cho ${d['email']} (chỉ tài khoản đó vào được). Hết hạn sau 7 ngày.'
              : 'Đã chép link. Ai có link đều vào được nhóm (dùng 1 lần, hết hạn sau 7 ngày).'));
    } on LoiRelic catch (e) {
      if (mounted) baoNhanh(context, e.chu);
    }
  }

  Future<void> _vao() async {
    final m = RegExp(r'([A-Za-z0-9_-]{16,})\s*$').firstMatch(_ma.text.trim());
    if (m == null) return baoNhanh(context, 'Dán link mời hoặc mã mời nhóm nha.');
    try {
      final d = await ApiRelic.i.vaoNhom(m.group(1)!);
      _ma.clear();
      if (mounted) baoNhanh(context, d['da_o_trong'] == true ? 'Bạn đã ở trong nhóm này rồi.' : 'Đã vào nhóm.');
      await _tai();
    } on LoiRelic catch (e) {
      if (mounted) baoNhanh(context, e.chu);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final mo = TextStyle(color: cs.onSurfaceVariant, fontSize: 13);
    return Scaffold(
      appBar: AppBar(title: const Text('Nhóm')),
      body: _ds == null
          ? Center(child: _loi == null ? const CircularProgressIndicator() : Text(_loi!))
          : RefreshIndicator(onRefresh: _tai, child: ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 40), children: [
              Text('Chia sẻ bản ghi cho cả nhóm cùng xem biên bản và việc cần làm.', style: TextStyle(color: cs.onSurfaceVariant)),
              const SizedBox(height: 14),
              TheSo(tieuDe: 'Tạo nhóm mới', child: Row(children: [
                Expanded(child: TextField(controller: _ten, decoration: const InputDecoration(hintText: 'Tên nhóm, ví dụ: Nhóm vận hành'))),
                const SizedBox(width: 8),
                FilledButton(onPressed: () { if (_ten.text.trim().isEmpty) return; _lam(() async { await ApiRelic.i.taoNhom(_ten.text); _ten.clear(); }); }, style: FilledButton.styleFrom(minimumSize: const Size(72, 48)), child: const Text('Tạo')),
              ])),
              TheSo(tieuDe: 'Vào nhóm bằng link mời', child: Row(children: [
                Expanded(child: TextField(controller: _ma, decoration: const InputDecoration(hintText: 'Dán link hoặc mã mời'))),
                const SizedBox(width: 8),
                OutlinedButton(onPressed: _vao, style: OutlinedButton.styleFrom(minimumSize: const Size(72, 48)), child: const Text('Vào')),
              ])),
              if (_ds!.isEmpty) TheSo(child: trongSo(context, 'Bạn chưa ở nhóm nào', 'Tạo nhóm rồi mời người khác bằng Gmail hoặc link.')),
              for (final n in _ds!) TheSo(tieuDe: '${n['ten']}${n['la_chu'] == true ? nn(' · bạn tạo', ' · created by you') : ''}', child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Text([for (final t in (n['thanh_vien'] as List? ?? const [])) if (t is Map) t['la_ban'] == true ? 'Bạn' : '${t['ten']}'].join(', '), style: mo),
                const SizedBox(height: 8),
                if ((n['ban_ghi'] as List? ?? const []).isEmpty) Text('Chưa có bản ghi nào được chia sẻ.', style: mo),
                for (final b in (n['ban_ghi'] as List? ?? const []).whereType<Map>().take(10)) ListTile(
                  contentPadding: EdgeInsets.zero, dense: true,
                  title: Text('${b['tieu_de'] ?? ''}'),
                  subtitle: Text('${b['nguoi'] ?? ''} · ${'${b['luc'] ?? ''}'.length >= 10 ? '${b['luc']}'.substring(5, 10).split('-').reversed.join('/') : ''}'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: b['id'] is int ? () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => ChiTietBanGhi(id: b['id'] as int))) : null,
                ),
                const SizedBox(height: 8),
                TextField(controller: _email.putIfAbsent(n['id'] as int, TextEditingController.new), keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(hintText: 'Gmail người muốn mời')),
                const SizedBox(height: 8),
                Row(children: [
                  Expanded(child: FilledButton(onPressed: () => _moi(n['id'] as int, true), child: const Text('Gửi lời mời'))),
                  const SizedBox(width: 8),
                  Expanded(child: OutlinedButton(onPressed: () => _moi(n['id'] as int, false), child: const Text('Tạo link'))),
                ]),
                if (_link[n['id']] case (final link, final ghi)) Padding(padding: const EdgeInsets.only(top: 8), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  SelectableText(link, style: const TextStyle(fontSize: 13)),
                  Text(ghi, style: mo),
                ])),
                Align(alignment: Alignment.centerLeft, child: TextButton(
                  onPressed: () async {
                    final chu = n['la_chu'] == true;
                    if (!await hoiChac(context, chu ? 'Xoá nhóm?' : 'Rời nhóm?',
                        chu ? 'Mọi bản ghi trong nhóm thôi chia sẻ (bản ghi của từng người vẫn còn).' : 'Bản ghi bạn đã chia sẻ vào nhóm sẽ thôi chia sẻ.', chu ? 'Xoá' : 'Rời')) { return; }
                    await _lam(() => ApiRelic.i.roiNhom(n['id'] as int));
                  },
                  child: Text(n['la_chu'] == true ? 'Xoá nhóm' : 'Rời nhóm', style: TextStyle(color: cs.error)),
                )),
              ])),
            ])),
    );
  }
}

const huongDanAI = {'chung': 'Mở phần kết nối (Connectors hoặc MCP) trong AI bạn đang dùng, chọn thêm kết nối tuỳ chỉnh rồi dán link.'};

const trangKetNoiAI = <String, String?>{
  'Claude': 'https://claude.ai/settings/connectors',
  'ChatGPT': 'https://chatgpt.com/#settings/Connectors',
  'Gemini': 'https://gemini.google.com/app',
  'Grok': 'https://grok.com/connectors',
  'Muse': null,
};

class ManKetNoiAI extends StatefulWidget {
  const ManKetNoiAI({super.key});
  @override
  State<ManKetNoiAI> createState() => _ManKetNoiAIState();
}

class _ManKetNoiAIState extends State<ManKetNoiAI> {
  List<Map>? _ds;
  bool _chiDoc = true;
  String? _link, _loi;

  @override
  void initState() { super.initState(); _tai(); }

  Future<void> _tai() async {
    try {
      ApiRelic.i.quyenAIChiDoc().then((v) { if (mounted) setState(() => _chiDoc = v); }, onError: (_) {});
      final d = await ApiRelic.i.dsMaAI();
      if (mounted) setState(() { _ds = d; _loi = null; });
    } on LoiRelic catch (e) {
      if (mounted) setState(() => _loi = e.chu);
    }
  }

  Future<void> _tao() async {
    try {
      final l = await ApiRelic.i.taoMaAI('', chiDoc: _chiDoc);
      await Clipboard.setData(ClipboardData(text: l));
      setState(() => _link = l);
      await _tai();
    } on LoiRelic catch (e) {
      if (mounted) baoNhanh(context, e.chu);
    }
  }

  Future<void> _datQuyen(bool chiDoc) async {
    final cu = _chiDoc;
    setState(() { _chiDoc = chiDoc; _link = null; });
    try { await ApiRelic.i.datQuyenAIChiDoc(chiDoc); } on LoiRelic catch (e) { if (mounted) { setState(() => _chiDoc = cu); baoNhanh(context, e.chu); } }
  }

  Future<void> _moAI(String? url) async {
    await Clipboard.setData(ClipboardData(text: ApiRelic.i.diaChiDangNhapAI));
    if (url == null) { if (mounted) baoNhanh(context, 'Đã chép địa chỉ kết nối. Mở trang Kết nối của AI rồi dán.'); return; }
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }

  static String _hoatDong(Map k) {
    final h = k['hoat_dong'];
    if (h is! Map || k['lan_cuoi'] == null) return '';
    final n = (h['hom_nay'] as num?)?.toInt() ?? 0, bg = (h['ban_ghi'] as List? ?? []).map((x) => '#$x').join(', ');
    if (n == 0) return nn('\nHôm nay chưa đọc gì.', '\nNothing read today.');
    return nn('\nHôm nay: $n lần hỏi Relic', '\nToday: $n requests') + (bg.isEmpty ? '' : nn(', đã đọc bản ghi $bg', ', read recordings $bg'));
  }
  static String _tenAI(Map k) { final t = '${k['ten'] ?? ''}'; return t.isEmpty || RegExp(r'^AI \S+$').hasMatch(t) ? 'Link mới' : t; }
  static String _gio(Object? l) { final s = '$l'; return s.length >= 16 ? '${s.substring(8, 10)}/${s.substring(5, 7)} ${s.substring(11, 16)}' : s; }

  Future<void> _ngat(Map k) async {
    if (!await hoiChac(context, 'Ngắt kết nối ${_tenAI(k)}?', 'AI này sẽ không đọc được Relic nữa.', 'Ngắt')) return;
    try { await ApiRelic.i.khoaMaAI(k['id'] as int); setState(() => _link = null); await _tai(); } on LoiRelic catch (e) { if (mounted) baoNhanh(context, e.chu); }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final mo = TextStyle(color: cs.onSurfaceVariant, fontSize: 13);
    return Scaffold(
      appBar: AppBar(title: Text(nn('Kết nối AI', 'Connect an AI'))),
      body: _ds == null
          ? Center(child: _loi == null ? const CircularProgressIndicator() : Text(_loi!))
          : ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 40), children: [
              Text('Dùng Relic ngay trong ChatGPT, Claude hay AI bạn đang dùng: hỏi về các buổi họp, việc và lời nhắc của bạn.', style: TextStyle(color: cs.onSurfaceVariant)),
              const SizedBox(height: 14),
              TheSo(tieuDe: 'Quyền của AI', child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                SegmentedButton<bool>(
                  segments: const [ButtonSegment(value: true, label: Text('Chỉ đọc')), ButtonSegment(value: false, label: Text('Đọc và sắp xếp việc, nhắc'))],
                  selected: {_chiDoc},
                  onSelectionChanged: (v) => _datQuyen(v.first),
                ),
                const SizedBox(height: 6),
                Text(_chiDoc ? 'AI chỉ đọc bản ghi, việc và nhắc, không thêm gì.' : 'AI sửa việc, đặt hoặc dời nhắc, tóm tắt lại bản ghi khi bạn nhờ, có ghi tên AI và hoàn tác được 10 phút. Thêm việc, huỷ nhắc, đánh dấu xong và nhớ giùm thì chờ bạn xác nhận.', style: mo),
              ])),
              TheSo(tieuDe: 'Mở AI của bạn', child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Wrap(spacing: 8, runSpacing: 4, children: [
                  for (final e in trangKetNoiAI.entries) OutlinedButton(onPressed: () => _moAI(e.value), child: Text(e.key)),
                ]),
                const SizedBox(height: 6),
                Text('Relic chép sẵn địa chỉ kết nối, và mở trang Kết nối nếu AI có trang đó. Dán địa chỉ vào phần Kết nối của AI, rồi đăng nhập Relic và bấm Cho phép.', style: mo),
                const SizedBox(height: 4),
                SelectableText(ApiRelic.i.diaChiDangNhapAI, style: const TextStyle(fontSize: 13)),
                const SizedBox(height: 4),
                Text('ChatGPT cần gói trả phí và bật Developer mode. Gemini, Grok và Muse chỉ cho thêm kết nối tuỳ chỉnh ở một số gói và khu vực.', style: mo.copyWith(fontSize: 12)),
              ])),
              Theme(data: Theme.of(context).copyWith(dividerColor: Colors.transparent), child: ExpansionTile(
                tilePadding: EdgeInsets.zero, childrenPadding: EdgeInsets.zero, expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
                title: const Text('AI không hỗ trợ đăng nhập', style: TextStyle(fontWeight: FontWeight.w600)),
                children: [
                  Text('Cách này kém an toàn hơn đăng nhập: ai có link là dùng được tới khi bạn ngắt. Chỉ dùng khi AI của bạn không có nút đăng nhập.', style: mo),
                  const SizedBox(height: 8),
                  FilledButton(onPressed: _tao, child: const Text('Tạo link kết nối')),
                  const SizedBox(height: 6),
                  Text('Link chỉ hiện một lần. Ai có link là đọc được Relic của bạn, nên chỉ dán vào AI không hỗ trợ đăng nhập.', style: mo),
                  if (_link != null) ...[
                    const SizedBox(height: 10),
                    SelectableText(_link!, style: const TextStyle(fontSize: 13)),
                    for (final c in huongDanAI.values) Padding(padding: const EdgeInsets.only(top: 4), child: Text(c, style: mo)),
                    if (ApiRelic.i.cauThuAI.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      const Text('Thử ngay sau khi kết nối', style: TextStyle(fontWeight: FontWeight.w600)),
                      Text('Dán câu này vào AI của bạn để thấy kết quả đầu tiên:', style: mo),
                      const SizedBox(height: 4),
                      SelectableText('“${ApiRelic.i.cauThuAI}”'),
                      Align(alignment: Alignment.centerLeft, child: TextButton(onPressed: () => Clipboard.setData(ClipboardData(text: ApiRelic.i.cauThuAI)), child: const Text('Chép câu hỏi'))),
                    ],
                  ],
                ],
              )),
              TheSo(tieuDe: 'AI đang kết nối', child: _ds!.isEmpty
                  ? Text('Chưa có AI nào kết nối.', style: mo)
                  : Column(children: [for (final k in _ds!) ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(Icons.circle, size: 12, color: k['lan_cuoi'] == null ? MauRelic.action : MauRelic.trangThai),
                      title: Text(_tenAI(k)),
                      subtitle: Text('${tr(k['pham_vi'] == 'ai_doc' ? 'Chỉ đọc' : 'Đọc + sắp xếp việc')}${k['nguon'] == 'link' ? ' · ${tr('Qua link')}' : ''} · ${k['lan_cuoi'] == null ? '${tr('Chờ AI kết nối')} · ${tr('tạo')} ${_gio(k['luc'])}' : '${tr('Kết nối lúc')} ${_gio(k['luc'])} · ${tr('Dùng lần cuối')} ${_gio(k['lan_cuoi'])}'}${_hoatDong(k)}'),
                      trailing: OutlinedButton(onPressed: k['id'] is int ? () => _ngat(k) : null, child: const Text('Ngắt')),
                    )])),
              if (ApiRelic.i.daNgatAI.isNotEmpty) TheSo(tieuDe: 'Đã ngắt gần đây', child: Column(children: [for (final k in ApiRelic.i.daNgatAI) ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.circle_outlined, size: 12, color: cs.onSurfaceVariant),
                title: Text(_tenAI(k)),
                subtitle: Text('${tr('${k['ly_do_chu'] ?? ''}')} · ${_gio(k['khoa_luc'])}${k['lan_cuoi'] == null ? '' : ' · ${tr('Dùng lần cuối')} ${_gio(k['lan_cuoi'])}'}'),
              )])),
            ]),
    );
  }
}

class ManTriNho extends StatefulWidget {
  const ManTriNho({super.key});
  @override
  State<ManTriNho> createState() => _ManTriNhoState();
}

class _ManTriNhoState extends State<ManTriNho> {
  Map? _d;
  String? _loi;

  @override
  void initState() { super.initState(); _tai(); }

  Future<void> _tai() async {
    try {
      final d = await ApiRelic.i.triNho();
      if (mounted) setState(() { _d = d; _loi = null; });
    } on LoiRelic catch (e) {
      if (mounted) setState(() => _loi = e.chu);
    }
  }

  Future<void> _lam(Future<void> Function() viec) async {
    try { await viec(); await _tai(); } on LoiRelic catch (e) { if (mounted) baoNhanh(context, e.chu); }
  }

  Future<void> _xoaHet() async {
    if (!await hoiChac(context, 'Xoá hết trí nhớ?', 'Xoá hết những gì Relic nhớ về bạn, người quen và điều Relic đã học? Không khôi phục được.', 'Xoá hết')) return;
    await _lam(() => ApiRelic.i.xoaTriNho(tatCa: true));
  }

  List _ds(String k) => _d?[k] is List ? _d![k] as List : const [];

  static const _thangEn = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  String _ngay(String t) => t.length < 10 ? t : laAnh ? '${int.parse(t.substring(8, 10))} ${_thangEn[int.parse(t.substring(5, 7)) - 1]} ${t.substring(0, 4)}' : '${t.substring(8, 10)}/${t.substring(5, 7)}/${t.substring(0, 4)}';

  Widget _dong(String chu, String? phu, String tenXoa, Future<void> Function() xoa) => ListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(chu),
        subtitle: phu == null ? null : Text(phu),
        trailing: IconButton(tooltip: tr(tenXoa), icon: const Icon(Icons.close), onPressed: () => _lam(xoa)),
      );

  List<Widget> _muc(String ten, String mo, String trong, List<Widget> dong) {
    final cs = Theme.of(context).colorScheme;
    return [
      const SizedBox(height: 22),
      Text(ten, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
      const SizedBox(height: 4),
      Text(mo, style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13, height: 1.45)),
      const SizedBox(height: 4),
      if (dong.isEmpty) Padding(padding: const EdgeInsets.only(top: 6), child: Text(trong, style: TextStyle(color: cs.onSurfaceVariant))) else ...dong,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final hoSo = [for (final x in _ds('ho_so')) if (x is String) x], suKien = [for (final x in _ds('su_kien')) if (x is Map) x];
    final quen = [for (final x in _ds('nguoi_quen')) if (x is Map) x], baiHoc = [for (final x in _ds('bai_hoc')) if (x is Map) x];
    final coGi = hoSo.isNotEmpty || suKien.isNotEmpty || quen.isNotEmpty || baiHoc.isNotEmpty;
    return Scaffold(
      appBar: AppBar(title: const Text('Trí nhớ')),
      body: _d == null
          ? Center(child: _loi == null ? const CircularProgressIndicator() : Text(_loi!))
          : ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 40), children: [
              Text('Những gì Relic giữ về bạn, chỉ bạn thấy', style: TextStyle(color: cs.onSurfaceVariant)),
              ..._muc('Relic nhớ về bạn', 'Điều Relic rút ra từ bản ghi để hiểu đúng ý bạn: bạn làm gì, hay gặp ai, chuyện gì đã qua. Chỉ tài khoản của bạn dùng.', 'Chưa có gì. Relic nhớ dần sau mỗi bản ghi.', [
                for (final x in hoSo) _dong(x, null, 'Xoá', () => ApiRelic.i.xoaTriNho(hoSo: x)),
                for (final x in suKien) _dong('${x['chu'] ?? ''}', _ngay('${x['ngay'] ?? ''}'), 'Xoá', () => ApiRelic.i.xoaTriNho(suKien: (x['id'] as num).toInt())),
              ]),
              ..._muc('Người quen', 'Người Relic đã nhận ra trong bản ghi, kèm cách xưng hô, để lần sau viết tên thống nhất. Relic không lưu giọng nói của ai.', 'Chưa có ai. Relic tự nhớ khi nhận ra tên người nói trong bản ghi.', [
                for (final q in quen) _dong('${q['cach_goi'] ?? ''} ${q['ten'] ?? ''}'.trim(), [if ('${q['vai_tro'] ?? ''}'.isNotEmpty) '${q['vai_tro']}', '${q['lan'] ?? 1} bản ghi'].join(' · '), '${tr('Xoá')} ${q['ten']}', () => ApiRelic.i.xoaNguoiQuen('${q['ten']}')),
              ]),
              ..._muc('Relic đã học', 'Mỗi lần bạn sửa Relic hoặc bỏ một đề xuất, Relic ghi lại một điều để lần sau hiểu ý bạn hơn. Chỉ dùng cho tài khoản của bạn.', 'Chưa có gì. Relic sẽ học dần khi bạn sửa.', [
                for (final b in baiHoc.reversed) if (b['id'] is String) _dong('${b['chu'] ?? ''}', '${b['luc'] ?? ''}', 'Xoá', () => ApiRelic.i.xoaBaiHoc(b['id'] as String)),
              ]),
              if (coGi) ...[
                const SizedBox(height: 28),
                Align(alignment: Alignment.centerLeft, child: TextButton(onPressed: _xoaHet, child: Text('Xoá hết', style: TextStyle(color: cs.error)))),
              ],
            ]),
    );
  }
}
