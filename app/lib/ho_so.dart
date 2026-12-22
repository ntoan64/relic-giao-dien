import 'dart:async';
import 'tam_an.dart';
import 'package:flutter/services.dart';
import 'icon_relic.dart';
import 'them_tinh_nang.dart';
import 'thong_tin.dart';
import 'package:flutter/material.dart' hide Text, InputDecoration;
import 'ngon_ngu.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'api.dart';
import 'dang_nhap.dart';
import 'ket_noi_the.dart';
import 'giao_dien.dart';
import 'nhom_ai.dart';
import 'cong_cu.dart' show ManMauTomTat, ManLichNhac, gioBanTin, xuatExcel;
import 'tk_nhan.dart' show ManTkNhan;
import 'con_lam.dart';

final mucHoSo = ValueNotifier<String?>(null);

class HoSo extends StatefulWidget {
  const HoSo({super.key});
  @override
  State<HoSo> createState() => _HoSoState();
}

class _HoSoState extends State<HoSo> {
  Map? _d;
  String? _loi;
  bool? _choPhepTB;
  String? _baoTB;
  bool? _telegram;
  Map? _ai;
  late final _vongDoi = AppLifecycleListener(onResume: _xemTelegram);

  @override
  void dispose() { mucHoSo.removeListener(_doiMuc); _vongDoi.dispose(); super.dispose(); }

  @override
  void initState() {
    super.initState();
    mucHoSo.addListener(_doiMuc);
    _taiTK();
    if (!kIsWeb) Permission.notification.isGranted.then((v) { if (mounted) setState(() => _choPhepTB = v); }, onError: (_) {});
    _xemTelegram();
    ApiRelic.i.tongQuan().then((d) { if (mounted && d['ai'] is Map) setState(() => _ai = d['ai'] as Map); }, onError: (_) {});
    _vongDoi;
  }

  void _xemTelegram() => ApiRelic.i.daKetNoiTelegram().then((v) { if (mounted) setState(() => _telegram = v); }, onError: (_) {});

