import 'dart:ui' as ui;
import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart' hide Text, InputDecoration;
import 'ngon_ngu.dart';
import 'chuan_giao_dien.dart';
export 'chuan_giao_dien.dart' show ChuanChuyenDong, ChuanBoGoc;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

final cheDoGiaoDien = ValueNotifier<ThemeMode>(ThemeMode.system);
const _khoGd = FlutterSecureStorage();
Future<void> napCheDoGiaoDien() async {
  final v = await _khoGd.read(key: 'relic_giao_dien');
  cheDoGiaoDien.value = ThemeMode.values.firstWhere((m) => m.name == v, orElse: () => ThemeMode.system);
}
void datCheDoGiaoDien(ThemeMode m) { cheDoGiaoDien.value = m; _khoGd.write(key: 'relic_giao_dien', value: m.name); }

class MauRelic {
  static const listen = ChuanMau.listen;
  static const action = ChuanMau.action;
  static const trangThai = ChuanMau.led;
  static const thuongHieu = ChuanMau.thuongHieu;
  static const quaHan = ChuanMau.quaHan;
  static const sapToi = ChuanMau.sapToi;
}

ThemeData giaoDienRelic(Brightness sang) {
  final toi = sang == Brightness.dark;
  final nen = toi ? const Color(0xFF0A0A0A) : Colors.white;
  final chu = toi ? const Color(0xFFF2F2F2) : const Color(0xFF111317);
  final mo = toi ? const Color(0xFFA3A3A3) : const Color(0xFF6B7280);
  final ke = toi ? const Color(0xFF2A2A2A) : const Color(0xFFE8ECF0);
  final nenPhu = toi ? const Color(0xFF1C1C1C) : const Color(0xFFF5F6F8);
  final nenNoi = toi ? const Color(0xFF141414) : Colors.white;
  final chon = toi ? const Color(0xFF262626) : const Color(0xFFF5F6F8);
  final base = ThemeData(brightness: sang, useMaterial3: true, fontFamily: 'BeVietnamPro');
  return base.copyWith(
    scaffoldBackgroundColor: nen,
    colorScheme: ColorScheme.fromSeed(seedColor: MauRelic.thuongHieu, brightness: sang).copyWith(
      surface: nen, onSurface: chu, primary: chu, onPrimary: nen, outline: ke, surfaceContainerHighest: toi ? chon : nenPhu,
      onSurfaceVariant: mo,
      primaryContainer: nenPhu, onPrimaryContainer: chu,
      secondary: chu, onSecondary: nen, secondaryContainer: nenPhu, onSecondaryContainer: chu,
      tertiary: chu, onTertiary: nen, tertiaryContainer: nenPhu, onTertiaryContainer: chu,
      surfaceTint: Colors.transparent, surfaceContainerLowest: nen, surfaceContainerLow: nen, surfaceContainer: toi ? nenNoi : nenPhu, surfaceContainerHigh: toi ? nenNoi : nenPhu,
      inversePrimary: mo, outlineVariant: ke,
      surfaceBright: toi ? nenNoi : null, surfaceDim: toi ? nen : null, inverseSurface: toi ? chu : null, onInverseSurface: toi ? nen : null,
      error: toi ? const Color(0xFFFF8A80) : null, onError: toi ? nen : null,
    ),
    chipTheme: ChipThemeData(backgroundColor: nen, selectedColor: chon, side: BorderSide(color: ke), labelStyle: TextStyle(color: chu, fontFamily: 'BeVietnamPro'), showCheckmark: false),
    dividerTheme: DividerThemeData(color: ke, thickness: 1, space: 1),
    textTheme: base.textTheme.apply(bodyColor: chu, displayColor: chu),
    appBarTheme: AppBarTheme(backgroundColor: nen, foregroundColor: chu, elevation: 0, scrolledUnderElevation: 0, centerTitle: false),
    inputDecorationTheme: InputDecorationTheme(
      filled: true, fillColor: nenPhu,
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
      hintStyle: TextStyle(color: mo),
    ),
    filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(
      backgroundColor: chu, foregroundColor: nen, minimumSize: const Size(64, 52),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      textStyle: const TextStyle(fontFamily: 'BeVietnamPro', fontSize: 16, fontWeight: FontWeight.w600),
    )),
    snackBarTheme: SnackBarThemeData(backgroundColor: chu, contentTextStyle: TextStyle(color: nen, fontFamily: 'BeVietnamPro', fontSize: 14), actionTextColor: nen, disabledActionTextColor: mo),
    dialogTheme: DialogThemeData(backgroundColor: toi ? nenNoi : null, barrierColor: _nenMo),
    popupMenuTheme: PopupMenuThemeData(color: toi ? nenNoi : nen, surfaceTintColor: Colors.transparent, elevation: 8, shadowColor: Colors.black.withValues(alpha: .25),
        menuPadding: const EdgeInsets.all(6), textStyle: TextStyle(color: chu, fontSize: 15, fontFamily: 'BeVietnamPro'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(ChuanBoGoc.the), side: BorderSide(color: ke))),
    bottomSheetTheme: BottomSheetThemeData(backgroundColor: toi ? nenNoi : null, modalBarrierColor: _nenMo),
    pageTransitionsTheme: const PageTransitionsTheme(builders: {
      TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
      TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
    }),
  );
}

