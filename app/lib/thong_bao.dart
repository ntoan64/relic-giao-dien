import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'api.dart';
import 'ngon_ngu.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import 'hom_nay.dart' show docLuc;

class LichBao {
  LichBao(this.id, this.luc, this.tieuDe, this.noiDung);
  final int id;
  final DateTime luc;
  final String tieuDe, noiDung;
}

const _truocHan = Duration(hours: 2), _toiDa = 60;

List<LichBao> lichThongBao(Map d, DateTime bayGio) {
  final ds = <LichBao>[];
  void them(int id, String loai, String viec, dynamic han, [String nguCanh = '']) {
    final luc = docLuc(han);
    if (luc == null || '$han'.length <= 10 || viec.isEmpty) return;
    if (luc.isAfter(bayGio.add(const Duration(days: 7)))) return;
    final gio = '${luc.hour.toString().padLeft(2, '0')}:${luc.minute.toString().padLeft(2, '0')}';
    final truoc = luc.subtract(_truocHan);
    final goc = (loai == 'viec' ? 1 : 2) * 10000000 + id * 2;
    final kem = nguCanh.isEmpty ? viec : '$viec\n$nguCanh';
    if (truoc.isAfter(bayGio)) ds.add(LichBao(goc, truoc, '🟡 Sắp tới hạn · $gio', kem));
    if (luc.isAfter(bayGio)) ds.add(LichBao(goc + 1, luc, '🔴 Tới hạn', truoc.isAfter(bayGio) ? viec : kem));
  }
  for (final h in (d['hua'] is List ? d['hua'] as List : const []).whereType<Map>()) {
    if (h['id'] is num) them((h['id'] as num).toInt(), 'viec', '${h['noi_dung'] ?? ''}', h['han']);
  }
  for (final n in (d['nhac'] is List ? d['nhac'] as List : const []).whereType<Map>()) {
    if (n['id'] is num) them((n['id'] as num).toInt(), 'nhac', '${n['viec'] ?? ''}', n['luc'], '${n['ngu_canh'] ?? ''}');
  }
  ds.sort((a, b) => a.luc.compareTo(b.luc));
  return ds.take(_toiDa).toList();
}

class ThongBao {
  static final _p = FlutterLocalNotificationsPlugin();
  static bool _san = false;

  static Future<void> _khoiTao() async {
    if (_san || kIsWeb) return;
    tzdata.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Ho_Chi_Minh'));
    await _p.initialize(settings: InitializationSettings(
      android: const AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(requestAlertPermission: false, requestBadgePermission: false, requestSoundPermission: false, notificationCategories: [
        DarwinNotificationCategory('lenh', actions: [DarwinNotificationAction.plain('hoan_tac', 'Hoàn tác', options: {DarwinNotificationActionOption.foreground})]),
        DarwinNotificationCategory('ban_ghi', actions: [DarwinNotificationAction.plain('lay_ve', 'Lấy về', options: {DarwinNotificationActionOption.foreground})]),
      ]),
    ), onDidReceiveNotificationResponse: _bam);
    _san = true;
    final mo = await _p.getNotificationAppLaunchDetails();
    final r = mo?.notificationResponse;
    if (mo?.didNotificationLaunchApp == true && r != null) unawaited(_bam(r));
  }

  static void Function()? khiLayVe;
  static int _soLenh(int id) => 800000000 + id % 100000000;

  static Future<void> _bam(NotificationResponse r) async {
    if (r.actionId == 'lay_ve' || r.payload == 'lay_ve') {
      khiLayVe?.call();
      return;
    }
    final id = int.tryParse((r.payload ?? '').replaceFirst('lenh:', ''));
    if (r.actionId != 'hoan_tac' || id == null) return;
    try {
      await hien(_soLenh(id), 'Đã hoàn tác', await ApiRelic.i.hoanTac(id));
    } catch (_) {
      await hien(_soLenh(id), 'Chưa hoàn tác được', 'Mở Relic, vào Action để sửa hoặc bỏ việc vừa tạo.');
    }
  }