  Future<void> _doiAI(String k, Object v, Future<void> Function() luu) async {
    final cu = _ai;
    setState(() => _ai = {...?_ai, k: v});
    try { await luu(); } on LoiRelic catch (e) { if (mounted) { setState(() => _ai = cu); ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.chu))); } }
  }

  void _taiTK() {
    ApiRelic.i.taiKhoan().then((d) { if (mounted) setState(() { _d = d; _loi = null; }); },
        onError: (e) { if (mounted) setState(() => _loi = e is LoiRelic ? e.chu : 'Chưa tải được tài khoản.'); });
  }

  Future<void> _bamTelegram() async {
    final tb = ScaffoldMessenger.of(context);
    try {
      if (_telegram == true) {
        final ok = await moHop<bool>(context: context, builder: (c) => AlertDialog(
          title: const Text('Ngắt Telegram?'), content: const Text('Relic sẽ không gửi nhắc việc vào Telegram nữa.'),
          actions: [TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Huỷ')), FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Ngắt'))]));
        if (ok != true) return;
        await ApiRelic.i.huyTelegram();
        return _xemTelegram();
      }
      await launchUrl(Uri.parse(await ApiRelic.i.linkKetNoiTelegram()), mode: LaunchMode.externalApplication);
      tb.showSnackBar(const SnackBar(content: Text('Bấm Start trong Telegram để hoàn tất. Xong quay lại đây.')));
    } on LoiRelic catch (e) {
      tb.showSnackBar(SnackBar(content: Text(e.chu)));
    }
  }


  String? get _muc => mucHoSo.value;
  void _doiMuc() { if (mounted) setState(() {}); }
  void _sang(Widget man) => Navigator.of(context).push(MaterialPageRoute(builder: (_) => man));
  static const _tenMuc = {'thong-tin': 'Thông tin', 'goi': 'Gói', 'thong-bao': 'Thông báo', 'noi-chuyen': 'Relic nói chuyện', 'lich': 'Lịch', 'con-lam': 'Relic còn làm được', 'tro-giup': 'Trợ giúp'};
  void _mo(String k) {
    if (k == 'hoi') return sangHoiRelic?.call();
    final man = {'may': const KetNoiThe() as Widget, 'ai': const ManKetNoiAI(), 'tri-nho': const ManTriNho()}[k];
    if (man != null) return _sang(man);
    mucHoSo.value = k;
  }

  String _phu(String k, Map tk, Map sd) {
    final g = sd['ghi_am_phut'] is Map ? sd['ghi_am_phut'] as Map : null, kenh = _d?['kenh'] is Map ? _d!['kenh'] as Map : const {};
    switch (k) {
      case 'goi':
        if ('${sd['ten_goi'] ?? ''}'.isEmpty) return '';
        final con = g == null ? null : ((g['toi_da'] as num? ?? 0) - (g['da'] as num? ?? 0)).clamp(0, 1 << 30).round();
        return '${tr('${sd['ten_goi']}')}${con == null ? '' : ' · ${nn('còn ${_so(con)} phút', '${_so(con)} min left')}'}';
      case 'thong-bao':
        final ds = [if (_choPhepTB == true) tr('Trên máy'), if (kenh['email'] == true) 'Email', if ('${_ai?['ban_tin_sang'] ?? ''}'.isNotEmpty) tr('Bản tin sáng')];
        return ds.isEmpty ? tr('Chưa bật') : ds.join(', ');
      case 'noi-chuyen':
        final ten = '${_ai?['ten_goi'] ?? ''}'.trim();
        return ten.isEmpty || ten == 'Bạn' || ten == 'You' ? '' : nn('Gọi bạn là $ten', 'Calls you $ten');
      case 'tri-nho': return tr('Những gì Relic giữ về bạn, chỉ bạn thấy');
      case 'lich': return 'Google Calendar, Apple Calendar';
      case 'con-lam': return tr('Những tính năng đang tắt, bật khi bạn cần');
      case 'tro-giup': return tr('Hướng dẫn, góp ý');
    }
    return '';
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tk = _d?['taiKhoan'] is Map ? _d!['taiKhoan'] as Map : const {};
    final sd = _d?['su_dung'] is Map ? _d!['su_dung'] as Map : const {};
    final ten = '${tk['ten'] ?? ''}'.trim(), email = '${tk['email'] ?? ''}';
    return ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 32), children: [
      if (_loi != null) _d == null ? Padding(padding: const EdgeInsets.only(bottom: 8), child: Row(children: [Expanded(child: Text(_loi!, style: TextStyle(color: cs.error))), TextButton(onPressed: () { setState(() => _loi = null); _taiTK(); }, child: const Text('Thử lại'))]))
          : DongDuLieuCu(thuLai: () { setState(() => _loi = null); _taiTK(); }),
      if (_muc == null) ...[
        const Text('Hồ sơ', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600, letterSpacing: -.4)),
        const SizedBox(height: 12),
        Center(child: CircleAvatar(radius: 38, backgroundColor: cs.onSurface,
            child: Text((ten.isNotEmpty ? ten : email).characters.firstOrNull?.toUpperCase() ?? 'R',
                style: TextStyle(color: cs.surface, fontSize: 30, fontWeight: FontWeight.w600)))),
        const SizedBox(height: 14),
        Center(child: Text(ten.isNotEmpty ? ten : 'Tài khoản của bạn', style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w600, letterSpacing: -.3))),
        if (email.isNotEmpty) Center(child: Padding(padding: const EdgeInsets.only(top: 2), child: Text(email, style: TextStyle(color: cs.onSurfaceVariant)))),
        const SizedBox(height: 28),
        for (final nhom in const [
          [('thong-tin', 'ho_so', 'Thông tin'), ('may', 'the_relic', 'Thẻ'), ('goi', 'thong_ke', 'Gói')],
          [('thong-bao', 'thong_bao', 'Thông báo'), ('noi-chuyen', 'tin_nhan', 'Relic nói chuyện'), ('tri-nho', 'bao_mat', 'Trí nhớ'), ('lich', 'lich', 'Lịch'), ('ai', 'ket_noi_ai', 'Kết nối AI'), ('con-lam', 'cai_dat', 'Relic còn làm được')],
          [('tro-giup', 'huong_dan', 'Trợ giúp')],
        ]) Container(
          margin: const EdgeInsets.only(bottom: 14),
          decoration: BoxDecoration(border: Border.all(color: cs.outline), borderRadius: BorderRadius.circular(16)),
          child: Column(children: [
            for (final (n, (k, icon, ten)) in nhom.indexed) ...[
              if (n > 0) Divider(height: 1, indent: 52, color: cs.outline),
              InkWell(
                onTap: () => _mo(k),
                borderRadius: BorderRadius.circular(16),
                child: Padding(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13), child: Row(children: [
                  IconRelic(icon, co: 22, mau: cs.onSurface, donSac: true),
                  const SizedBox(width: 14),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(ten, style: const TextStyle(fontSize: 16)),
                    if (_phu(k, tk, sd).isNotEmpty) Padding(padding: const EdgeInsets.only(top: 2),
                        child: Text(_phu(k, tk, sd), maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant))),
                  ])),
                  Icon(Icons.chevron_right, size: 20, color: cs.onSurfaceVariant),
                ])),
              ),
            ],
          ]),
        ),
      ] else ...[
        Align(alignment: Alignment.centerLeft, child: TextButton.icon(onPressed: () => mucHoSo.value = null, icon: const Icon(Icons.arrow_back, size: 18), label: const Text('Hồ sơ'))),
        Padding(padding: const EdgeInsets.fromLTRB(4, 0, 4, 8), child: Text(_tenMuc[_muc] ?? '', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w600, letterSpacing: -.4))),
      ],
      if (_muc == 'thong-tin') ...[
      if (_d?['taiKhoan'] is Map && (_d!['taiKhoan'] as Map)['xac_nhan'] == 0) Padding(padding: const EdgeInsets.only(top: 12), child: _The(child: ListTile(
        contentPadding: EdgeInsets.zero, leading: const Icon(Icons.mark_email_unread_outlined),
        title: const Text('Xác nhận email'), subtitle: const Text('Mở thư Relic đã gửi (xem cả mục Spam) để nhận nhắc qua email.'),
        trailing: TextButton(onPressed: () async { final tb = ScaffoldMessenger.of(context); try { await ApiRelic.i.guiLaiXacNhan(); tb.showSnackBar(const SnackBar(content: Text('Đã gửi lại thư xác nhận.'))); } on LoiRelic catch (e) { tb.showSnackBar(SnackBar(content: Text(e.chu))); } }, child: const Text('Gửi lại')),
      ))),
      const SizedBox(height: 12),
      _The(child: TheThongTin(d: _d, onDoi: () => ApiRelic.i.taiKhoan().then((d) { if (mounted) setState(() => _d = d); }))),
      const SizedBox(height: 12),
      _DongMuc('Mời bạn dùng Relic', 'Cả hai được thêm phút ghi âm', () => _sang(const ManMoiBan())),
      _DongMuc('Bảo mật', 'Mật khẩu, máy đã đăng nhập', () => _sang(const ManBaoMat())),
      const SizedBox(height: 12),
      _The(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Giao diện', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        const SizedBox(height: 10),
        const NutSangToi(),
      ])),
      const SizedBox(height: 12),
      _The(child: ValueListenableBuilder<bool>(valueListenable: nangCao, builder: (_, bat, _) => SwitchListTile(contentPadding: EdgeInsets.zero,
          title: const Text('Công cụ nâng cao'), subtitle: const Text('Từ điển riêng, người quen, xuất danh sách bản ghi, nhóm, tìm quanh đây'), value: bat,
          onChanged: (v) { nangCao.value = v; v ? ApiRelic.i.datCo('nang_cao') : ApiRelic.i.xoaCo('nang_cao'); setState(() {}); }))),
      if (nangCao.value) ...[
        const SizedBox(height: 12),
        _DongMuc('Từ điển riêng', 'Từ Relic hay chép sai và cách viết đúng', () => _sang(const ManTuDien())),
        _DongMuc('Người quen', 'Người Relic đã nhận ra trong bản ghi', () => _sang(const ManTriNho())),
        _DongMuc('Xuất danh sách bản ghi', 'Tải danh sách bản ghi về máy', () => xuatExcel(context, 'ban-ghi')),
        _DongMuc('Nhóm', 'Chia sẻ bản ghi với người cùng làm', () => _sang(const ManNhom())),
        _DongMuc(an('nhan_tien') ? 'Tìm quanh đây' : 'Tìm quanh đây, mã QR', 'Tắt sẵn, bạn tự bật', () => _sang(const ManTkNhan())),
      ],
      const SizedBox(height: 12),
      const _The(child: NhatKyHoatDong()),
      ],
      if (_muc == 'goi') ...[
      _The(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Gói ${sd['ten_goi'] ?? ''}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        if (sd['thu_pro_den'] != null) Padding(padding: const EdgeInsets.only(top: 2), child: Text('Tặng kèm máy Relic, dùng đến ${'${sd['thu_pro_den']}'.length >= 10 ? '${sd['thu_pro_den']}'.substring(0, 10).split('-').reversed.join('/') : sd['thu_pro_den']}', style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13))),
        const SizedBox(height: 8),
        if (_d == null) Text('Đang tải mức dùng…', style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13))
        else for (final (k, ten, dv) in const [('ghi_am_phut', 'Phút ghi âm còn lại', 'phút'), ('ai', 'Câu hỏi AI tuần này', 'câu'), ('suy_nghi', 'Suy nghĩ kỹ', 'câu'), ('nghe_goc', 'Nghe lại đoạn gốc', 'lần')])
          if (sd[k] is Map && (sd[k] as Map)['toi_da'] != 0) _DongGoi(ten: ten, dv: dv, m: sd[k] as Map),
        if (sd['luu_tru'] is Map) Padding(padding: const EdgeInsets.only(top: 12), child: Text(_luuTru(sd['luu_tru'] as Map), style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13))),
        if (_d != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text('Mỗi lần hỏi Relic, hỏi trong bản ghi, phân tích sâu hay dùng kỹ năng là 1 câu. Suy nghĩ kỹ tính riêng. Ghi âm, biên bản, lệnh nhắc nhanh và lời nhắc không tính. Hết thì tạm dừng tới 15h Chủ nhật, hoặc nạp thêm 50 câu (35.000đ).', style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13))),
      ])),
      if (sd['goi_them'] is Map) ...[const SizedBox(height: 12), _The(child: _MuaThem(sd: sd, xong: () => ApiRelic.i.taiKhoan().then((d) { if (mounted) setState(() => _d = d); })))],
      if (_d?['thongKe'] is Map) ...[const SizedBox(height: 12), _The(child: ThongKeGoi(tk: _d!['thongKe'] as Map))],
      if (_d?['lichSuDung'] is List) ...[const SizedBox(height: 12), _The(child: _LichSuDung(ds: _d!['lichSuDung'] as List))],
      if (sd['bang_goi'] is Map) ...[const SizedBox(height: 12), _The(child: _BangGoi(bang: sd['bang_goi'] as Map, dang: '${sd['goi'] ?? ''}'))],
      ],
      if (_muc == 'thong-bao') ...[
      if (!kIsWeb && _choPhepTB == false) _The(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Nhắc đúng giờ (thông báo)', style: TextStyle(fontSize: 16)),
        Text(_baoTB ?? 'Relic báo trên máy này khi tới giờ việc bạn đã đặt. Không quảng cáo.', style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant)),
        const SizedBox(height: 8),
        OutlinedButton(onPressed: () async { final chu = await batThongBao(); final ok = await coQuyenThongBao(); if (mounted) setState(() { _baoTB = chu; _choPhepTB = ok; }); }, child: const Text('Bật thông báo')),
      ])),
      _The(child: SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('Nhắc việc qua email'), subtitle: Text('${nn('Gửi tới', 'Sent to')} ${(_d?['taiKhoan'] as Map?)?['email'] ?? ''}'),
          value: (_d?['kenh'] as Map?)?['email'] == true,
          onChanged: (v) async { try { await ApiRelic.i.datKenhNhac(email: v); setState(() => _d = {...?_d, 'kenh': {...?(_d?['kenh'] as Map?), 'email': v}}); } on LoiRelic catch (e) { if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.chu))); } })),
      const SizedBox(height: 12),
      _The(child: SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('Báo khi biên bản xong'), subtitle: const Text('Relic báo lên máy khi viết xong biên bản, khỏi phải ngồi chờ'),
          value: (_d?['kenh'] as Map?)?['xong_ban_ghi'] == true,
          onChanged: (v) async { try { await ApiRelic.i.datKenhNhac(xongBanGhi: v); setState(() => _d = {...?_d, 'kenh': {...?(_d?['kenh'] as Map?), 'xong_ban_ghi': v}}); } on LoiRelic catch (e) { if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.chu))); } })),
      const SizedBox(height: 12),
      _The(child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Icon(Icons.send_rounded, color: _telegram == true ? MauRelic.trangThai : cs.onSurfaceVariant),
        title: const Text('Telegram', style: TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(_telegram == true ? 'Đã kết nối: nhắc việc và biên bản gửi vào Telegram' : 'Nhận nhắc việc, biên bản, và nhắn lệnh cho Relic qua Telegram.'),
        trailing: Text(_telegram == true ? 'Ngắt' : 'Kết nối', style: TextStyle(color: cs.primary, fontWeight: FontWeight.w600)),
        onTap: _telegram == null ? null : _bamTelegram,
      )),
      if (_ai != null) ...[
        const SizedBox(height: 12),
        _The(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Relic tự động làm', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          for (final (k, ten, mo) in const [('nhac_viec', 'Tự đặt nhắc việc', 'Khi bạn nhắc tới việc có giờ hẹn')])
            SwitchListTile(contentPadding: EdgeInsets.zero, title: Text(ten), subtitle: Text(mo),
                value: (_ai!['tu_dong'] as Map?)?[k] != false,
                onChanged: (v) async {
                  final cu = _ai;
                  setState(() => _ai = {...?_ai, 'tu_dong': {...?(_ai?['tu_dong'] as Map?), k: v}});
                  try { await ApiRelic.i.datCaiDatAI({'tu_dong': {k: v}}); } on LoiRelic catch (e) { if (context.mounted) { setState(() => _ai = cu); ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.chu))); } }
                }),
          _ChonCaiDat(tieuDe: 'Báo trước giờ hẹn', mo: 'phút trước (0 là không báo trước)', giaTri: [0, 5, 15, 30, 60].contains(_ai!['nhac_truoc']) ? _ai!['nhac_truoc'] as int : 0,
              chon: const {0: 'Không', 5: '5 phút', 15: '15 phút', 30: '30 phút', 60: '1 tiếng'}, doi: (v) => _doiAI('nhac_truoc', v, () => ApiRelic.i.datNhacTruoc(v))),
          _ChonCaiDat(tieuDe: 'Bản tin sáng', mo: 'Nhắc và việc tới hạn hôm nay', giaTri: gioBanTin.contains(_ai!['ban_tin_sang']) ? _ai!['ban_tin_sang'] as String : '',
              chon: {for (final g in gioBanTin) g: g.isEmpty ? 'Tắt' : g}, doi: (v) => _doiAI('ban_tin_sang', v, () => ApiRelic.i.datCaiDatAI({'ban_tin_sang': v}))),
          for (final (k, ten, mo) in const [('tom_tat_ngay', 'Tóm tắt cuối ngày', 'Mỗi ngày, riêng Chủ nhật tóm tắt cả tuần')])
            SwitchListTile(contentPadding: EdgeInsets.zero, title: Text(ten), subtitle: Text(mo),
                value: (_ai!['tu_dong'] as Map?)?[k] != false,
                onChanged: (v) async {
                  final cu = _ai;
                  setState(() => _ai = {...?_ai, 'tu_dong': {...?(_ai?['tu_dong'] as Map?), k: v}});
                  try { await ApiRelic.i.datCaiDatAI({'tu_dong': {k: v}}); } on LoiRelic catch (e) { if (context.mounted) { setState(() => _ai = cu); ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.chu))); } }
                }),
        ])),
      ],
      ],
      if (_muc == 'noi-chuyen') ...[
      _DongMuc('Mẫu tóm tắt', 'Chọn cách Relic viết biên bản cho từng loại cuộc ghi.', () => _sang(const ManMauTomTat())),
      const SizedBox(height: 4),
      if (_ai != null) ...[
        _ONoi(khoa: 'ten_goi', nhan: 'Relic gọi bạn là', goiY: 'Tên bạn muốn Relic gọi', giaTri: '${_ai!['ten_goi'] ?? ''}', toiDa: 40),
        _ONoi(khoa: 'huong_dan', nhan: 'Hướng dẫn riêng cho Relic', goiY: "Ví dụ: Tôi là trưởng nhóm bán hàng. Tóm tắt luôn có mục 'Khách cần gì'. Gọi khách hàng bằng tên công ty.", giaTri: '${_ai!['huong_dan'] ?? ''}', toiDa: 800, dong: 4),
        Text('Relic làm theo trong mọi câu trả lời và bản tóm tắt.', style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13)),
        const SizedBox(height: 8),
      ],
      _The(child: Row(children: [const Expanded(child: Text('Ngôn ngữ', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600))), NutNgonNgu(onDoi: (v) => ApiRelic.i.datCaiDatAI({'ngon_ngu': v}).catchError((_) {}))])),
      ],
      if (_muc == 'lich') ...[
      _DongMuc('Google Calendar, Apple Calendar', 'Đưa việc của Relic vào lịch bạn đang dùng, khỏi phải mở Relic mới thấy.', () => moLinkLich(context)),
      _DongMuc('Lịch tuần', 'Việc và lời nhắc trong tuần, xuất ra file khi cần.', () => _sang(const ManLichNhac())),
      ],
      if (_muc == 'con-lam') ...[
      Text('Những tính năng tắt sẵn. Bật cái bạn cần, tắt lại lúc nào cũng được.', style: TextStyle(color: cs.onSurfaceVariant, fontSize: 14)),
      const SizedBox(height: 8),
      DanhSachConLam(moMuc: _mo),
      ],
      if (_muc == 'tro-giup') ...[
      _DongMuc('Hướng dẫn sử dụng', 'Cách ghi, ra lệnh bằng thẻ, hỏi Relic và kết nối AI.', () => _sang(const ManHuongDan())),
      const SizedBox(height: 12),
      const _The(child: GopYTaiCho()),
      ],
      const SizedBox(height: 16),
      if (_muc == null) Center(child: TextButton(
        onPressed: () async {
          if (!await hoiChac(context, 'Đăng xuất Relic khỏi máy này?', '', 'Đăng xuất')) return;
          await ApiRelic.i.dangXuat();
          if (context.mounted) Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const DangNhap()), (_) => false);
        },
        child: Text('Đăng xuất', style: TextStyle(color: cs.error, fontSize: 16)),
      )),
    ]);
  }
}

