import 'package:flutter/material.dart' hide Text, InputDecoration;
import 'giao_dien.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'ngon_ngu.dart';
import 'api.dart';
import 'icon_relic.dart';
import 'nhom_ai.dart' show baoNhanh, hoiChac;
import 'cach_vao.dart';

Future<String?> hoiChu(BuildContext context, String tieu, {String goiY = '', String dau = '', bool nhieuDong = false, bool an = false, String nut = 'Lưu'}) {
  final o = TextEditingController(text: dau);
  return moHop<String>(context: context, builder: (c) => AlertDialog(
    title: Text(tieu),
    content: TextField(controller: o, autofocus: true, obscureText: an, minLines: nhieuDong ? 6 : 1, maxLines: nhieuDong ? 14 : 1,
        decoration: InputDecoration(hintText: goiY)),
    actions: [
      TextButton(onPressed: () => Navigator.pop(c), child: const Text('Thôi')),
      FilledButton(onPressed: () => Navigator.pop(c, o.text), child: Text(nut)),
    ],
  ));
}

class MenuBanGhi extends StatelessWidget {
  const MenuBanGhi({super.key, required this.b, required this.taiLai, this.thuTruoc, this.soanTin, this.guiNhom, this.chiaSeNhom});
  final Map b;
  final Future<void> Function() taiLai;
  final VoidCallback? thuTruoc, soanTin, guiNhom, chiaSeNhom;

  Future<void> _lam(BuildContext context, Future<String?> Function() viec) async {
    try {
      final tb = await viec();
      await taiLai();
      if (tb != null && context.mounted) baoNhanh(context, tb);
    } on LoiRelic catch (e) {
      if (context.mounted) baoNhanh(context, e.chu);
    }
  }

  Future<void> chon(BuildContext context, String v) => _chon(context, v);

  Future<void> _chon(BuildContext context, String v) async {
    final id = (b['id'] as num).toInt(), api = ApiRelic.i;
    switch (v) {
      case 'kiem':
        await moBang<void>(context: context, isScrollControlled: true, showDragHandle: true, builder: (c) => _TraLoiBanGhi(cau: 'Kiểm tra biên bản', tl: api.hoiBanGhi(id, '', kiemTra: true)));
      case 'chia':
        final k = await moBang<String>(context: context, showDragHandle: true, builder: (c) => SafeArea(child: Column(mainAxisSize: MainAxisSize.min, children: [
          if (chiaSeNhom != null) ListTile(leading: const Icon(Icons.group_outlined), title: const Text('Chia sẻ cho nhóm'), onTap: () => Navigator.pop(c, 'nhom')),
          ListTile(leading: const Icon(Icons.link), title: const Text('Tạo link xem bản ghi'), onTap: () => Navigator.pop(c, 'link')),
          ListTile(leading: const Icon(Icons.link_off), title: const Text('Tắt link xem bản ghi'), onTap: () => Navigator.pop(c, 'tat')),
          ListTile(leading: const Icon(Icons.description_outlined), title: const Text('Xuất file Word'), onTap: () => Navigator.pop(c, 'word')),
          ListTile(leading: const Icon(Icons.slideshow_outlined), title: const Text('Xuất PowerPoint'), onTap: () => Navigator.pop(c, 'pptx')),
        ])));
        if (k != null && context.mounted) await _chon(context, k);
      case 'thu': thuTruoc?.call();
      case 'soan': soanTin?.call();
      case 'zalo': guiNhom?.call();
      case 'nhom': chiaSeNhom?.call();
      case 'ten':
        final t = await hoiChu(context, 'Đổi tiêu đề', dau: '${b['tieu_de'] ?? ''}');
        if (t != null && t.trim().isNotEmpty && context.mounted) await _lam(context, () async { await api.suaBanGhi(id, {'tieu_de': t}); return 'Đã đổi tiêu đề.'; });
      case 'thay':
        final tu = await hoiChu(context, 'Từ bị chép sai', goiY: 'vd: nhà cung cắp', nut: 'Tiếp');
        if (tu == null || tu.trim().isEmpty || !context.mounted) return;
        final thanh = await hoiChu(context, 'Thay "$tu" bằng', goiY: 'vd: nhà cung cấp', nut: 'Thay');
        if (thanh == null || !context.mounted) return;
        await _lam(context, () async { final n = await api.thayTuBanGhi(id, tu, thanh); return n > 0 ? 'Đã thay $n chỗ.' : 'Không thấy "$tu" trong bản ghi.'; });
      case 'chep':
        final c = await hoiChu(context, 'Sửa lời chép', dau: '${b['chep_loi'] ?? ''}', nhieuDong: true);
        if (c == null || !context.mounted) return;
        final lai = await hoiChac(context, 'Tóm tắt lại theo lời chép mới?', 'Relic viết lại tóm tắt, ý chính và việc cần làm. Dùng 1 lượt hỏi.', 'Tóm tắt lại');
        if (!context.mounted) return;
        await _lam(context, () async { await api.suaBanGhi(id, {'chep_loi': c}); if (lai) await api.tomTatLai(id); return 'Đã lưu lời chép.'; });
      case 'tom':
        if (await hoiChac(context, 'Tóm tắt lại bản ghi?', 'Relic viết lại tóm tắt, ý chính và việc cần làm. Dùng 1 lượt hỏi.', 'Tóm tắt lại') && context.mounted) {
          await _lam(context, () async { await api.tomTatLai(id); return 'Đã tóm tắt lại.'; });
        }
      case 'muc':
        final t = await hoiChu(context, 'Chuyển vào thư mục', dau: '${b['thu_muc'] ?? ''}', goiY: 'Tên thư mục, để trống để bỏ khỏi thư mục');
        if (t != null && context.mounted) await _lam(context, () async { await api.doiThuMuc(id, t); return t.trim().isEmpty ? 'Đã bỏ khỏi thư mục.' : 'Đã chuyển vào "${t.trim()}".'; });
      case 'link':
        await _lam(context, () async {
          final l = await api.taoLinkBanGhi(id);
          await Clipboard.setData(ClipboardData(text: l));
          await SharePlus.instance.share(ShareParams(text: l));
          return 'Đã chép link xem bản ghi. Ai có link cũng xem được biên bản (không nghe được âm thanh).';
        });
      case 'tat':
        if (await hoiChac(context, 'Tắt mọi link xem bản ghi này?', 'Ai đang giữ link sẽ không mở được nữa.', 'Tắt link') && context.mounted) {
          await _lam(context, () async { await api.tatLinkBanGhi(id); return 'Đã tắt link.'; });
        }
      case 'word':
        await _lam(context, () async {
          final byte = await api.wordBanGhi(id);
          await SharePlus.instance.share(ShareParams(files: [XFile.fromData(byte, mimeType: 'application/msword', name: 'relic-ban-ghi-$id.doc')], fileNameOverrides: ['relic-ban-ghi-$id.doc']));
          return null;
        });
      case 'pptx':
        await _lam(context, () async {
          final byte = await api.pptxBanGhi(id);
          await SharePlus.instance.share(ShareParams(files: [XFile.fromData(byte, mimeType: 'application/vnd.openxmlformats-officedocument.presentationml.presentation', name: 'relic-ban-ghi-$id.pptx')], fileNameOverrides: ['relic-ban-ghi-$id.pptx']));
          return null;
        });
    }
  }

