import 'package:flutter/material.dart' hide Text, InputDecoration;
import 'ngon_ngu.dart';
import 'api.dart';

class ManThuTruoc extends StatefulWidget {
  const ManThuTruoc({super.key, required this.id, this.tieuDe = ''});
  final int id;
  final String tieuDe;
  @override
  State<ManThuTruoc> createState() => _ManThuTruocState();
}

class _ManThuTruocState extends State<ManThuTruoc> {
  final _mucTieu = TextEditingController(), _traLoi = TextEditingController(), _cuon = ScrollController();
  final _luot = <Map<String, String>>[];
  bool _dangTap = false, _ban = false;
  Map? _nhanXet;
  String? _loi;

  Future<void> _goi({bool nhanXet = false}) async {
    setState(() { _ban = true; _loi = null; });
    try {
      final d = await ApiRelic.i.thuTruoc(widget.id, _mucTieu.text, _luot, nhanXet: nhanXet);
      if (!mounted) return;
      setState(() {
        if (d['noi'] != null) _luot.add({'ai': 'doi_phuong', 'chu': '${d['noi']}'});
        if (d['nhan_xet'] is Map) _nhanXet = d['nhan_xet'] as Map;
        if (d['loi'] != null) _loi = '${d['loi']}';
      });
    } on LoiRelic catch (e) {
      if (mounted) setState(() => _loi = e.chu);
    } finally {
      if (mounted) setState(() => _ban = false);
      WidgetsBinding.instance.addPostFrameCallback((_) { if (_cuon.hasClients) _cuon.animateTo(_cuon.position.maxScrollExtent, duration: const Duration(milliseconds: 250), curve: Curves.easeOut); });
    }
  }

  void _batDau() {
    if (_mucTieu.text.trim().length < 5) return setState(() => _loi = nn('Bạn nói ngắn gọn mục tiêu của lần gặp tới nha.', 'Briefly say what you want from the next meeting.'));
    setState(() { _dangTap = true; _luot.clear(); _nhanXet = null; });
    _goi();
  }

  void _gui() {
    final c = _traLoi.text.trim();
    if (c.isEmpty || _ban) return;
    setState(() { _luot.add({'ai': 'ban', 'chu': c}); _traLoi.clear(); });
    _goi();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final mo = TextStyle(color: cs.onSurfaceVariant, fontSize: 13);
    final nx = _nhanXet;
    return Scaffold(
      appBar: AppBar(title: const Text('Thử trước')),
      body: SafeArea(child: !_dangTap
          ? ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 24), children: [
              Text('Tập cho lần gặp tới dựa trên bản ghi này. Relic đóng vai đối phương (mô phỏng), bạn trả lời như thật.', style: TextStyle(color: cs.onSurfaceVariant)),
              const SizedBox(height: 18),
              const Text('Lần gặp tới bạn muốn đạt điều gì?', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              TextField(controller: _mucTieu, maxLength: 300, minLines: 1, maxLines: 3, onSubmitted: (_) => _batDau(), decoration: const InputDecoration(hintText: 'Ví dụ: thương lượng đặt thử 100 máy', counterText: '')),
              if (_loi != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(_loi!, style: TextStyle(color: cs.error))),
              const SizedBox(height: 14),
              FilledButton(onPressed: _batDau, child: const Text('Bắt đầu tập')),
            ])
          : Column(children: [
              Expanded(child: ListView(controller: _cuon, padding: const EdgeInsets.fromLTRB(16, 8, 16, 8), children: [
                for (final l in _luot) Align(
                  alignment: l['ai'] == 'ban' ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 8), padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
                    constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * .82),
                    decoration: BoxDecoration(color: l['ai'] == 'ban' ? cs.onSurface : null, border: l['ai'] == 'ban' ? null : Border.all(color: cs.outline), borderRadius: BorderRadius.circular(14)),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      if (l['ai'] != 'ban') Text('Đối phương (mô phỏng)', style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant)),
                      Text(l['chu']!, style: TextStyle(color: l['ai'] == 'ban' ? cs.surface : null, height: 1.45)),
                    ]),
                  ),
                ),
                if (_ban) const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: LinearProgressIndicator()),
                if (_loi != null) Text(_loi!, style: TextStyle(color: cs.error)),
                if (nx != null) ...[
                  const Divider(height: 28),
                  if ((nx['lam_tot'] as List? ?? []).isNotEmpty) ...[
                    const Text('Bạn đã làm tốt', style: TextStyle(fontWeight: FontWeight.w600)),
                    for (final x in nx['lam_tot'] as List) Padding(padding: const EdgeInsets.only(top: 4), child: Text('• $x')),
                    const SizedBox(height: 12),
                  ],
                  if ((nx['con_thieu'] as List? ?? []).isNotEmpty) ...[
                    const Text('Còn thiếu so với buổi trước', style: TextStyle(fontWeight: FontWeight.w600)),
                    for (final x in (nx['con_thieu'] as List).whereType<Map>()) Padding(padding: const EdgeInsets.only(top: 6), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('• ${x['y']}'),
                      if ('${x['trich'] ?? ''}'.isNotEmpty) Padding(padding: const EdgeInsets.only(left: 12, top: 2), child: Text('${nn('Trong bản ghi', 'In the recording')}: “${x['trich']}”', style: mo)),
                    ])),
                    const SizedBox(height: 12),
                  ],
                  if ('${nx['goi_y'] ?? ''}'.isNotEmpty) ...[
                    const Text('Lần tập sau thử nói', style: TextStyle(fontWeight: FontWeight.w600)),
                    Padding(padding: const EdgeInsets.only(top: 4), child: Text('${nx['goi_y']}')),
                  ],
                ],
              ])),
              Padding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 4), child: Row(children: [
                Expanded(child: TextField(controller: _traLoi, minLines: 1, maxLines: 3, textInputAction: TextInputAction.send, onSubmitted: (_) => _gui(), decoration: const InputDecoration(hintText: 'Bạn trả lời…'))),
                const SizedBox(width: 8),
                IconButton.filled(onPressed: _ban ? null : _gui, icon: const Icon(Icons.arrow_upward)),
              ])),
              Padding(padding: const EdgeInsets.fromLTRB(8, 0, 8, 8), child: Row(children: [
                TextButton(onPressed: _ban ? null : () => _goi(nhanXet: true), child: const Text('Xem nhận xét')),
                TextButton(onPressed: _ban ? null : () => setState(() { _dangTap = false; _nhanXet = null; _loi = null; }), child: const Text('Tập lại')),
              ])),
            ])),
    );
  }
}