class _ChonCaiDat<T> extends StatelessWidget {
  const _ChonCaiDat({super.key, required this.tieuDe, required this.mo, required this.giaTri, required this.chon, required this.doi});
  final String tieuDe, mo;
  final T giaTri;
  final Map<T, String> chon;
  final void Function(T) doi;
  @override
  Widget build(BuildContext context) => ListTile(contentPadding: EdgeInsets.zero, title: Text(tieuDe), subtitle: Text(mo),
      trailing: DropdownButton<T>(value: giaTri, underline: const SizedBox.shrink(),
          items: [for (final e in chon.entries) DropdownMenuItem(value: e.key, child: Text(e.value))], onChanged: (v) { if (v != null) doi(v); }));
}

class _The extends StatelessWidget {
  const _The({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => Container(width: double.infinity, padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: Theme.of(context).colorScheme.outline))), child: child);
}

String _so(num n) => n.round().toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => laAnh ? ',' : '.');

String _luuTru(Map lt) {
  final da = lt['da'] as num? ?? 0, toiDa = lt['toi_da'] as num? ?? 0, gan = toiDa > 0 && da / toiDa >= .8;
  String gb(num b) { var s = (b / 1e9).toStringAsFixed(b < 1e10 ? 1 : 0); if (s.endsWith('.0')) s = s.substring(0, s.length - 2); return laAnh ? s : s.replaceAll('.', ','); }
  return nn('Lưu trữ: đã dùng ${gb(da)} / ${gb(toiDa)} GB${gan ? '. Sắp đầy.' : ''}', 'Storage: ${gb(da)} of ${gb(toiDa)} GB used${gan ? '. Almost full.' : ''}');
}