  @override
  Widget build(BuildContext context) => PopupMenuButton<String>(
        tooltip: tr('Thêm thao tác'),
        onSelected: (v) => _chon(context, v),
        itemBuilder: (_) => [
          const PopupMenuItem(value: 'kiem', child: Text('Kiểm tra biên bản')),
          if (soanTin != null) const PopupMenuItem(value: 'soan', child: Text('Soạn tin cho từng người')),
          if (guiNhom != null) const PopupMenuItem(value: 'zalo', child: Text('Gửi vào nhóm Zalo')),
          const PopupMenuItem(value: 'chia', child: Text('Chia sẻ, xuất file')),
        ],
      );
}

class ManThungRac extends StatefulWidget {
  const ManThungRac({super.key});
  @override
  State<ManThungRac> createState() => _ManThungRacState();
}

class _ManThungRacState extends State<ManThungRac> {
  List<Map>? _ds;
  @override
  void initState() { super.initState(); _tai(); }
  Future<void> _tai() async {
    final d = await ApiRelic.i.tongQuan().catchError((_) => <dynamic, dynamic>{});
    if (mounted) setState(() => _ds = [for (final x in ((d['thung_rac'] ?? d['thungRac']) as List? ?? [])) if (x is Map) x]);
  }
  Future<void> _lam(Future<void> Function() f, String tb) async {
    try { await f(); await _tai(); if (mounted) baoNhanh(context, tb); } on LoiRelic catch (e) { if (mounted) baoNhanh(context, e.chu); }
  }
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Thùng rác')),
        body: _ds == null ? const Center(child: CircularProgressIndicator()) : ListView(padding: const EdgeInsets.all(16), children: [
          Text('Mục bạn xoá nằm ở đây 30 ngày rồi xoá hẳn, khôi phục được trong thời gian đó.', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
          const SizedBox(height: 8),
          if (_ds!.isEmpty) const Padding(padding: EdgeInsets.all(24), child: Text('Thùng rác trống.', textAlign: TextAlign.center)),
          for (final b in _ds!) if (b['loai'] == 'nhac') ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text('${tr('Nhắc')}: ${b['viec'] ?? ''}'),
            subtitle: Text('${b['luc'] ?? ''}'),
            trailing: Wrap(children: [
              TextButton(onPressed: () => _lam(() => ApiRelic.i.khoiPhucNhac((b['id'] as num).toInt()), 'Đã khôi phục.'), child: const Text('Khôi phục')),
              IconButton(tooltip: tr('Xoá hẳn'), icon: const Icon(Icons.delete_forever_outlined), onPressed: () async {
                if (await hoiChac(context, 'Xoá hẳn lời nhắc này?', 'Không khôi phục được.', 'Xoá hẳn')) {
                  await _lam(() => ApiRelic.i.xoaHanNhac((b['id'] as num).toInt()), 'Đã xoá hẳn.');
                }
              }),
            ]),
          ) else ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text('${b['tieu_de'] ?? 'Bản ghi'}'),
            subtitle: Text('${b['xoa_luc'] ?? ''}'),
            trailing: Wrap(children: [
              TextButton(onPressed: () => _lam(() => ApiRelic.i.khoiPhucBanGhi((b['id'] as num).toInt()), 'Đã khôi phục.'), child: const Text('Khôi phục')),
              IconButton(tooltip: tr('Xoá hẳn'), icon: const Icon(Icons.delete_forever_outlined), onPressed: () async {
                if (await hoiChac(context, 'Xoá hẳn bản ghi?', 'Xoá cả file âm thanh, không lấy lại được.', 'Xoá hẳn')) {
                  await _lam(() => ApiRelic.i.xoaBanGhi((b['id'] as num).toInt(), vinhVien: true), 'Đã xoá hẳn.');
                }
              }),
            ]),
          ),
        ]),
      );
}

