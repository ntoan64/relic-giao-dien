import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'url_am.dart' if (dart.library.js_interop) 'url_am_web.dart';
import 'package:flutter/material.dart' hide Text, InputDecoration;
import 'ngon_ngu.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'api.dart';
import 'dang_nhap.dart';
import 'giao_dien.dart';
import 'may/dich_vu_the.dart';

const cheDoThe = [
  ('nhac', 'Nhắc việc', Color(0xFFFF8A1F), 'Nhắc việc: câu ngắn là lệnh, Relic đặt nhắc, ghi việc, soạn tin'),
  ('nho', 'Nhớ giùm', Color(0xFF2BD46B), 'Nhớ giùm: câu ngắn được lưu lại, sau hỏi Relic là ra (vd "xe gửi tầng B2")'),
  ('nhat_ky', 'Nhật ký', Color(0xFF8A8F98), 'Nhật ký: mọi bản ghi thành nhật ký trong ngày'),
];

const chuIphoneKhongNoi = 'iPhone chưa nối thẻ trực tiếp được. Lấy bản ghi bằng máy tính: mở Relic trên Chrome hoặc Edge, cắm dây hoặc bấm Kết nối thẻ. Bản ghi và việc sẽ hiện ở đây.';
bool get webThe => kIsWeb || KetNoiThe.thuWeb;
bool get webIos => (kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) || KetNoiThe.thuIos;

class KetNoiThe extends StatefulWidget {
  static bool thuWeb = false, thuIos = false;
  const KetNoiThe({super.key});
  @override
  State<KetNoiThe> createState() => _KetNoiTheState();
}

class _KetNoiTheState extends State<KetNoiThe> {
  final _dv = DichVuThe.i;
  final _oGo = TextEditingController();
  final _phat = AudioPlayer();
  String _loaiGo = 'viec';
  bool _dangTim = false;
  String? _loiTim, _dangNghe;
  String _cheDo = 'nhac';

  @override
  void initState() {
    super.initState();
    ApiRelic.i.cheDoThe().then((c) { if (mounted) setState(() => _cheDo = c); });
    _phat.playerStateStream.listen((s) {
      if (s.processingState == ProcessingState.completed && mounted) setState(() => _dangNghe = null);
    });
  }

  @override
  void dispose() {
    _oGo.dispose();
    _phat.dispose();
    super.dispose();
  }

  Future<AudioSource> _nguonAm(LenhCho l) async {
    if (kIsWeb) return AudioSource.uri(uriTuByte(l.am, l.kieu));
    final duoi = l.kieu.contains('wav') ? 'wav' : l.kieu.contains('ogg') ? 'ogg' : 'bin';
    final f = File('${(await getTemporaryDirectory()).path}/relic-lenh-cho.$duoi');
    await f.writeAsBytes(l.am);
    return AudioSource.file(f.path);
  }

  Future<void> _nghe(LenhCho l) async {
    if (_dangNghe == l.ten) {
      await _phat.stop();
      return setState(() => _dangNghe = null);
    }
    setState(() => _dangNghe = l.ten);
    try {
      await _phat.setAudioSource(await _nguonAm(l));
      unawaited(_phat.play());
    } catch (_) {
      if (!mounted) return;
      setState(() => _dangNghe = null);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Điện thoại này chưa phát được file này. Bấm Gửi để Relic nghe giúp.')));
    }
  }

  void _go() {
    _dv.go(_oGo.text, _loaiGo);
    _oGo.clear();
  }