class ThongKeGoi extends StatelessWidget {
  const ThongKeGoi({super.key, required this.tk});
  final Map tk;
  @override
  Widget build(BuildContext context) {
    final mo = Theme.of(context).colorScheme.onSurfaceVariant;
    Widget o(String nhan, String so) => Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(nhan, style: TextStyle(color: mo, fontSize: 13)),
          const SizedBox(height: 4),
          Text(so, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
        ]));
    final giay = tk['giay'] is num ? tk['giay'] as num : 0;
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      o('Ngày có ghi âm', '${tk['ngay'] ?? 0}'),
      o('Bản ghi', '${tk['so'] ?? 0}'),
      o('Tổng giờ', (giay / 3600).toStringAsFixed(1)),
    ]);
  }
}

class _LichSuDung extends StatelessWidget {
  const _LichSuDung({required this.ds});
  final List ds;
  static const _thangEn = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    String ngay(String n) => n.length < 10 ? n : nn('${n.substring(8, 10)}/${n.substring(5, 7)}', '${int.parse(n.substring(8, 10))} ${_thangEn[int.parse(n.substring(5, 7)) - 1]}');
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Lịch sử 30 ngày', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
      const SizedBox(height: 6),
      if (ds.isEmpty) Text('Chưa có bản ghi nào trong 30 ngày qua.', style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13)),
      for (final x in ds) if (x is Map) Padding(padding: const EdgeInsets.symmetric(vertical: 4), child: Row(children: [
        Expanded(child: Text(ngay('${x['ngay'] ?? ''}'))),
        Text(nn('${x['so']} bản ghi · ${_so(x['phut'] as num? ?? 0)} phút', '${x['so']} recording${x['so'] == 1 ? '' : 's'} · ${_so(x['phut'] as num? ?? 0)} min'), style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13)),
      ])),
    ]);
  }
}