final _nenMo = Colors.black.withValues(alpha: .3);
final _loc = ui.ImageFilter.blur(sigmaX: 4, sigmaY: 4);

class CuonDanHoi extends MaterialScrollBehavior {
  const CuonDanHoi();
  @override
  ScrollPhysics getScrollPhysics(BuildContext context) => const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics());
}

class _HopMo<T> extends DialogRoute<T> {
  _HopMo({required super.context, required super.builder, super.themes, super.barrierDismissible, super.barrierLabel}) : super(barrierColor: _nenMo);
  @override
  ui.ImageFilter? get filter => _loc;
}

Future<T?> moHop<T>({required BuildContext context, required WidgetBuilder builder, bool barrierDismissible = true}) {
  final nav = Navigator.of(context, rootNavigator: true);
  return nav.push<T>(_HopMo<T>(context: context, builder: builder, barrierDismissible: barrierDismissible,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel, themes: InheritedTheme.capture(from: context, to: nav.context)));
}

class _BangMo<T> extends ModalBottomSheetRoute<T> {
  _BangMo({required super.builder, required super.isScrollControlled, super.showDragHandle, super.useSafeArea, super.capturedThemes, super.barrierLabel}) : super(modalBarrierColor: _nenMo);
  @override
  ui.ImageFilter? get filter => _loc;
}

Future<T?> moBang<T>({required BuildContext context, required WidgetBuilder builder, bool isScrollControlled = false, bool? showDragHandle, bool useSafeArea = false}) {
  final nav = Navigator.of(context);
  return nav.push<T>(_BangMo<T>(builder: builder, isScrollControlled: isScrollControlled, showDragHandle: showDragHandle, useSafeArea: useSafeArea,
      barrierLabel: MaterialLocalizations.of(context).scrimLabel, capturedThemes: InheritedTheme.capture(from: context, to: nav.context)));
}

class MoCheo extends StatelessWidget {
  const MoCheo({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
      duration: MediaQuery.of(context).disableAnimations ? Duration.zero : ChuanChuyenDong.nhanh,
      switchInCurve: ChuanChuyenDong.cong, switchOutCurve: ChuanChuyenDong.cong,
      transitionBuilder: (c, a) => AnimatedBuilder(animation: a, child: c, builder: (_, c) {
        final m = 2 * (1 - a.value);
        return Opacity(opacity: a.value, child: m < .01 ? c : ImageFiltered(imageFilter: ui.ImageFilter.blur(sigmaX: m, sigmaY: m), child: c));
      }),
      child: child);
}

class LogoRelic extends StatelessWidget {
  const LogoRelic({super.key, this.rong = 112, this.tien = 1});
  final double rong;
  final double tien;
  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size(rong, rong * 16 / 36), painter: _VeLogo(tien));
}

class LogoTho extends StatefulWidget {
  const LogoTho({super.key, this.rong = 112});
  final double rong;
  @override
  State<LogoTho> createState() => _LogoThoState();
}

class _LogoThoState extends State<LogoTho> with SingleTickerProviderStateMixin {
  late final _n = AnimationController(vsync: this, duration: const Duration(seconds: 4))..repeat();
  @override
  void dispose() { _n.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    final size = Size(widget.rong, widget.rong * 16 / 36);
    if (MediaQuery.of(context).disableAnimations) return CustomPaint(size: size, painter: _VeLogo(1));
    return AnimatedBuilder(animation: _n, builder: (_, _) => CustomPaint(size: size, painter: _VeLogo(1, tho: _n.value)));
  }
}