  Future<void> _batDauTim() async {
    setState(() { _loiTim = null; _dangTim = true; });
    await Future.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;
    setState(() => _dangTim = false);
    await _dv.ghep('RELIC-MO-PHONG', 'Relic Card');
    if (!mounted || !_dv.daKetNoi) return;
    final pin = _dv.pin;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      duration: const Duration(seconds: 3),
      content: Row(children: [
        const LogoRelic(rong: 42),
        const SizedBox(width: 14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
          const Text('Đã kết nối Relic Card', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
          Text('${pin == null ? '' : pin > 100 ? 'Đang sạc · ' : 'Pin $pin% · '}Relic đang lấy bản ghi mới', style: const TextStyle(fontSize: 13)),
        ])),
      ]),
    ));
  }

  Future<void> _layBanGhi() async {
    final kq = await _dv.layBanGhi();
    if (!mounted || kq == null) return;
    final phan = [
      if (kq.lenh > 0) 'Relic đã làm ${kq.lenh} lệnh',
      if (kq.ghi > 0) 'gửi ${kq.ghi} bản ghi, vài phút nữa có biên bản',
      if (kq.cho > 0) '${kq.cho} lệnh chờ bạn chọn Gửi hoặc Bỏ',
    ];
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(phan.isEmpty ? 'Thẻ không có bản ghi mới.' : phan.join(', '))));
  }

  Future<void> _quen() async {
    final ok = await moHop<bool>(context: context, builder: (c) => AlertDialog(
      title: const Text('Ngắt kết nối thẻ này?'),
      content: const Text('Điện thoại này ngắt Bluetooth và không tự nối lại nữa. Thẻ vẫn thuộc tài khoản của bạn, bản ghi trên thẻ giữ nguyên. Muốn trao thẻ cho người khác thì Gỡ khỏi tài khoản ở mục Máy của bạn.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Thôi')),
        FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Ngắt kết nối')),
      ],
    ));
    if (ok == true) await _dv.ngat(quen: true);
  }

  String _gio(DateTime? t) => t == null ? 'chưa rõ giờ' : '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')} ${t.day}/${t.month}';

  @override
  Widget build(BuildContext context) {
    final mo = Theme.of(context).colorScheme.onSurfaceVariant;
    return Scaffold(
      appBar: AppBar(title: const Text('Thẻ Relic')),
      body: ListenableBuilder(listenable: _dv, builder: (context, _) {
        final dv = _dv, loi = dv.loi ?? _loiTim;
        return ListView(padding: const EdgeInsets.all(20), children: [
          if (dv.trangThai == TrangThaiThe.chuaGhep && webThe && !ApiRelic.i.xemThu) ...[
            const Center(child: LogoTho(rong: 96)),
            const SizedBox(height: 20),
            Text(webIos ? chuIphoneKhongNoi : 'Bản Relic trong trình duyệt này chưa nối thẻ được. Mở Relic trên web bằng Chrome hoặc Edge để nối thẻ.',
                key: const ValueKey('the-khong-noi'), textAlign: TextAlign.center, style: TextStyle(color: mo, height: 1.5)),
            const SizedBox(height: 20),
            if (webIos)
              OutlinedButton(onPressed: () => SharePlus.instance.share(ShareParams(uri: Uri.parse('$diaChiRelic/app/'), subject: 'Relic')), child: const Text('Gửi link cho máy tính'))
            else
              FilledButton(onPressed: () => launchUrl(Uri.parse('$diaChiRelic/app/'), mode: LaunchMode.externalApplication), child: const Text('Mở Relic trên web')),
          ] else if (dv.trangThai == TrangThaiThe.chuaGhep) ...[
            const Center(child: LogoTho(rong: 96)),
            const SizedBox(height: 20),
            Text('Bật thẻ và để gần điện thoại. Relic tìm thẻ qua Bluetooth, ghép vào tài khoản của bạn.',
                textAlign: TextAlign.center, style: TextStyle(color: mo, height: 1.5)),
            const SizedBox(height: 20),
            FilledButton(onPressed: _dangTim || dv.dang != null ? null : _batDauTim, child: Text(_dangTim ? 'Đang tìm…' : 'Tìm thẻ')),
          ] else ...[
            Card(
              elevation: 0,
              child: Padding(padding: const EdgeInsets.all(18), child: Row(children: [
                const LogoRelic(rong: 44),
                const SizedBox(width: 14),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(dv.ten ?? 'Thẻ Relic', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  Text(switch (dv.trangThai) {
                    TrangThaiThe.daKetNoi => 'Đã kết nối · Pin ${chuPin(dv.pin ?? 0)}',
                    TrangThaiThe.dangKetNoi => 'Đang tìm thẻ. Bật thẻ và để gần điện thoại',
                    _ => dv.dangGiu ? 'Mất kết nối. Relic tự nối lại khi thẻ ở gần' : 'Chưa kết nối',
                  }, style: TextStyle(color: mo)),
                ])),
              ])),
            ),
            if (!dv.dangGiu && dv.trangThai == TrangThaiThe.matKetNoi)
              Align(alignment: Alignment.centerLeft, child: TextButton(onPressed: dv.noiLai, child: const Text('Kết nối lại'))),
            const SizedBox(height: 16),
            const Text('Chế độ của thẻ', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            SegmentedButton<String>(
              segments: [for (final c in cheDoThe) ButtonSegment(value: c.$1, label: Text(c.$2), icon: Icon(Icons.circle, size: 12, color: c.$3))],
              selected: {_cheDo},
              onSelectionChanged: (s) { setState(() => _cheDo = s.first); ApiRelic.i.datCheDoThe(s.first); },
            ),
            const SizedBox(height: 6),
            Text(cheDoThe.firstWhere((c) => c.$1 == _cheDo).$4, style: TextStyle(color: mo, fontSize: 13)),
            if (_cheDo == 'nhac')
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: dv.lenhTucThi,
                onChanged: dv.datLenhTucThi,
                title: const Text('Lệnh chạy ngay (thử nghiệm)'),
                subtitle: Text('Thẻ truyền âm thanh trong lúc ghi, bấm lưu là lệnh chạy ngay, không chờ tải file. Chưa thử với thẻ thật; bản ghi họp có vấn đề thì tắt đi.',
                    style: TextStyle(color: mo, fontSize: 12)),
              ),
            if (dv.lenhCho.isNotEmpty) ...[
              const SizedBox(height: 20),
              Text('Lệnh chưa gửi (${dv.lenhCho.length})', style: const TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 2),
              Text('Thẻ ghi các lệnh này lúc chưa kết nối nên Relic chưa chạy.', style: TextStyle(color: mo, fontSize: 13)),
              for (final l in dv.lenhCho)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: IconButton(
                    onPressed: () => _nghe(l),
                    icon: Icon(_dangNghe == l.ten ? Icons.stop_circle_outlined : Icons.play_circle_outline),
                    tooltip: _dangNghe == l.ten ? 'Dừng' : 'Nghe lại',
                  ),
                  title: Text('Ghi lúc ${_gio(l.lucGhi)}'),
                  subtitle: Text(l.giay == null ? l.ten : '${l.giay} giây'),
                  trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                    TextButton(onPressed: dv.dang == null ? () => dv.boLenhCho(l) : null, child: const Text('Bỏ')),
                    FilledButton(onPressed: dv.dang == null ? () => dv.guiLenhCho(l) : null, child: const Text('Gửi')),
                  ]),
                ),
            ],
            const SizedBox(height: 16),
            if (dv.demMoc.dangGhi) _dangGhi(mo) else ...[
              FilledButton(
                onPressed: dv.daKetNoi && dv.dang == null ? _layBanGhi : null,
                child: Text(dv.soBanGhiMoi > 0 ? 'Lấy ${dv.soBanGhiMoi} bản ghi từ thẻ' : 'Lấy bản ghi từ thẻ'),
              ),
              if (dv.fileTrenThe.isNotEmpty) _FileTrenThe(dv.fileTrenThe),
              const SizedBox(height: 8),
              Text('Bấm, nói một câu, bấm lại: Relic hiểu là lệnh. Đang ghi họp thì gõ việc hoặc ghi chú ngay tại đây, hoặc nói "Relic, ghi việc…".',
                  textAlign: TextAlign.center, style: TextStyle(color: mo, fontSize: 13)),
              if (dv.daKetNoi) TextButton(onPressed: dv.bamGhi, child: const Text('Giả lập: bấm nút ghi trên thẻ')),
            ],
            if (dv.demMoc.dangGhi)
              TextButton(onPressed: dv.bamLuu, child: const Text('Giả lập: bấm lưu trên thẻ')),
            const SizedBox(height: 8),
            TextButton(onPressed: dv.dang == null ? _quen : null, child: Text('Ngắt kết nối thẻ này', style: TextStyle(color: Theme.of(context).colorScheme.error))),
          ],
          if (dv.dang != null) Padding(padding: const EdgeInsets.only(top: 18), child: Row(children: [
            const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)),
            const SizedBox(width: 12),
            Expanded(child: Text(dv.dang!)),
          ])),
          if (loi != null) Padding(padding: const EdgeInsets.only(top: 18), child: Text(loi, style: TextStyle(color: Theme.of(context).colorScheme.error))),
          const SizedBox(height: 28),
          const _MayCuaToi(),
        ]);
      }),
    );
  }

  Widget _dangGhi(Color mo) {
    final dm = _dv.demMoc;
    String mg(int g) => '${g ~/ 60}:${(g % 60).toString().padLeft(2, '0')}';
    return Card(elevation: 0, child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [
        const Icon(Icons.circle, size: 10, color: Color(0xFFE5484D)),
        const SizedBox(width: 8),
        Text('Thẻ đang ghi · ${mg(dm.giay)}', style: const TextStyle(fontWeight: FontWeight.w600)),
      ]),
      const SizedBox(height: 4),
      Text('Gõ gì ở đây cũng được gắn vào bản ghi đúng giây này.', style: TextStyle(color: mo, fontSize: 13)),
      for (final g in dm.ghiChu) Padding(padding: const EdgeInsets.only(top: 10), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(width: 44, child: Text(mg(g.giay), style: TextStyle(color: mo))),
        Expanded(child: Text(g.chu)),
        const SizedBox(width: 8),
        Text(g.loai == 'viec' ? '✓ việc' : '✎ ghi chú', style: TextStyle(color: mo, fontSize: 12)),
      ])),
      const SizedBox(height: 12),
      SegmentedButton<String>(
        segments: const [ButtonSegment(value: 'viec', label: Text('Việc')), ButtonSegment(value: 'ghi_chu', label: Text('Ghi chú'))],
        selected: {_loaiGo}, onSelectionChanged: (s) => setState(() => _loaiGo = s.first),
      ),
      const SizedBox(height: 8),
      TextField(controller: _oGo, textInputAction: TextInputAction.send, onSubmitted: (_) => _go(),
        decoration: InputDecoration(hintText: _loaiGo == 'viec' ? 'vd: khách gửi báo giá thứ 6' : 'Gõ ghi chú…',
          suffixIcon: IconButton(onPressed: _go, icon: const Icon(Icons.send), tooltip: tr('Gắn vào bản ghi')))),
      const SizedBox(height: 6),
      Text('Việc vào thẳng danh sách việc khi ghi xong. Ghi chú nằm trong biên bản, đúng mốc thời gian.', style: TextStyle(color: mo, fontSize: 12)),
    ])));
  }
}
class _MayCuaToi extends StatefulWidget {
  const _MayCuaToi();
  @override
  State<_MayCuaToi> createState() => _MayCuaToiState();
}

