import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart' hide Text, InputDecoration;
import 'package:permission_handler/permission_handler.dart';
import 'api.dart';
import 'giao_dien.dart';
import 'ngon_ngu.dart';

const chuTBBat = 'Đã bật thông báo. Tới giờ, Relic sẽ báo kể cả khi app đang đóng.';
const chuTBChanMay = 'Máy đang chặn thông báo của Relic, nên Relic chưa nhắc được. Bật lại trong cài đặt của máy rồi bấm Bật thông báo ở Hồ sơ > Thông báo.';
const chuTBChanWeb = 'Trình duyệt đang chặn thông báo, nên Relic chưa nhắc được. Bật lại trong cài đặt trình duyệt rồi bấm Bật thông báo ở Hồ sơ > Thông báo.';

Future<bool> Function() xinQuyenThongBao = () async {
  try { return (await Permission.notification.request()).isGranted; } catch (_) { return false; }
};
Future<bool> Function() coQuyenThongBao = () async {
  try { return await Permission.notification.isGranted; } catch (_) { return false; }
};

void Function()? sangHoiRelic;

Future<String> batThongBao() async => await xinQuyenThongBao() ? chuTBBat : kIsWeb ? chuTBChanWeb : chuTBChanMay;

class DanhSachConLam extends StatefulWidget {
  const DanhSachConLam({super.key, this.boThongBao = false, required this.moMuc});
  final bool boThongBao;
  final void Function(String muc) moMuc;
  @override
  State<DanhSachConLam> createState() => _DanhSachConLamState();
}

class _DanhSachConLamState extends State<DanhSachConLam> {
  Map? _ai, _quyen;
  bool? _tb;
  String? _bao;

  @override
  void initState() {
    super.initState();
    ApiRelic.i.tongQuan().then((d) { if (mounted && d['ai'] is Map) setState(() => _ai = d['ai'] as Map); }, onError: (_) {});
    ApiRelic.i.taiKhoan().then((d) { final q = (d['su_dung'] as Map?)?['quyen']; if (mounted && q is Map) setState(() => _quyen = q); }, onError: (_) {});
    if (!widget.boThongBao) coQuyenThongBao().then((v) { if (mounted) setState(() => _tb = v); });
  }

  Future<void> _doiAI(Map moi, Map them) async {
    final cu = _ai;
    setState(() => _ai = {...?_ai, ...moi});
    try { await ApiRelic.i.datCaiDatAI(them); } on LoiRelic catch (e) { if (mounted) setState(() { _ai = cu; _bao = e.chu; }); }
  }