double _nhip(double p, double tu, double dinh, double den) {
  if (p <= tu || p >= den) return 0;
  return Curves.easeInOut.transform(p < dinh ? (p - tu) / (dinh - tu) : (den - p) / (den - dinh));
}

class _VeLogo extends CustomPainter {
  _VeLogo(this.t, {this.tho});
  final double t;
  final double? tho;
  double _doan(double tu, double den) => ((t - tu) / (den - tu)).clamp(0.0, 1.0);
  @override
  void paint(Canvas c, Size s) {
    final k = s.width / 36, net = 2.5 * k;
    final but = Paint()..style = PaintingStyle.stroke..strokeWidth = net..strokeCap = StrokeCap.round;
    void vong(double cx, Color mau, double p, [double tre = 0]) {
      if (p <= 0) return;
      final n = tho == null ? 0.0 : _nhip((tho! - tre) % 1, .12, .22, .32);
      c.drawArc(Rect.fromCircle(center: Offset(cx * k, (8 - .82 * n) * k), radius: 5.5 * k * (1 + .025 * n)), -1.5708, 6.2832 * Curves.easeInOut.transform(p), false, but..color = mau);
    }
    vong(7, MauRelic.listen, _doan(0, .32));
    final v = Curves.easeOut.transform(_doan(.26, .42));
    if (v > 0) {
      final n = tho == null ? 0.0 : _nhip(tho!, .14, .25, .40);
      final rect = Rect.fromCenter(center: Offset(18 * k, 8 * k), width: 6 * k * v * (1 - .25 * n), height: 2 * k);
      c.drawRRect(RRect.fromRectAndRadius(rect, Radius.circular(k)), Paint()..color = MauRelic.trangThai.withValues(alpha: 1 - .3 * n));
    }
    vong(29, MauRelic.action, _doan(.38, .7), .04);
  }
  @override
  bool shouldRepaint(_VeLogo old) => old.t != t || old.tho != tho;
}

class ChuRelic extends StatelessWidget {
  const ChuRelic({super.key, this.co = 30, this.mau});
  final Color? mau;
  final double co;
  @override
  Widget build(BuildContext context) => Text('relic.',
      style: TextStyle(fontFamily: 'Lexend', fontSize: co, fontWeight: FontWeight.w600, fontVariations: const [FontVariation('wght', 600)],
          letterSpacing: -.04 * co, height: 1, color: mau ?? (Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black)));
}

class NutSangToi extends StatefulWidget {
  const NutSangToi({super.key});
  @override
  State<NutSangToi> createState() => _NutSangToiState();
}

class _NutSangToiState extends State<NutSangToi> {
  double? _p;

  @override
  Widget build(BuildContext context) {
    final toi = Theme.of(context).brightness == Brightness.dark;
    final p = _p ?? (toi ? 1.0 : 0.0);
    final keo = _p != null;
    final ms = Duration(milliseconds: keo ? 0 : 450);
    return ValueListenableBuilder<ThemeMode>(valueListenable: cheDoGiaoDien, builder: (context, che, _) => Row(children: [
      Semantics(toggled: toi, label: tr('Chế độ tối'), button: true, child: GestureDetector(
        onTap: () => datCheDoGiaoDien(toi ? ThemeMode.light : ThemeMode.dark),
        onHorizontalDragStart: (_) => setState(() => _p = toi ? 1 : 0),
        onHorizontalDragUpdate: (d) => setState(() => _p = ((_p ?? 0) + d.delta.dx / 34).clamp(0.0, 1.0)),
        onHorizontalDragEnd: (_) { final t = (_p ?? 0) > .5; setState(() => _p = null); datCheDoGiaoDien(t ? ThemeMode.dark : ThemeMode.light); },
        child: AnimatedContainer(
          duration: ms, curve: Curves.easeInOut,
          width: 72, height: 38,
          decoration: BoxDecoration(
            color: Color.lerp(const Color(0xFFDFE5E1), const Color(0xFF050607), p),
            borderRadius: BorderRadius.circular(19),
            border: p > .5 ? Border.all(color: const Color(0xFF1C2026)) : null,
          ),
          child: AnimatedAlign(
            duration: keo ? Duration.zero : const Duration(milliseconds: 500), curve: const Cubic(.6, 0, .2, 1),
            alignment: Alignment(p * 2 - 1, 0),
            child: Container(
              margin: const EdgeInsets.all(3), width: 32, height: 32,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Color.lerp(Colors.white, const Color(0xFF2A2E35), p),
                boxShadow: [
                  BoxShadow(color: MauRelic.thuongHieu.withValues(alpha: .25 * (1 - p)), blurRadius: 6, offset: const Offset(0, 2)),
                  BoxShadow(color: const Color(0xBF6F8CFF).withValues(alpha: .75 * p), blurRadius: 14, spreadRadius: -2),
                ],
              ),
              alignment: Alignment.center,
              child: CustomPaint(size: const Size(24, 12), painter: _LogoNut(p > .5)),
            ),
          ),
        ),
      )),
      const SizedBox(width: 12),
      ChoiceChip(label: const Text('Theo thiết bị'), selected: che == ThemeMode.system, onSelected: (_) => datCheDoGiaoDien(ThemeMode.system)),
    ]));
  }
}

