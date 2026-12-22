import 'dart:async';
import 'package:flutter/material.dart' hide Text, InputDecoration;
import 'ngon_ngu.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'api.dart';
import 'giao_dien.dart';
import 'dang_nhap.dart';
import 'khung.dart';
import 'widget_relic.dart';
import 'don_may.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await napCheDoGiaoDien();
  await napNgonNgu();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await ApiRelic.i.napPhien();
  ApiRelic.i.layTruocTongQuan();
  if (!ApiRelic.i.daVao) unawaited(donPhanConLai());
  unawaited(batWidget());
  duongDauRelic = Uri.base.fragment.startsWith('/') ? Uri.base.fragment : '/';
  ApiRelic.khiHetPhien = veDangNhapKhiHetPhien;
  ApiRelic.khiDangNhapLai = () => dieuHuongRelic.currentState?.pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const KhungRelic()), (_) => false);
  runApp(const AppRelic());
}

final dieuHuongRelic = GlobalKey<NavigatorState>();
final thongBaoRelic = GlobalKey<ScaffoldMessengerState>();

void veDangNhapKhiHetPhien() {
  dieuHuongRelic.currentState?.pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const DangNhap()), (_) => false);
  thongBaoRelic.currentState?..hideCurrentSnackBar()..showSnackBar(SnackBar(content: Text('Phiên đăng nhập đã hết, bạn đăng nhập lại nha.')));
}

class AppRelic extends StatelessWidget {
  const AppRelic({super.key});
  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Listenable.merge([cheDoGiaoDien, ngonNgu]),
        builder: (_, _) => MaterialApp(
          key: ValueKey(ngonNgu.value),
          navigatorKey: dieuHuongRelic,
          scaffoldMessengerKey: thongBaoRelic,
          title: 'Relic',
          locale: Locale(ngonNgu.value),
          supportedLocales: const [Locale('vi'), Locale('en')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          debugShowCheckedModeBanner: false,
          scrollBehavior: const CuonDanHoi(),
          theme: giaoDienRelic(Brightness.light),
          darkTheme: giaoDienRelic(Brightness.dark),
          themeMode: cheDoGiaoDien.value,
          home: ApiRelic.i.daVao ? const KhungRelic() : const DangNhap(),
        ),
      );
}
