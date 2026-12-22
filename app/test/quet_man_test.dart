import 'package:flutter/material.dart' hide Text;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relic/ban_ghi.dart';
import 'package:relic/cong_cu.dart';
import 'package:relic/dang_nhap.dart';
import 'package:relic/giao_dien.dart';
import 'package:relic/ho_so.dart';
import 'package:relic/hom_nay.dart';
import 'package:relic/ket_noi_the.dart';
import 'package:relic/ngon_ngu.dart';
import 'package:relic/nhom_ai.dart';
import 'package:relic/them_tinh_nang.dart';
import 'package:relic/thong_tin.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  for (final k in ['plugins.it_nomads.com/flutter_secure_storage', 'dev.fluttercommunity.plus/share', 'plugins.flutter.io/url_launcher', 'flutter_blue_plus/methods', 'home_widget']) {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(MethodChannel(k), (_) async => null);
  }
  tearDown(() => ngonNgu.value = 'vi');
  final vi = RegExp('[ạảấầậắằặếềệịọốồộớờợụứừựỳđĐăâêôơư]');
  final man = <String, Widget Function()>{
    'hom-nay': () => Scaffold(body: HomNay(moHoiRelic: (_) {})),
    'ban-ghi': () => const Scaffold(body: DanhSachBanGhi()),
    'chi-tiet-ban-ghi': () => const ChiTietBanGhi(id: 1),
    'ho-so': () => const Scaffold(body: HoSo()),
    'viec-theo-doi': () => const ManViecTheoDoi(),
    'lich-nhac': () => const ManLichNhac(),
    'tai-chinh': () => const ManTaiChinh(),
    'mau-tom-tat': () => const ManMauTomTat(),
    'the-relic': () => const KetNoiThe(),
    'ket-noi-ai': () => const ManKetNoiAI(),
    'nhom': () => const ManNhom(),
    'tri-nho': () => const ManTriNho(),
    'bao-mat': () => const ManBaoMat(),
    'gop-y': () => const ManGopY(),
    'moi-ban': () => const ManMoiBan(),
    'tu-dien': () => const ManTuDien(),
    'thung-rac': () => const ManThungRac(),
    'huong-dan': () => const ManHuongDan(),
    'dang-nhap': () => const DangNhap(),
    'them-may': () => const DangNhap(themMay: true),
  };
  for (final nn in ['vi', 'en']) {
    for (final e in man.entries) {
      testWidgets('quét $nn ${e.key}', (t) async {
        ngonNgu.value = nn;
        t.view.physicalSize = const Size(390, 844); t.view.devicePixelRatio = 1; addTearDown(t.view.reset);
        final loi = <String>[];
        final cu = FlutterError.onError;
        FlutterError.onError = (d) => loi.add(d.exceptionAsString().split('\n').first);
        await t.pumpWidget(MaterialApp(theme: giaoDienRelic(Brightness.light), home: e.value()));
        await t.pump(const Duration(seconds: 1));
        await t.pump(const Duration(seconds: 1));
        FlutterError.onError = cu;
        final chu = find.byType(RichText).evaluate().map((x) => (x.widget as RichText).text.toPlainText()).toSet();
        final sot = nn == 'en' ? chu.where(vi.hasMatch).toList() : <String>[];
        debugPrint('QUET|$nn|${e.key}|loi=${loi.toSet().join(' // ')}|so_chu=${chu.length}|sot=${sot.join(' ~ ')}');
        await t.pumpWidget(const SizedBox());
        await t.pump(const Duration(seconds: 12));
      });
    }
  }
}