class _BangGoi extends StatelessWidget {
  const _BangGoi({required this.bang, required this.dang});
  final Map bang;
  final String dang;
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    String lan(Object? p) { final m = p is num ? p : 30; return m >= 60 ? nn('${_so(m / 60)} tiếng', '${_so(m / 60)} hour${m == 60 ? '' : 's'}') : nn('${_so(m)} phút', '${_so(m)} min'); }
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Các gói', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
      for (final MapEntry(key: k, value: g) in bang.entries) if (g is Map) Padding(padding: const EdgeInsets.only(top: 10), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text.rich(TextSpan(children: [
          TextSpan(text: tr('${g['ten'] ?? k}'), style: const TextStyle(fontWeight: FontWeight.w600)),
          if (k == dang) TextSpan(text: ' · ${tr('Đang dùng')}', style: TextStyle(color: cs.onSurfaceVariant)),
        ])),
        const SizedBox(height: 2),
        Text(nn('${_so(g['ghi_am_phut'] as num? ?? 0)} phút ghi âm/tháng · ${lan(g['ghi_toi_da_phut'])} mỗi lần ghi · ${_so(g['ai'] as num? ?? 0)} câu hỏi Relic/tuần',
            '${_so(g['ghi_am_phut'] as num? ?? 0)} recording min/month · ${lan(g['ghi_toi_da_phut'])} per recording · ${_so(g['ai'] as num? ?? 0)} Relic questions/week'), style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13)),
      ])),
      const SizedBox(height: 10),
      Text('Muốn đổi gói, nhắn Relic qua Zalo hoặc trang Hỗ trợ.', style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13)),
    ]);
  }
}