class _LogoNut extends CustomPainter {
  _LogoNut(this.toi);
  final bool toi;
  @override
  void paint(Canvas c, Size s) {
    final k = s.width / 100, net = 6 * k;
    final but = Paint()..style = PaintingStyle.stroke..strokeWidth = net..strokeCap = StrokeCap.round;
    c.drawCircle(Offset(30 * k, s.height / 2), 10 * k, but..color = toi ? const Color(0xFFDFE6FF) : MauRelic.listen);
    c.drawLine(Offset(45 * k, s.height / 2), Offset(55 * k, s.height / 2), Paint()..strokeWidth = 5 * k..strokeCap = StrokeCap.round..color = toi ? const Color(0x998B929C) : MauRelic.trangThai);
    c.drawCircle(Offset(70 * k, s.height / 2), 10 * k, but..color = toi ? const Color(0xFF8B929C) : MauRelic.action);
  }
  @override
  bool shouldRepaint(_LogoNut old) => old.toi != toi;
}

final nangCao = ValueNotifier<bool>(false);

final _soTien = RegExp(r'(\d[\d.,]*\s*(k|nghìn|ngàn|tr|triệu|tỷ|đ|đồng|vnđ|vnd|usd)(?![\p{L}\d]))|([$₫]\s*\d)|(\d\s*[$₫])', caseSensitive: false, unicode: true);
bool coSoTien(String chu) => _soTien.hasMatch(chu);

class DongSoTien extends StatelessWidget {
  const DongSoTien({super.key});
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.only(top: 4),
      child: Text('Số do Relic nghe, đối chiếu trước khi chuyển tiền.', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 12)));
}

class LoiTai extends StatelessWidget {
  const LoiTai({super.key, required this.chu, required this.thuLai});
  final String chu;
  final VoidCallback thuLai;
  @override
  Widget build(BuildContext context) => Center(child: Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text(chu, textAlign: TextAlign.center),
        const SizedBox(height: 12),
        FilledButton(onPressed: thuLai, style: FilledButton.styleFrom(minimumSize: const Size(160, 48)), child: const Text('Thử lại')),
      ])));
}

class DongDuLieuCu extends StatelessWidget {
  const DongDuLieuCu({super.key, required this.thuLai});
  final VoidCallback thuLai;
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(12, 4, 4, 4),
      decoration: BoxDecoration(border: Border.all(color: cs.outline), borderRadius: BorderRadius.circular(ChuanBoGoc.vua)),
      child: Row(children: [
        Expanded(child: Text('Chưa tải được dữ liệu mới, đang hiện bản lần trước.', style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13))),
        TextButton(onPressed: thuLai, child: const Text('Thử lại')),
      ]),
    );
  }
}

class ChipNut extends StatelessWidget {
  const ChipNut({super.key, required this.chu, required this.onPressed, this.vien = false});
  final String chu;
  final VoidCallback? onPressed;
  final bool vien;
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Semantics(button: true, enabled: onPressed != null, label: tr(chu), excludeSemantics: true, onTap: onPressed,
        child: ActionChip(label: Text(chu), onPressed: onPressed,
            backgroundColor: vien ? cs.surfaceContainerHighest : null, side: vien ? BorderSide(color: cs.outline) : null,
            shape: vien ? RoundedRectangleBorder(borderRadius: BorderRadius.circular(99)) : null));
  }
}