  Widget _dong(String ten, String cau, Widget dieuKhien) => Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Row(children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(ten, style: const TextStyle(fontSize: 16)),
          Text(cau, style: TextStyle(fontSize: 13, color: Theme.of(context).colorScheme.onSurfaceVariant)),
        ])),
        const SizedBox(width: 12),
        dieuKhien,
      ]));

  @override
  Widget build(BuildContext context) {
    final td = _ai?['tu_dong'] is Map ? _ai!['tu_dong'] as Map : const {};
    final coAI = _ai != null;
    Widget mo(String muc) => OutlinedButton(onPressed: () => widget.moMuc(muc), child: const Text('Mở'));
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (!widget.boThongBao) _dong('Nhắc đúng giờ (thông báo)', 'Relic báo trên máy này khi tới giờ việc bạn đã đặt. Không quảng cáo.',
          Switch(value: _tb == true, onChanged: _tb == null ? null : (v) async {
            if (!v) { await openAppSettings().catchError((_) => false); return; }
            final chu = await batThongBao();
            final ok = await coQuyenThongBao();
            if (mounted) setState(() { _tb = ok; _bao = chu; });
          })),
      _dong('Tổng kết mỗi tối 20:00', 'Mỗi tối Relic tóm tắt việc trong ngày, Chủ nhật tóm tắt cả tuần.',
          Switch(value: td['tom_tat_ngay'] == true, onChanged: !coAI ? null : (v) => _doiAI({'tu_dong': {...td, 'tom_tat_ngay': v}}, {'tu_dong': {'tom_tat_ngay': v}}))),
      _dong('Báo trước giờ hẹn', 'Nhắc sớm 15 phút trước mỗi lịch hẹn. Đổi số phút ở Hồ sơ > Thông báo.',
          Switch(value: ((_ai?['nhac_truoc'] as num?) ?? 0) > 0, onChanged: !coAI ? null : (v) => _doiAI({'nhac_truoc': v ? 15 : 0}, {'nhac_truoc': v ? 15 : 0}))),
      _dong('Lịch (Google / Apple Calendar)', 'Việc có hạn và lời nhắc hiện trong lịch bạn đang dùng.', mo('lich')),
      _dong('Kết nối AI', 'Cách chính để dùng AI của bạn với Relic: Claude, ChatGPT, Gemini, Grok hay Muse đọc bản ghi và việc của bạn.', mo('ai')),
      _dong('Công cụ nâng cao', 'Từ điển riêng, người quen, xuất danh sách bản ghi, nhóm, tìm quanh đây.',
          ValueListenableBuilder<bool>(valueListenable: nangCao, builder: (_, bat, _) => Switch(value: bat,
              onChanged: (v) { nangCao.value = v; v ? ApiRelic.i.datCo('nang_cao') : ApiRelic.i.xoaCo('nang_cao'); }))),
      if (_quyen?['khoa_rieng'] == true) _dong('AI riêng của bạn (API key)', 'Hỏi Relic bằng Claude hoặc GPT trên tài khoản API của bạn, không trừ lượt Relic.', mo('ai')),
      if (_quyen?['che_do_cao'] == true) _dong('Suy nghĩ kỹ', 'Cho câu cần viết, phân tích hay so sánh, trả lời chậm hơn. Chọn ở ô hỏi: Nhanh, Bình thường, Suy nghĩ kỹ.', mo('hoi')),
      if (_bao != null) Padding(padding: const EdgeInsets.only(top: 4), child: Text(_bao!, style: TextStyle(fontSize: 13, color: Theme.of(context).colorScheme.onSurfaceVariant))),
    ]);
  }
}

int? _hoiPhien;

Future<void> moHoiLanDau(BuildContext context, {required void Function(String muc) moMuc}) async {
  if (_hoiPhien == ApiRelic.i.doiPhien) return;
  _hoiPhien = ApiRelic.i.doiPhien;
  String? muc;
  await moHop<void>(context: context, builder: (c) => _HopHoiLanDau(moMuc: (m) { muc = m; Navigator.pop(c); }));
  ApiRelic.i.xongHoiLanDau().catchError((_) {});
  if (muc != null) moMuc(muc!);
}

class _HopHoiLanDau extends StatefulWidget {
  const _HopHoiLanDau({required this.moMuc});
  final void Function(String muc) moMuc;
  @override
  State<_HopHoiLanDau> createState() => _HopHoiLanDauState();
}

class _HopHoiLanDauState extends State<_HopHoiLanDau> {
  String? _tt;
  bool _ok = false;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return AlertDialog(
      title: const Text('Cho Relic nhắc bạn đúng giờ?'),
      content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text('Relic chỉ gửi nhắc việc bạn đã đặt, không quảng cáo.', style: TextStyle(color: cs.onSurfaceVariant)),
        const SizedBox(height: 12),
        Wrap(spacing: 8, runSpacing: 8, children: [
          if (!_ok) FilledButton(onPressed: () async {
            final chu = await batThongBao();
            if (mounted) setState(() { _tt = chu; _ok = chu == chuTBBat; });
          }, child: const Text('Bật thông báo')),
          TextButton(onPressed: () => Navigator.pop(context), child: Text(_ok ? 'Xong' : 'Để sau')),
        ]),
        if (_tt != null) Semantics(liveRegion: true, child: Padding(padding: const EdgeInsets.only(top: 8), child: Text(_tt!, style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13)))),
        const SizedBox(height: 16),
        const Text('Relic còn làm được', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        DanhSachConLam(boThongBao: true, moMuc: widget.moMuc),
      ])),
    );
  }
}