class _DongGoi extends StatelessWidget {
  const _DongGoi({required this.ten, required this.dv, required this.m});
  final String ten, dv;
  final Map m;
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final da = m['da'] is num ? (m['da'] as num).toInt() : 0, toiDa = m['toi_da'] is num ? (m['toi_da'] as num).toInt() : 0;
    final thang = m['ky'] == 'thang', tuan = m['ky'] == 'tuan', lm = '${m['lam_moi'] ?? ''}', thangSau = (DateTime.now().month % 12 + 1).toString().padLeft(2, '0');
    return Padding(padding: const EdgeInsets.only(top: 12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Expanded(child: Text(ten, style: const TextStyle(fontWeight: FontWeight.w500))),
        Text(dv == 'phút' || tuan ? nn('Còn ${_so((toiDa - da).clamp(0, toiDa))} / ${_so(toiDa)} $dv', '${_so((toiDa - da).clamp(0, toiDa))} of ${_so(toiDa)} ${const {'phút': 'minutes', 'câu': 'questions', 'lần': 'plays'}[dv] ?? dv} left') : 'Đã dùng ${toiDa > 0 ? (da * 100 / toiDa).clamp(0, 100).round() : 0}%', style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13)),
      ]),
      const SizedBox(height: 6),
      ClipRRect(borderRadius: BorderRadius.circular(99), child: LinearProgressIndicator(
          value: toiDa > 0 ? (da / toiDa).clamp(0.0, 1.0) : 0, minHeight: 5, color: cs.onSurface, backgroundColor: cs.surfaceContainerHighest)),
      const SizedBox(height: 4),
      Text(thang ? 'Làm mới ngày 01/$thangSau' : tuan ? (lm.length >= 10 ? 'Làm mới 15h Chủ nhật ${lm.substring(8, 10)}/${lm.substring(5, 7)}' : 'Làm mới 15h Chủ nhật') : 'Làm mới mỗi ngày', style: TextStyle(color: cs.onSurfaceVariant, fontSize: 12)),
    ]));
  }
}

class _ONoi extends StatefulWidget {
  const _ONoi({required this.khoa, required this.nhan, required this.giaTri, this.goiY, this.toiDa, this.dong = 1});
  final String khoa, nhan, giaTri;
  final String? goiY;
  final int? toiDa;
  final int dong;
  @override
  State<_ONoi> createState() => _ONoiState();
}

class _ONoiState extends State<_ONoi> {
  late final _o = TextEditingController(text: widget.giaTri);
  late String _cu = widget.giaTri;
  late final FocusNode _f = FocusNode()..addListener(() { if (!_f.hasFocus) _luu(); });