class ManBaoMat extends StatefulWidget {
  const ManBaoMat({super.key});
  @override
  State<ManBaoMat> createState() => _ManBaoMatState();
}

class _ManBaoMatState extends State<ManBaoMat> {
  Future<void> _thu(Future<void> Function() f, String tb) async {
    try { await f(); if (mounted) baoNhanh(context, tb); } on LoiRelic catch (e) { if (mounted) baoNhanh(context, e.chu); }
  }

  Widget _nhom(List<Widget> ds) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(border: Border.all(color: cs.outline), borderRadius: BorderRadius.circular(16)),
      child: Column(children: [for (final (n, w) in ds.indexed) ...[if (n > 0) Divider(height: 1, indent: 52, color: cs.outline), w]]),
    );
  }

  Widget _dong(String icon, String ten, VoidCallback bam, {Color? mau}) => InkWell(
        onTap: bam,
        borderRadius: BorderRadius.circular(16),
        child: Padding(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15), child: Row(children: [
          IconRelic(icon, co: 22, mau: mau ?? Theme.of(context).colorScheme.onSurface),
          const SizedBox(width: 14),
          Expanded(child: Text(ten, style: TextStyle(fontSize: 16, color: mau))),
          Icon(Icons.chevron_right, size: 20, color: Theme.of(context).colorScheme.onSurfaceVariant),
        ])),
      );

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final mo = TextStyle(color: cs.onSurfaceVariant, fontSize: 13);
    return Scaffold(
      appBar: AppBar(title: const Text('Bảo mật')),
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 40), children: [
        const CachDangNhap(),
        _nhom([
          _dong('nk_doi_mk', 'Đổi mật khẩu', () async {
            final cu = await hoiChu(context, 'Mật khẩu hiện tại', an: true, nut: 'Tiếp');
            if (cu == null || !context.mounted) return;
            final moi = await hoiChu(context, 'Mật khẩu mới (ít nhất 8 ký tự)', an: true, nut: 'Đổi');
            if (moi == null || !context.mounted) return;
            final ds = await ApiRelic.i.ketNoiKhac().catchError((_) => <Map>[]);
            if (!context.mounted) return;
            var tat = true;
            final chon = await moHop<bool>(context: context, builder: (c) => StatefulBuilder(builder: (c, datLai) => AlertDialog(
              title: const Text('Đổi mật khẩu'),
              content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Mọi máy và trình duyệt khác đang đăng nhập tài khoản này sẽ bị đăng xuất.'),
                if (ds.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  const Text('Các kết nối khác đang vào được tài khoản này:'),
                  const SizedBox(height: 8),
                  for (final k in ds) Padding(padding: const EdgeInsets.only(bottom: 4), child: Text('• ${k['ten']}${k['lan_cuoi'] != null ? ' · dùng lần cuối ${'${k['lan_cuoi']}'.substring(0, 10)}' : ''}')),
                  CheckboxListTile(contentPadding: EdgeInsets.zero, value: tat, onChanged: (v) => datLai(() => tat = v ?? true), title: const Text('Tắt luôn các kết nối này')),
                ],
              ]),
              actions: [TextButton(onPressed: () => Navigator.pop(c), child: const Text('Huỷ')), FilledButton(onPressed: () => Navigator.pop(c, tat), child: const Text('Đổi mật khẩu'))])));
            if (chon == null) return;
            tat = chon;
            await _thu(() => ApiRelic.i.doiMatKhau(cu, moi, tatKetNoi: tat), tat && ds.isNotEmpty ? 'Đã đổi mật khẩu. Các máy khác và ${ds.length} kết nối khác đã bị tắt.' : 'Đã đổi mật khẩu. Các máy khác đã bị đăng xuất.');
          }),
          _dong('nk_dang_xuat_het', 'Đăng xuất khỏi mọi thiết bị', () async {
            if (!await hoiChac(context, 'Đăng xuất khỏi mọi thiết bị?', 'Mọi máy và trình duyệt đang đăng nhập tài khoản này sẽ bị thoát, kể cả máy này.', 'Đăng xuất hết')) return;
            await _thu(() async { await ApiRelic.i.dangXuatHet(); await ApiRelic.i.dangXuat(); }, 'Đã đăng xuất khỏi mọi thiết bị.');
          }),
        ]),
        const SizedBox(height: 32),
        _nhom([
          _dong('thung_rac', 'Xoá tài khoản', () async {
            if (!await hoiChac(context, 'Xoá tài khoản vĩnh viễn?', 'Toàn bộ bản ghi, file âm thanh, việc và nhắc bị xoá, không khôi phục được.', 'Tiếp tục')) return;
            if (!context.mounted) return;
            final tk = (await ApiRelic.i.taiKhoan().catchError((_) => <dynamic, dynamic>{}))['taiKhoan'];
            final coMk = tk is Map && tk['co_mat_khau'] != 0 && tk['co_mat_khau'] != false;
            if (!context.mounted) return;
            final mk = await hoiChu(context, coMk ? 'Nhập mật khẩu để xác nhận' : 'Gõ email của bạn để xác nhận', an: coMk, goiY: coMk ? '' : '${tk is Map ? tk['email'] ?? '' : ''}', nut: 'Xoá tài khoản');
            if (mk == null) return;
            await _thu(() async { await ApiRelic.i.xoaTaiKhoan(mk); await ApiRelic.i.dangXuat(); }, 'Đã xoá tài khoản.');
          }, mau: cs.error),
        ]),
        Padding(padding: const EdgeInsets.fromLTRB(4, 8, 4, 0), child: Text('Xoá vĩnh viễn bản ghi, việc, nhắc và mọi dữ liệu. Máy Relic được nhả ra để dùng lại.', style: mo)),
      ]),
    );
  }
}

