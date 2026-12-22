import 'dart:async';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart';
import 'package:home_widget/home_widget.dart';
import 'package:live_activities/live_activities.dart';
import 'api.dart';

const nhomApp = 'group.vn.relic.relic';
bool get _diDong => !kIsWeb && (defaultTargetPlatform == TargetPlatform.iOS || defaultTargetPlatform == TargetPlatform.android);
bool get _iOS => !kIsWeb && Platform.isIOS;

DateTime? _luc(Object? v) => v == null ? null : DateTime.tryParse('$v'.replaceFirst(' ', 'T'));

({String gio, String viec})? viecTiepTheo(Map d, DateTime bayGio) {
  final ds = <(DateTime, String)>[];
  for (final n in (d['nhacDs'] is List ? d['nhacDs'] as List : const []).whereType<Map>()) {
    final l = _luc(n['luc']);
    if (l != null && l.isAfter(bayGio)) ds.add((l, '${n['viec'] ?? ''}'));
  }
  for (final h in (d['hua'] is List ? d['hua'] as List : const []).whereType<Map>()) {
    final l = _luc(h['han']);
    if (l != null && l.isAfter(bayGio)) ds.add((l, '${h['noi_dung'] ?? ''}'));
  }
  for (final l in (d['lichDs'] is List ? d['lichDs'] as List : const []).whereType<Map>()) {
    final thu = l['thu'] is int ? l['thu'] as int : int.tryParse('${l['thu']}');
    final gio = l['gio'] is int ? l['gio'] as int : int.tryParse('${l['gio']}'), phut = l['phut'] is int ? l['phut'] as int : int.tryParse('${l['phut']}') ?? 0;
    if (thu == null || gio == null) continue;
    var ngay = DateTime(bayGio.year, bayGio.month, bayGio.day, gio, phut).add(Duration(days: (thu - bayGio.weekday % 7 + 7) % 7));
    if (!ngay.isAfter(bayGio)) ngay = ngay.add(const Duration(days: 7));
    ds.add((ngay, '${l['viec'] ?? ''}'));
  }
  if (ds.isEmpty) return null;
  ds.sort((a, b) => a.$1.compareTo(b.$1));
  final (l, viec) = ds.first;
  String h(int v) => v.toString().padLeft(2, '0');
  final cungNgay = l.year == bayGio.year && l.month == bayGio.month && l.day == bayGio.day;
  return (gio: cungNgay ? '${h(l.hour)}:${h(l.minute)}' : '${h(l.day)}/${h(l.month)} ${h(l.hour)}:${h(l.minute)}', viec: viec);
}

Future<void> batWidget() async {
  if (!_diDong) return;
  try { await HomeWidget.setAppGroupId(nhomApp); } catch (_) {}
}

Future<void> capNhatWidget(Map d) async {
  if (!_diDong) return;
  try {
    final v = viecTiepTheo(d, DateTime.now());
    await HomeWidget.saveWidgetData<String>('gio', v?.gio ?? '');
    await HomeWidget.saveWidgetData<String>('viec', v?.viec ?? 'Chưa có việc nào sắp tới');
    await HomeWidget.updateWidget(iOSName: 'RelicWidget', androidName: 'RelicWidgetProvider');
  } catch (_) {}
}

final _la = LiveActivities();
String? _idGhi;
Map<String, dynamic> _duGhi = {};
Timer? _hen;

const buocGhi = {
  'dang_ghi': 'Đang ghi',
  'tam_dung': 'Tạm dừng',
  'luu': 'Đang lưu',
  'dong_bo': 'Đang đồng bộ',
  'bien_ban': 'Đang tạo biên bản',
  'xong': 'Đã sẵn sàng',
  'mat_ket_noi': 'Mất kết nối',
  'loi': 'Chưa xử lý được',
};

Future<void> batDauGhiLive({required String loai, required String nguon, DateTime? batDau}) async {
  if (!_iOS) return;
  _hen?.cancel();
  try {
    await _la.init(appGroupId: nhomApp, urlScheme: 'relic');
    if (!await _la.areActivitiesEnabled()) return;
    if (_idGhi != null) await _la.endActivity(_idGhi!);
    _duGhi = {'loai': loai, 'nguon': nguon, 'buoc': 'dang_ghi', 'batDau': (batDau ?? DateTime.now()).millisecondsSinceEpoch / 1000, 'daGhi': 0, 'chu': ''};
    _idGhi = await _la.createActivity('ghi-${DateTime.now().millisecondsSinceEpoch}', _duGhi, removeWhenAppIsKilled: false, iOSEnableRemoteUpdates: false);
  } catch (_) {}
}

Future<void> capNhatGhiLive(String buoc, {DateTime? batDau, Duration? daGhi, String chu = ''}) async {
  final id = _idGhi;
  if (id == null || !buocGhi.containsKey(buoc)) return;
  _duGhi = {..._duGhi, 'buoc': buoc, 'chu': chu, if (batDau != null) 'batDau': batDau.millisecondsSinceEpoch / 1000, if (daGhi != null) 'daGhi': daGhi.inSeconds};
  try { await _la.updateActivity(id, _duGhi); } catch (_) {}
  if (buoc == 'xong' || buoc == 'loi') _hen = Timer(const Duration(seconds: 8), dungGhiLive);
}

Future<void> dungGhiLive() async {
  _hen?.cancel();
  final id = _idGhi;
  _idGhi = null;
  if (id == null) return;
  try { await _la.endActivity(id); } catch (_) {}
}

Future<({bool loi, String chu, bool xuLyLai})?> choBienBan(int lucGui, {bool theoDoi = false}) async {
  if (_idGhi == null && !theoDoi) return null;
  final phien = ApiRelic.i.doiPhien;
  for (var i = 0; i < 40; i++) {
    await Future.delayed(const Duration(seconds: 15));
    if (ApiRelic.i.doiPhien != phien) return null;
    try {
      final kq = (await ApiRelic.i.tongQuan())['ghi_am_ket_qua'];
      if (ApiRelic.i.doiPhien != phien) return null;
      if (kq is Map && (kq['luc'] as num? ?? 0) > lucGui) {
        final loi = kq['loi'] == true;
        await capNhatGhiLive(loi ? 'loi' : 'xong', chu: loi ? 'Mở Relic để gửi lại' : '');
        return (loi: loi, chu: '${kq['chu'] ?? ''}', xuLyLai: kq['xu_ly_lai'] == true);
      }
    } catch (_) {}
  }
  await dungGhiLive();
  return null;
}