  Future<void> _luu() async {
    if (_o.text.trim() == _cu.trim()) return;
    final tb = ScaffoldMessenger.of(context);
    try {
      await ApiRelic.i.datCaiDatAI({widget.khoa: _o.text});
      _cu = _o.text;
      tb.showSnackBar(const SnackBar(content: Text('Đã lưu'), duration: Duration(milliseconds: 1400)));
    } on LoiRelic catch (e) {
      tb.showSnackBar(SnackBar(content: Text(e.chu)));
    }
  }

  @override
  void dispose() { _o.dispose(); _f.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.only(top: 12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(widget.nhan, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
        const SizedBox(height: 6),
        TextField(controller: _o, focusNode: _f, minLines: widget.dong, maxLines: widget.dong, maxLength: widget.toiDa,
            textInputAction: widget.dong > 1 ? TextInputAction.newline : TextInputAction.done, onSubmitted: (_) => _luu(),
            decoration: InputDecoration(hintText: widget.goiY, counterText: '')),
      ]));
}

class _DongMuc extends StatelessWidget {
  const _DongMuc(this.ten, this.mo, this.bam);
  final String ten, mo;
  final VoidCallback bam;
  @override
  Widget build(BuildContext context) => Column(children: [
        ListTile(contentPadding: EdgeInsets.zero, title: Text(ten, style: const TextStyle(fontWeight: FontWeight.w600)), subtitle: Text(mo), trailing: const Icon(Icons.chevron_right), onTap: bam),
        const Divider(height: 1),
      ]);
}

Future<void> moHetCau(BuildContext context, String ma) async {
  final cs = Theme.of(context).colorScheme;
  final mua = await moHop<bool>(context: context, builder: (c) => AlertDialog(
    title: const Text('Cần thêm câu hỏi AI?'),
    content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Bạn đã dùng hết câu hỏi AI tuần này. Câu hỏi sẽ làm mới lúc 15h Chủ nhật. Để hỏi tiếp trước lúc đó:', style: TextStyle(height: 1.5)),
      const SizedBox(height: 12),
      for (final d in const ['Thêm 50 câu hỏi, dùng trong 30 ngày', 'Chỉ trừ khi đã hết câu của tuần', 'Ghi âm, biên bản và lời nhắc vẫn chạy bình thường', 'Chuyển khoản xong là cộng ngay'])
        Padding(padding: const EdgeInsets.only(bottom: 8), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('✓', style: TextStyle(color: cs.onSurfaceVariant)), const SizedBox(width: 10), Expanded(child: Text(d)),
        ])),
    ]),
    actionsAlignment: MainAxisAlignment.center,
    actions: [
      SizedBox(width: double.infinity, child: FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Nạp 50 câu · 35.000đ'))),
      TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Đợi đến 15h Chủ nhật')),
    ],
  ));
  if (mua == true && context.mounted) await napThem(context, ma);
}

Future<void> napThem(BuildContext context, String ma) async {
  final tb = ScaffoldMessenger.of(context);
  try {
    final sd = (await ApiRelic.i.taiKhoan())['su_dung'];
    final g = sd is Map && sd['goi_them'] is Map ? (sd['goi_them'] as Map)[ma] : null;
    if (g is! Map || !context.mounted) return;
    await _MuaThem(sd: sd, xong: () {})._mua(context, ma, g);
  } on LoiRelic catch (e) {
    tb.showSnackBar(SnackBar(content: Text(e.chu)));
  }
}

class _MuaThem extends StatelessWidget {
  const _MuaThem({required this.sd, required this.xong});
  final Map sd;
  final VoidCallback xong;

  static String _tien(num n) => '${n.toStringAsFixed(0).replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => '.')}đ';
  static String _ngay(Object? d) => '$d'.length >= 10 ? '$d'.substring(0, 10).split('-').reversed.join('/') : '';

  Future<void> _mua(BuildContext context, String ma, Map g) async {
    final tb = ScaffoldMessenger.of(context);
    if (ApiRelic.i.xemThu) { tb.showSnackBar(const SnackBar(content: Text('Đăng nhập để mua thêm nha.'))); return; }
    try {
      final don = await ApiRelic.i.muaThem(ma);
      if (!context.mounted) return;
      final daTra = await moHop<bool>(context: context, barrierDismissible: false, builder: (_) => _OMua(don: don, ten: nn('${g['ten'] ?? ''}', '${g['ten_en'] ?? g['ten'] ?? ''}')));
      if (daTra == true) { xong(); tb.showSnackBar(const SnackBar(content: Text('Đã nhận thanh toán, Relic cộng vào tài khoản rồi.'))); }
    } on LoiRelic catch (e) {
      tb.showSnackBar(SnackBar(content: Text(e.chu)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final goi = (sd['goi_them'] as Map).cast<String, dynamic>();
    final phut = sd['phut_mua'] is Map ? sd['phut_mua'] as Map : const {};
    final ai = sd['ai_them'] is Map ? sd['ai_them'] as Map : null;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Mua thêm', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
      const SizedBox(height: 2),
      Text('Hết phút hoặc lượt AI thì mua thêm, không cần đổi gói. Phút mua thêm dùng được 12 tháng, chỉ trừ khi đã hết phút của gói.', style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13)),
      const SizedBox(height: 8),
      for (final MapEntry(key: ma, value: g) in goi.entries) if (g is Map) ListTile(
        contentPadding: EdgeInsets.zero, dense: true,
        title: Text(nn('${g['ten'] ?? ma}', '${g['ten_en'] ?? g['ten'] ?? ma}'), style: const TextStyle(fontWeight: FontWeight.w500)),
        trailing: FilledButton.tonal(onPressed: () => _mua(context, ma, g), child: Text(_tien(g['gia'] as num? ?? 0))),
      ),
      if ((phut['con'] as num? ?? 0) > 0) Text('${nn('Còn', 'Left:')} ${phut['con']} ${nn('phút mua thêm', 'bought minutes')}${phut['het_som'] != null ? ' · ${nn('lô gần nhất hết hạn', 'next expiry')} ${_ngay(phut['het_som'])}' : ''}', style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13)),
      if (ai != null && (ai['luot'] as num? ?? 0) > 0) Text('${nn('Còn', '')} ${ai['luot']} ${nn('câu hỏi AI đã nạp, dùng đến', 'extra AI questions left, until')} ${_ngay(ai['den'])}', style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13)),
    ]);
  }
}