class NhatKyHoatDong extends StatefulWidget {
  const NhatKyHoatDong({super.key});
  @override
  State<NhatKyHoatDong> createState() => _NhatKyHoatDongState();
}

class _NhatKyHoatDongState extends State<NhatKyHoatDong> {
  Map? _nk;
  static const _loai = {
    'dang_nhap': ('nk_dang_nhap', 'Đăng nhập', 'Sign-in'),
    'ai_doc': ('nk_ai_doc', 'AI đọc dữ liệu', 'AI read data'),
    'ai_ghi': ('nk_ai_ghi', 'AI sửa hoặc đề xuất', 'AI edited or suggested'),
    'ai_noi': ('nk_ai_noi', 'Tạo link kết nối AI', 'AI link created'),
    'ai_ngat': ('nk_ai_ngat', 'Ngắt kết nối AI', 'AI disconnected'),
    'kich_hoat': ('nk_kich_hoat', 'Kích hoạt máy Relic', 'Relic device activated'),
    'ghep_may': ('nk_ghep_may', 'Ghép thẻ Relic', 'Relic card paired'),
    'lich_link': ('lich', 'Tạo link lịch Google', 'Google Calendar link created'),
    'chia_se_link': ('nk_chia_se', 'Tạo link xem bản ghi', 'Recording view link created'),
    'tat_link': ('nk_tat_link', 'Tắt link xem bản ghi', 'Recording view link turned off'),
    'vao_nhom': ('nhom', 'Vào nhóm', 'Joined a team'),
    'doi_mat_khau': ('nk_doi_mk', 'Đã đổi mật khẩu', 'Password updated'),
    'dat_lai_mat_khau': ('nk_doi_mk', 'Đã đặt lại mật khẩu', 'Password reset'),
    'dang_xuat_het': ('nk_dang_xuat_het', 'Đã đăng xuất khỏi mọi thiết bị', 'Signed out everywhere'),
    'gan_dang_nhap': ('nk_dang_nhap', 'Gắn cách đăng nhập', 'Sign-in method linked'),
    'go_dang_nhap': ('nk_dang_nhap', 'Gỡ cách đăng nhập', 'Sign-in method removed'),
  };
  static const _congCu = {
    'tim_ban_ghi': ('tìm bản ghi', 'searched recordings'), 'xem_ban_ghi': ('xem bản ghi', 'opened a recording'), 'trich_nguon': ('trích câu gốc', 'quoted a source'),
    'tong_ket': ('xem tổng kết', 'read a summary'), 'viec_dang_theo_doi': ('xem việc theo dõi', 'read follow-ups'), 'them_viec_theo_doi': ('đề xuất việc', 'suggested a task'),
    'sua_viec_theo_doi': ('sửa việc', 'edited a task'), 'bo_viec_theo_doi': ('bỏ việc', 'dropped a task'), 'xong_viec_theo_doi': ('đánh dấu xong việc', 'completed a task'), 'nhac_sap_toi': ('xem nhắc sắp tới', 'read upcoming reminders'),
  };
  static String _chiTiet(String c) => c.replaceAllMapped(RegExp(r'([a-z]+(?:_[a-z]+)+)'), (m) { final t = _congCu[m.group(1)]; return t == null ? m.group(0)! : nn(t.$1, t.$2); });
  @override
  void initState() { super.initState(); _tai(); }
  Future<void> _tai() async { final d = await ApiRelic.i.nhatKy().catchError((_) => <dynamic, dynamic>{}); if (mounted) setState(() => _nk = d); }

  Future<void> _thu(Future<void> Function() f, String tb) async {
    try { await f(); if (mounted) baoNhanh(context, tb); } on LoiRelic catch (e) { if (mounted) baoNhanh(context, e.chu); }
  }