class _MayCuaToiState extends State<_MayCuaToi> {
  List<Map>? _ds;

  @override
  void initState() { super.initState(); _tai(); }

  Future<void> _tai() async {
    final d = await ApiRelic.i.dsMayCuaToi().catchError((_) => <Map>[]);
    if (mounted) setState(() => _ds = d);
  }

  Future<void> _go(Map m) async {
    final ok = await moHop<bool>(context: context, builder: (c) => AlertDialog(
      title: Text('Gỡ ${m['ten'] ?? 'máy'} khỏi tài khoản?'),
      content: const Text('Bản ghi đã đồng bộ vẫn ở tài khoản của bạn. Bản ghi CHƯA đồng bộ còn trên máy sẽ không lấy về được nữa, hãy đồng bộ trước. Gỡ xong, người khác mới ghép được máy này. Thời gian Pro của bạn không đổi.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Thôi')),
        FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Gỡ máy')),
      ],
    ));
    if (ok != true || m['id'] is! int) return;
    try {
      await ApiRelic.i.goMay(m['id'] as int);
      await _tai();
    } on LoiRelic catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.chu)));
    }
  }

  Future<void> _nhapMa() async {
    final tb = ScaffoldMessenger.of(context);
    final kq = await Navigator.of(context).push<String>(MaterialPageRoute(builder: (_) => const DangNhap(themMay: true)));
    if (kq != null && mounted) tb.showSnackBar(SnackBar(content: Text(kq)));
  }


  @override
  Widget build(BuildContext context) {
    final mo = Theme.of(context).colorScheme.onSurfaceVariant;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      OutlinedButton.icon(onPressed: _nhapMa, icon: const Icon(Icons.qr_code_2), label: const Text('Nhập mã máy trong hộp')),
      const SizedBox(height: 16),
      const Text('Máy của bạn', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
      const SizedBox(height: 4),
      Text('Một tài khoản dùng được nhiều máy Relic, chung một hạn mức. Mỗi máy chỉ thuộc một tài khoản.', style: TextStyle(color: mo, fontSize: 13)),
      const SizedBox(height: 8),
      if (_ds == null) const LinearProgressIndicator()
      else if (_ds!.isEmpty) Text('Chưa có máy nào thuộc tài khoản.', style: TextStyle(color: mo))
      else for (final m in _ds!) ListTile(
        contentPadding: EdgeInsets.zero,
        leading: const Icon(Icons.mic_none),
        title: Text('${m['ten'] ?? 'Máy Relic'}'),
        subtitle: Text([if (m['pin'] != null) 'Pin ${m['pin']}%', 'Lần cuối kết nối: ${m['lan_cuoi'] ?? 'chưa rõ'}'].join(' · ')),
        trailing: TextButton(onPressed: () => _go(m), child: const Text('Gỡ khỏi tài khoản')),
      ),
    ]);
  }
}