class _OMua extends StatefulWidget {
  const _OMua({required this.don, required this.ten});
  final Map don;
  final String ten;
  @override
  State<_OMua> createState() => _OMuaState();
}

class _OMuaState extends State<_OMua> {
  Timer? _hen;
  String _tt = 'Đang chờ chuyển khoản…';
  final _batDau = DateTime.now();

  @override
  void initState() {
    super.initState();
    _hen = Timer.periodic(const Duration(seconds: 4), (_) async {
      if (DateTime.now().difference(_batDau).inMinutes >= 20) { _hen?.cancel(); if (mounted) setState(() => _tt = 'Chưa thấy tiền về. Đã chuyển rồi thì đợi vài phút, Relic sẽ tự cộng.'); return; }
      try {
        final d = await ApiRelic.i.donMuaThem(widget.don['id'] as int);
        if (d['trang_thai'] == 'da_tra' && mounted) { _hen?.cancel(); Navigator.pop(context, true); }
      } catch (_) {}
    });
  }

  @override
  void dispose() { _hen?.cancel(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final d = widget.don, nh = d['ngan_hang'] is Map ? d['ngan_hang'] as Map : const {}, cs = Theme.of(context).colorScheme;
    Widget dong(String nhan, String gt) => Padding(padding: const EdgeInsets.symmetric(vertical: 3), child: Row(children: [
      SizedBox(width: 96, child: Text(nhan, style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13))),
      Expanded(child: SelectableText(gt, style: const TextStyle(fontWeight: FontWeight.w600))),
      IconButton(visualDensity: VisualDensity.compact, icon: const Icon(Icons.copy, size: 16), tooltip: tr('Chép'),
          onPressed: () { Clipboard.setData(ClipboardData(text: gt)); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã chép'))); }),
    ]));
    return AlertDialog(
      title: Text(widget.ten),
      content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (d['qr'] != null) Center(child: ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.network('${d['qr']}', width: 220, height: 220, errorBuilder: (_, _, _) => const SizedBox.shrink()))),
        const SizedBox(height: 10),
        dong(tr('Ngân hàng'), '${nh['ma'] ?? ''}'),
        dong(tr('Số tài khoản'), '${nh['stk'] ?? ''}'),
        dong(tr('Chủ tài khoản'), '${nh['ten'] ?? ''}'),
        dong(tr('Số tiền'), '${d['so_tien'] ?? ''}'),
        dong(tr('Nội dung'), '${d['noi_dung'] ?? ''}'),
        const SizedBox(height: 8),
        Text(_tt, style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13)),
      ])),
      actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Đóng'))],
    );
  }
}

Future<void> moLinkLich(BuildContext context) async {
  final tb = ScaffoldMessenger.of(context);
  final String link;
  try { link = await ApiRelic.i.linkLich(); } on LoiRelic catch (e) { tb.showSnackBar(SnackBar(content: Text(e.chu))); return; }
  if (!context.mounted) return;
  final webcal = link.replaceFirst(RegExp('^https:'), 'webcal:');
  await moBang<void>(context: context, showDragHandle: true, builder: (c) => SafeArea(child: Column(mainAxisSize: MainAxisSize.min, children: [
    Padding(padding: const EdgeInsets.fromLTRB(20, 0, 20, 8), child: Text('Link chỉ hiện một lần, giữ như mật khẩu; tạo link mới thì link cũ hết hiệu lực.', style: TextStyle(color: Theme.of(c).colorScheme.onSurfaceVariant))),
    ListTile(leading: const Icon(Icons.event), title: const Text('Mở Google Calendar'), onTap: () => launchUrl(Uri.parse('https://calendar.google.com/calendar/r?cid=${Uri.encodeComponent(webcal)}'), mode: LaunchMode.externalApplication)),
    ListTile(leading: const Icon(Icons.event_available), title: const Text('Mở Apple Calendar'), onTap: () => launchUrl(Uri.parse(webcal), mode: LaunchMode.externalApplication)),
    ListTile(leading: const Icon(Icons.copy), title: const Text('Chép link'), onTap: () async { await Clipboard.setData(ClipboardData(text: link)); if (c.mounted) Navigator.of(c).pop(); tb.showSnackBar(SnackBar(content: Text(tr('Đã chép link.')))); }),
  ])));
}