  String _ngay(String ngay) {
    final hom = DateTime.now();
    String h(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
    if (ngay == h(hom)) return nn('Hôm nay', 'Today');
    if (ngay == h(hom.subtract(const Duration(days: 1)))) return nn('Hôm qua', 'Yesterday');
    return ngay.length == 10 ? '${ngay.substring(8)}/${ngay.substring(5, 7)}/${ngay.substring(0, 4)}' : ngay;
  }

  Widget _nhom(List<Widget> ds) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(border: Border.all(color: cs.outline), borderRadius: BorderRadius.circular(16)),
      child: Column(children: [for (final (n, w) in ds.indexed) ...[if (n > 0) Divider(height: 1, indent: 52, color: cs.outline), w]]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final mo = TextStyle(color: cs.onSurfaceVariant, fontSize: 13);
    final ds = (_nk?['ds'] as List? ?? []).whereType<Map>().toList();
    final theoNgay = <String, List<Map>>{};
    for (final x in ds) { (theoNgay['${x['luc'] ?? ''}'.padRight(10).substring(0, 10)] ??= []).add(x); }
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const Text('Nhật ký hoạt động', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
      const SizedBox(height: 2),
      Text('Đăng nhập, AI nào đã đọc dữ liệu của bạn, kích hoạt máy.', style: mo),
        Row(children: [
          const Expanded(child: Text('Giữ nhật ký')),
          DropdownButton<int>(
            value: (_nk?['ngay'] as num?)?.toInt() ?? 90,
            underline: const SizedBox(),
            items: const [DropdownMenuItem(value: 30, child: Text('30 ngày')), DropdownMenuItem(value: 90, child: Text('90 ngày')), DropdownMenuItem(value: 365, child: Text('1 năm')), DropdownMenuItem(value: 0, child: Text('Không lưu'))],
            onChanged: (v) async {
              if (v == null) return;
              if (v == 0 && !await hoiChac(context, 'Không lưu nhật ký?', 'Nhật ký cũ bị xoá, bạn sẽ không xem lại được ai đã đăng nhập hay AI nào đã đọc dữ liệu.', 'Không lưu')) return;
              await _thu(() => ApiRelic.i.datNhatKy(v), 'Đã lưu.');
              await _tai();
            },
          ),
        ]),
        const SizedBox(height: 12),
        if (_nk == null) const LinearProgressIndicator()
        else if (ds.isEmpty) Padding(padding: const EdgeInsets.symmetric(vertical: 24), child: Text('Chưa có hoạt động nào.', style: mo, textAlign: TextAlign.center))
        else for (final e in theoNgay.entries) ...[
          Padding(padding: const EdgeInsets.fromLTRB(4, 14, 4, 8), child: Text(_ngay(e.key), style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: cs.onSurfaceVariant))),
          _nhom([
            for (final x in e.value) Padding(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              IconRelic(_loai['${x['loai']}']?.$1 ?? 'nk_ai_doc', co: 22, mau: cs.onSurface),
              const SizedBox(width: 16),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(_loai['${x['loai']}'] == null ? '${x['loai']}' : nn(_loai['${x['loai']}']!.$2, _loai['${x['loai']}']!.$3), style: const TextStyle(fontSize: 15)),
                if ('${x['chi_tiet'] ?? ''}'.trim().isNotEmpty && '${x['chi_tiet']}'.trim() != 'AI') Padding(padding: const EdgeInsets.only(top: 2), child: Text(_chiTiet('${x['chi_tiet']}'), style: mo, maxLines: 2, overflow: TextOverflow.ellipsis)),
              ])),
              const SizedBox(width: 8),
              Text('${x['luc'] ?? ''}'.length >= 16 ? '${x['luc']}'.substring(11, 16) : '', style: mo),
            ])),
          ]),
        ],
    ]);
  }
}

class ManGopY extends StatelessWidget {
  const ManGopY({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Góp ý cho Relic')),
        body: ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 40), children: const [GopYTaiCho()]),
      );
}

class GopYTaiCho extends StatefulWidget {
  const GopYTaiCho({super.key});
  @override
  State<GopYTaiCho> createState() => _GopYTaiChoState();
}