class _FileTrenThe extends StatelessWidget {
  const _FileTrenThe(this.ds);
  final Map<String, String> ds;
  static const _ten = {'the': 'Chỉ trên thẻ', 'dang': 'Đang lên', 'cho': 'Chờ bạn duyệt', 'da': 'Đã lên Relic', 'loi': 'Chưa lên được, thử lại'};
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final hang = ds.entries.toList()..sort((a, b) => b.key.compareTo(a.key));
    return Padding(padding: const EdgeInsets.only(top: 12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(nn('Trên thẻ (${hang.length})', 'On the card (${hang.length})'), style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: cs.onSurfaceVariant)),
      for (final e in hang) Container(
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: BoxDecoration(border: Border(bottom: BorderSide(color: cs.outlineVariant))),
        child: Row(children: [
          Expanded(child: Text('${e.key.substring(8, 10)}/${e.key.substring(5, 7)} · ${e.key.substring(11, 16)}',
              style: const TextStyle(fontSize: 14, fontFeatures: [FontFeature.tabularFigures()]))),
          Text(_ten[e.value] ?? '', style: TextStyle(fontSize: 13, color: e.value == 'da' ? cs.onSurface : e.value == 'loi' ? cs.error : cs.onSurfaceVariant)),
        ]),
      ),
    ]));
  }
}