  static Future<void> hien(int id, String tieuDe, String noiDung, {String? payload, List<AndroidNotificationAction>? nut, String? loai}) async {
    if (kIsWeb) return;
    try {
      await _khoiTao();
      await _p.show(id: id, title: tieuDe, body: noiDung, payload: payload, notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails('lenh-the', 'Lệnh từ thẻ', channelDescription: 'Kết quả lệnh nói qua thẻ Relic',
            importance: Importance.high, priority: Priority.high, actions: nut, styleInformation: BigTextStyleInformation(noiDung)),
        iOS: DarwinNotificationDetails(categoryIdentifier: loai),
      ));
    } catch (e) {
      debugPrint('Thông báo lỗi: $e');
    }
  }

  static Future<void> lamMoiLich() async {
    if (kIsWeb || ApiRelic.i.xemThu) return;
    try { await xepLich(await ApiRelic.i.tongQuan()); } catch (_) {}
  }

  static Future<void> ketQuaLenh(KetQuaLenh kq) {
    if (kq.daLam) unawaited(lamMoiLich());
    final id = kq.id ?? DateTime.now().millisecondsSinceEpoch % 100000000;
    if (!kq.daLam) return hien(_soLenh(id), 'Relic lưu thành ghi chú', 'Câu vừa nói không phải lệnh nên Relic lưu lại thành ghi chú.');
    final chu = kq.tin.map((t) => t.chu.trim()).where((c) => c.isNotEmpty).join('\n');
    return hien(_soLenh(id), 'Relic đã làm theo lệnh', chu.isEmpty ? 'Xong.' : chu, payload: 'lenh:$id',
        nut: kq.hoanTac ? const [AndroidNotificationAction('hoan_tac', 'Hoàn tác', showsUserInterface: true)] : null, loai: kq.hoanTac ? 'lenh' : null);
  }

  static Future<void> xongBanGhi() async {
    try {
      if ((await ApiRelic.i.tongQuan())['kenhNhac']?['xong_ban_ghi'] != true) return;
    } catch (_) { return; }
    await hien(899999003, nn('Biên bản đã xong', 'Notes are ready'), nn('Mở Relic để xem biên bản.', 'Open Relic to see your notes.'), payload: 'ban_ghi');
  }

  static Future<void> lenhCho(int so) =>
      hien(899999001, 'Có $so lệnh chưa gửi', 'Thẻ ghi các lệnh này lúc chưa kết nối nên Relic chưa chạy. Mở Relic để Gửi hoặc Bỏ.');

  static Future<void> banGhiMoi(int so) => hien(899999002, 'Thẻ có $so bản ghi chưa lấy về', 'Bấm Lấy về để Relic chép lời và viết biên bản.',
      payload: 'lay_ve', nut: const [AndroidNotificationAction('lay_ve', 'Lấy về', showsUserInterface: true)], loai: 'ban_ghi');

  static Future<void> huyHet() async {
    if (kIsWeb) return;
    try { await _p.cancelAll(); } catch (_) {}
  }

  static Future<void> xepLich(Map d) async {
    if (kIsWeb) return;
    try {
      await _khoiTao();
      await _p.cancelAllPendingNotifications();
      const chiTiet = NotificationDetails(
        android: AndroidNotificationDetails('han-viec', 'Hạn việc', channelDescription: 'Nhắc việc sắp tới hạn và tới hạn', importance: Importance.high, priority: Priority.high),
        iOS: DarwinNotificationDetails(),
      );
      final android = _p.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      final dungGio = android == null || (await android.canScheduleExactNotifications() ?? false);
      final cach = dungGio ? AndroidScheduleMode.exactAllowWhileIdle : AndroidScheduleMode.inexactAllowWhileIdle;
      for (final l in lichThongBao(d, DateTime.now())) {
        await _p.zonedSchedule(id: l.id, scheduledDate: tz.TZDateTime.from(l.luc, tz.local), notificationDetails: chiTiet,
            title: l.tieuDe, body: l.noiDung, androidScheduleMode: cach);
      }
    } catch (e) {
      debugPrint('Xếp lịch thông báo lỗi: $e');
    }
  }
}