class _GopYTaiChoState extends State<GopYTaiCho> {
  List<Map>? _ds;
  String _loai = 'them';
  String? _kq;
  final _o = TextEditingController();
  static const _loaiTen = {'them': 'Muốn thêm chức năng', 'bot': 'Muốn bớt / đơn giản hơn', 'loi': 'Báo lỗi', 'khac': 'Khác'};
  @override
  void initState() { super.initState(); _tai(); }
  @override
  void dispose() { _o.dispose(); super.dispose(); }
  Future<void> _tai() async { final d = await ApiRelic.i.dsGopY().catchError((_) => <Map>[]); if (mounted) setState(() => _ds = d); }
  Future<void> _gui() async {
    try {
      await ApiRelic.i.guiGopY(_loai, _o.text);
      _o.clear();
      if (mounted) setState(() => _kq = 'Đã gửi. Cảm ơn bạn!');
      await _tai();
    } on LoiRelic catch (e) {
      if (mounted) setState(() => _kq = e.chu);
    }
  }
  @override
  Widget build(BuildContext context) {
    final mo = TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 13);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const Text('Góp ý cho Relic', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
      const SizedBox(height: 4),
      Text('Bạn muốn Relic thêm hay bớt chức năng gì, hay gặp lỗi ở đâu? Đội Relic đọc từng góp ý và trả lời ngay tại đây.', style: mo),
      const SizedBox(height: 12),
      DropdownButtonFormField<String>(isExpanded: true, initialValue: _loai, items: [for (final e in _loaiTen.entries) DropdownMenuItem(value: e.key, child: Text(e.value))], onChanged: (v) => setState(() => _loai = v ?? 'khac')),
      const SizedBox(height: 10),
      TextField(controller: _o, minLines: 3, maxLines: 8, maxLength: 2000, decoration: const InputDecoration(hintText: 'Ví dụ: muốn Relic nhắc qua Zalo')),
      FilledButton(onPressed: _gui, child: const Text('Gửi góp ý')),
      if (_kq != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(_kq!, style: mo)),
      const SizedBox(height: 16),
      if (_ds != null && _ds!.isNotEmpty) const Text('Góp ý đã gửi', style: TextStyle(fontWeight: FontWeight.w600)),
      for (final g in _ds ?? const <Map>[]) ListTile(contentPadding: EdgeInsets.zero,
          title: Text('${g['noi_dung'] ?? ''}'),
          subtitle: Text(g['tra_loi'] != null ? 'Relic trả lời: ${g['tra_loi']}' : '${_loaiTen['${g['loai']}'] ?? ''} · ${'${g['luc'] ?? ''}'.length >= 16 ? '${g['luc']}'.substring(0, 16) : ''}')),
    ]);
  }
}

class ManMoiBan extends StatefulWidget {
  const ManMoiBan({super.key});
  @override
  State<ManMoiBan> createState() => _ManMoiBanState();
}

class _ManMoiBanState extends State<ManMoiBan> {
  Map? _d;
  @override
  void initState() { super.initState(); ApiRelic.i.gioiThieu().then((d) { if (mounted) setState(() => _d = d); }, onError: (_) {}); }
  @override
  Widget build(BuildContext context) {
    final d = _d;
    return Scaffold(
      appBar: AppBar(title: const Text('Mời bạn dùng Relic')),
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 40), children: [
        Text('Mỗi người bạn mời: cả hai được thêm ${d?['moi_nguoi'] ?? 60} phút ghi âm mỗi tháng.', style: const TextStyle(fontSize: 15)),
        const SizedBox(height: 14),
        if (d == null) const LinearProgressIndicator() else ...[
          SelectableText('${d['link']}'),
          const SizedBox(height: 10),
          FilledButton.icon(onPressed: () => SharePlus.instance.share(ShareParams(text: 'Mình đang dùng Relic để ghi âm cuộc họp và nhắc việc. Đăng ký bằng link này để cả hai được thêm phút ghi âm: ${d['link']}')),
              icon: const Icon(Icons.ios_share), label: const Text('Gửi link mời')),
          const SizedBox(height: 16),
          Text('Đã mời ${d['so_nguoi'] ?? 0} người · đang được thêm ${d['phut_thuong'] ?? 0} phút mỗi tháng', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
        ],
      ]),
    );
  }
}

class ManTuDien extends StatefulWidget {
  const ManTuDien({super.key});
  @override
  State<ManTuDien> createState() => _ManTuDienState();
}

class _ManTuDienState extends State<ManTuDien> {
  List<Map>? _ds;
  @override
  void initState() { super.initState(); ApiRelic.i.tongQuan().then((d) { if (mounted) setState(() => _ds = [for (final x in (d['tuDien'] as List? ?? [])) if (x is Map) x]); }, onError: (_) {}); }
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Từ điển riêng')),
        body: ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 40), children: [
          Text('Những từ Relic hay chép sai và cách viết đúng. Relic tự học khi bạn dùng "Thay từ chép sai" trong bản ghi.', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
          const SizedBox(height: 8),
          if (_ds == null) const LinearProgressIndicator()
          else if (_ds!.isEmpty) const Padding(padding: EdgeInsets.all(24), child: Text('Chưa có từ nào.', textAlign: TextAlign.center)),
          for (final t in _ds ?? const <Map>[]) ListTile(contentPadding: EdgeInsets.zero, title: Text('${t['sai']} → ${t['dung']}'),
              trailing: IconButton(tooltip: tr('Xoá'), icon: const Icon(Icons.close), onPressed: () async {
                try { final ds = await ApiRelic.i.xoaTuDien('${t['sai']}'); if (mounted) setState(() => _ds = ds); } on LoiRelic catch (e) { if (context.mounted) baoNhanh(context, e.chu); }
              })),
        ]),
      );
}

class HoiCachDung extends StatefulWidget {
  const HoiCachDung({super.key});
  @override
  State<HoiCachDung> createState() => _HoiCachDungState();
}

class _HoiCachDungState extends State<HoiCachDung> {
  final _o = TextEditingController();
  final _lichSu = <Map<String, String>>[];
  bool _dang = false;
  Future<void> _hoi() async {
    final cau = _o.text.trim();
    if (cau.isEmpty || _dang) return;
    setState(() { _dang = true; _lichSu.add({'ai': 'toi', 'chu': cau}); _o.clear(); });
    final tl = await ApiRelic.i.hoiHuongDan(cau, _lichSu.sublist(0, _lichSu.length - 1)).catchError((e) => e is LoiRelic ? e.chu : 'Relic chưa trả lời được, bạn thử lại nha.');
    if (mounted) setState(() { _dang = false; _lichSu.add({'ai': 'relic', 'chu': tl}); });
  }
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const Text('Hỏi cách dùng Relic', style: TextStyle(fontWeight: FontWeight.w600)),
      const SizedBox(height: 8),
      for (final t in _lichSu) Align(alignment: t['ai'] == 'toi' ? Alignment.centerRight : Alignment.centerLeft, child: Container(
        margin: const EdgeInsets.only(bottom: 6), padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(color: t['ai'] == 'toi' ? cs.surfaceContainerHighest : null, border: t['ai'] == 'toi' ? null : Border.all(color: cs.outline), borderRadius: BorderRadius.circular(14)),
        child: Text(t['chu']!))),
      if (_dang) const LinearProgressIndicator(),
      Row(children: [
        Expanded(child: TextField(controller: _o, onSubmitted: (_) => _hoi(), decoration: const InputDecoration(hintText: 'vd: làm sao ghi cuộc họp 2 tiếng?'))),
        IconButton.filled(onPressed: _hoi, icon: const Icon(Icons.arrow_upward)),
      ]),
    ]);
  }
}

class _TraLoiBanGhi extends StatelessWidget {
  const _TraLoiBanGhi({required this.cau, required this.tl});
  final String cau;
  final Future<String> tl;
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return SafeArea(child: Padding(padding: const EdgeInsets.fromLTRB(20, 0, 20, 24), child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(cau, style: const TextStyle(fontWeight: FontWeight.w600)),
      const SizedBox(height: 12),
      FutureBuilder<String>(future: tl, builder: (_, s) => s.connectionState != ConnectionState.done
          ? Text('Relic đang đọc biên bản…', style: TextStyle(color: cs.onSurfaceVariant))
          : SelectableText(s.hasError ? (s.error is LoiRelic ? (s.error as LoiRelic).chu : 'Relic chưa trả lời được, thử lại sau nha.') : s.data ?? '', style: const TextStyle(height: 1.55))),
    ])));
  }
}

Future<void> hoiVeBanGhi(BuildContext context, int id, String cau) =>
    moBang<void>(context: context, isScrollControlled: true, showDragHandle: true, builder: (c) => _TraLoiBanGhi(cau: cau, tl: ApiRelic.i.hoiBanGhi(id, cau)));

class ViecBanGhi extends StatefulWidget {
  const ViecBanGhi({super.key, required this.id, required this.goiY, this.nghe});
  final int id;
  final List<Map> goiY;
  final void Function(int giay)? nghe;
  @override
  State<ViecBanGhi> createState() => _ViecBanGhiState();
}

class _ViecBanGhiState extends State<ViecBanGhi> {
  List<Map>? _ds;
  final _xong = <int>{}, _them = <String>{};
  @override
  void initState() { super.initState(); _tai(); }
  Future<void> _tai() async { final d = await ApiRelic.i.camKetBanGhi(widget.id).catchError((_) => <Map>[]); if (mounted) setState(() => _ds = d); }
  static String _chuan(dynamic x) => '${x ?? ''}'.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

  Future<void> _tick(int id) async {
    setState(() => _xong.add(id));
    final tb = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
    final gui = ApiRelic.i.xong('viec', id);
    tb.showSnackBar(SnackBar(content: const Text('Đã xong'), duration: const Duration(seconds: 4), persist: false, action: SnackBarAction(label: tr('Hoàn tác'), onPressed: () async {
      if (mounted) setState(() => _xong.remove(id));
      try { await gui; await ApiRelic.i.moLai('viec', id); lamMoiAction.value++; } on LoiRelic catch (e) { if (mounted) { setState(() => _xong.add(id)); tb.showSnackBar(SnackBar(content: Text(e.chu))); } }
    })));
    try { await gui; lamMoiAction.value++; } on LoiRelic catch (e) { if (mounted) { setState(() => _xong.remove(id)); tb.showSnackBar(SnackBar(content: Text(e.chu))); } }
  }

  Future<void> _themViec(Map v) async {
    final tb = ScaffoldMessenger.of(context);
    try {
      final han = '${v['han'] ?? ''}';
      await ApiRelic.i.luuSo('loi-hua', {'noi_dung': '${v['viec'] ?? ''}', if (RegExp(r'^\d{4}-\d\d-\d\d').hasMatch(han)) 'han': han.length > 10 ? han : '$han 09:00'});
      setState(() => _them.add(_chuan(v['viec'])));
      lamMoiAction.value++;
      await _tai();
    } on LoiRelic catch (e) { tb.showSnackBar(SnackBar(content: Text(e.chu))); }
  }

  String _han(String h) {
    if (h.length < 10) return h;
    final t = '${h.substring(8, 10)}/${h.substring(5, 7)}';
    return h.length >= 16 ? '$t ${h.substring(11, 16)}' : t;
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme, mo = TextStyle(color: cs.onSurfaceVariant, fontSize: 13);
    final ds = (_ds ?? const <Map>[]).where((h) => h['trang_thai'] != 'xong' && h['id'] is num).toList();
    final daCo = {for (final h in _ds ?? const <Map>[]) _chuan(h['noi_dung'])}..addAll(_them);
    final con = widget.goiY.where((v) => !daCo.contains(_chuan(v['viec']))).toList();
    if (_ds != null && ds.isEmpty && con.isEmpty) return Text('Chưa có việc nào từ bản ghi này.', style: mo);
    Widget chip(String t, {Color? mau}) => Container(padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
        decoration: BoxDecoration(color: (mau ?? cs.onSurfaceVariant).withValues(alpha: .12), borderRadius: BorderRadius.circular(6)),
        child: Text(t, style: TextStyle(fontSize: 12, color: mau ?? cs.onSurfaceVariant)));
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      for (final h in ds) Builder(builder: (_) {
        final id = (h['id'] as num).toInt(), xong = _xong.contains(id), deXuat = h['trang_thai'] == 'de_xuat';
        final han = '${h['han'] ?? ''}', tre = han.isNotEmpty && han.compareTo(DateTime.now().toIso8601String().substring(0, 10)) < 0;
        final ai = [if ('${h['ai_hua'] ?? ''}'.isNotEmpty && h['ai_hua'] != 'Bạn') '${h['ai_hua']}', if ('${h['cho_ai'] ?? ''}'.isNotEmpty) '→ ${h['cho_ai']}'].join(' ');
        return AnimatedOpacity(opacity: xong ? .45 : 1, duration: ChuanChuyenDong.vua, child: Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (!deXuat) Semantics(button: true, label: tr(xong ? 'Đã xong' : 'Đánh dấu xong'), child: InkResponse(onTap: xong ? null : () => _tick(id), radius: 22, child: SizedBox(width: 44, height: 44, child: Align(alignment: Alignment.topLeft, child: AnimatedContainer(
              duration: ChuanChuyenDong.nhanh, width: 24, height: 24, margin: const EdgeInsets.only(top: 1),
              decoration: BoxDecoration(shape: BoxShape.circle, color: xong ? cs.onSurface : Colors.transparent, border: Border.all(color: cs.onSurface, width: 1.6)),
              child: xong ? Icon(Icons.check, size: 15, color: cs.surface) : null))))),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${h['noi_dung'] ?? ''}', style: TextStyle(fontWeight: FontWeight.w500, decoration: xong ? TextDecoration.lineThrough : null)),
            if (coSoTien('${h['noi_dung'] ?? ''}')) const DongSoTien(),
            if (han.isNotEmpty || ai.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 5), child: Wrap(spacing: 6, runSpacing: 4, children: [
              if (han.isNotEmpty) chip(_han(han), mau: tre ? MauRelic.quaHan : null),
              if (ai.isNotEmpty) chip(ai),
            ])),
            if ('${h['cau_goc'] ?? ''}'.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 5), child: InkWell(
              onTap: widget.nghe != null && h['giay_goc'] is num ? () => widget.nghe!((h['giay_goc'] as num).toInt()) : null,
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                if (widget.nghe != null && h['giay_goc'] is num) Padding(padding: const EdgeInsets.only(right: 4), child: Icon(Icons.play_arrow, size: 16, color: cs.onSurfaceVariant, semanticLabel: tr('Nghe lại đoạn gốc'))),
                Expanded(child: Text('"${h['cau_goc']}"', style: mo.copyWith(fontStyle: FontStyle.italic))),
              ]))),
            if (deXuat) Row(children: [
              TextButton(onPressed: () async { await ApiRelic.i.camKet(id, true); await _tai(); lamMoiAction.value++; }, child: const Text('Xác nhận')),
              TextButton(onPressed: () async { await ApiRelic.i.camKet(id, false); await _tai(); }, child: const Text('Bỏ')),
            ]),
          ])),
        ])));
      }),
      for (final v in con) Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: Row(children: [
        Expanded(child: Text('${v['viec'] ?? ''}${'${v['nguoi'] ?? ''}'.isNotEmpty ? ' — ${v['nguoi']}' : ''}', style: mo.copyWith(fontSize: 14))),
        TextButton(onPressed: () => _themViec(v), child: const Text('+ Action')),
      ])),
    ]);
  }
}

Future<void> baoAISai(BuildContext context, int id) async {
  final c = await hoiChu(context, 'Relic hiểu sai chỗ nào?', goiY: 'Ví dụ: việc giao nhầm người, sai số tiền, sai hạn', nhieuDong: true, nut: 'Gửi');
  if (c == null || c.trim().isEmpty || !context.mounted) return;
  try {
    await ApiRelic.i.guiGopY('ai_sai', 'Bản ghi #$id: ${c.trim()}');
    if (context.mounted) baoNhanh(context, 'Cảm ơn bạn! Đội Relic đã nhận và sẽ xem lại bản ghi này.');
  } on LoiRelic catch (e) {
    if (context.mounted) baoNhanh(context, e.chu);
  }
}
