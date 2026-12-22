import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' hide Text, InputDecoration;
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:url_launcher/url_launcher.dart';
import 'api.dart';
import 'ngon_ngu.dart';
import 'nhom_ai.dart' show baoNhanh, hoiChac;
import 'nut_google.dart' if (dart.library.js_interop) 'nut_google_web.dart';

const _svgApple = '<svg viewBox="0 0 24 24"><path d="M16.37 1.43c0 1.14-.49 2.27-1.18 3.08-.74.9-1.99 1.57-2.99 1.57-.12 0-.23-.02-.3-.03-.01-.06-.04-.22-.04-.39 0-1.15.57-2.27 1.21-2.98.8-.94 2.14-1.64 3.25-1.68.03.13.05.28.05.43zm4.56 15.71c-.03.07-.46 1.58-1.52 3.12-.94 1.34-1.94 2.71-3.43 2.71-1.52 0-1.9-.88-3.63-.88-1.7 0-2.3.91-3.67.91-1.38 0-2.33-1.26-3.43-2.8-1.29-1.82-2.32-4.63-2.32-7.28 0-4.28 2.8-6.55 5.55-6.55 1.45 0 2.68.95 3.6.95.87 0 2.22-1.01 3.9-1.01.61 0 2.89.06 4.37 2.19-.13.09-2.38 1.37-2.38 4.19 0 3.26 2.85 4.42 2.96 4.45z"/></svg>';

class LogoApple extends StatelessWidget {
  const LogoApple({super.key, required this.mau, this.co = 18});
  final Color mau;
  final double co;
  @override
  Widget build(BuildContext context) => SvgPicture.string(_svgApple, width: co, height: co, colorFilter: ColorFilter.mode(mau, BlendMode.srcIn));
}

class NutApple extends StatelessWidget {
  const NutApple({super.key, required this.onPressed, this.chu = 'Apple'});
  final VoidCallback? onPressed;
  final String chu;
  @override
  Widget build(BuildContext context) {
    final toi = Theme.of(context).brightness == Brightness.dark, nen = toi ? Colors.white : Colors.black, chuMau = toi ? Colors.black : Colors.white;
    return Semantics(button: true, label: tr('Tiếp tục với Apple'), excludeSemantics: true, child: FilledButton(
      key: const ValueKey('nut-apple'),
      onPressed: onPressed,
      style: FilledButton.styleFrom(backgroundColor: nen, foregroundColor: chuMau, disabledBackgroundColor: nen.withValues(alpha: .5), disabledForegroundColor: chuMau,
          minimumSize: const Size.fromHeight(54), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        LogoApple(mau: chuMau), const SizedBox(width: 8),
        Flexible(child: Text(chu, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600))),
      ]),
    ));
  }
}

class ChoApple {
  bool _huy = false;
  void huy() => _huy = true;

  Future<Map?> chay({bool lienKet = false}) async {
    final s = await ApiRelic.i.batDauApple(lienKet: lienKet);
    final phien = s['phien'], url = s['url'];
    if (phien is! String || url is! String) throw LoiRelic('${s['loi'] ?? 'Chưa vào được bằng Apple. Thử lại hoặc dùng cách khác.'}');
    if (!await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication)) throw LoiRelic('Chưa mở được trang Apple. Thử lại hoặc dùng cách khác.');
    final het = DateTime.now().add(const Duration(minutes: 5));
    while (!_huy && DateTime.now().isBefore(het)) {
      await Future.delayed(const Duration(seconds: 2));
      if (_huy) break;
      final d = await ApiRelic.i.choApple(phien).catchError((_) => <String, dynamic>{'cho': true});
      if (d['cho'] != true) return d;
    }
    return null;
  }
}

class CachDangNhap extends StatefulWidget {
  const CachDangNhap({super.key});
  @override
  State<CachDangNhap> createState() => _CachDangNhapState();
}

class _CachDangNhapState extends State<CachDangNhap> {
  Map? _tk;
  bool _coApple = false, _googleWeb = false, _dangGui = false;
  ChoApple? _cho;
  StreamSubscription? _ggSub;

  @override
  void initState() {
    super.initState();
    _tai();
    ApiRelic.i.appleId().then((id) { if (mounted) setState(() => _coApple = id != null); });
    if (kIsWeb) {
      ApiRelic.i.batGoogleWeb().then((_) {
        _ggSub = GoogleSignIn.instance.authenticationEvents.listen((e) {
          final token = e is GoogleSignInAuthenticationEventSignIn ? e.user.authentication.idToken : null;
          if (token != null) _lam(() => ApiRelic.i.ganGoogle(token), 'Đã gắn Google.');
        }, onError: (_) {});
        if (mounted) setState(() => _googleWeb = true);
      }, onError: (_) {});
    }
  }

  @override
  void dispose() { _ggSub?.cancel(); _cho?.huy(); super.dispose(); }

  Future<void> _tai() async {
    final d = await ApiRelic.i.taiKhoan().catchError((_) => <dynamic, dynamic>{});
    if (mounted) setState(() => _tk = d['taiKhoan'] is Map ? d['taiKhoan'] as Map : null);
  }

  bool _co(dynamic v) => v == true || v == 1;

  Future<void> _lam(Future<void> Function() f, String tb) async {
    setState(() => _dangGui = true);
    try { await f(); if (mounted) baoNhanh(context, tr(tb)); } on LoiRelic catch (e) { if (mounted) baoNhanh(context, e.chu); }
    if (mounted) setState(() => _dangGui = false);
    await _tai();
  }

  Future<void> _go(String cach, String ten) async {
    if (!await hoiChac(context, nn('Gỡ $ten khỏi tài khoản?', 'Remove $ten from your account?'), tr('Bạn sẽ không vào bằng cách này được nữa cho tới khi gắn lại.'), tr('Gỡ'))) return;
    await _lam(() => ApiRelic.i.goCachVao(cach), 'Đã gỡ.');
  }

  Future<void> _datMatKhau() async {
    var an = false;
    await _lam(() async { an = await ApiRelic.i.guiLinkMatKhau(); }, 'Đã gửi link đặt mật khẩu tới email của bạn. Link hết hạn sau 1 giờ.');
    if (an && mounted) baoNhanh(context, tr('Đã gửi link đặt mật khẩu qua email ẩn của Apple. Link hết hạn sau 1 giờ.'));
  }

  Future<void> _ganGoogle() => _lam(() async => ApiRelic.i.ganGoogle(await ApiRelic.i.layTokenGoogle()), 'Đã gắn Google.');

  Future<void> _ganApple() async {
    final cho = _cho = ChoApple();
    await _lam(() async {
      final d = await cho.chay(lienKet: true);
      if (d == null) throw LoiRelic('Hết thời gian chờ Apple. Bấm lại để thử.');
      if (d['lien_ket'] != 'apple') throw LoiRelic('${d['loi'] ?? 'Chưa vào được bằng Apple. Thử lại hoặc dùng cách khác.'}');
    }, 'Đã gắn Apple.');
  }

  Widget _nutNho(String chu, VoidCallback? bam) => OutlinedButton(onPressed: _dangGui ? null : bam, style: OutlinedButton.styleFrom(visualDensity: VisualDensity.compact, shape: const StadiumBorder()), child: Text(chu));

  @override
  Widget build(BuildContext context) {
    final tk = _tk;
    if (tk == null) return const SizedBox.shrink();
    final cs = Theme.of(context).colorScheme, mo = TextStyle(color: cs.onSurfaceVariant, fontSize: 13);
    final co = {'email': _co(tk['co_mat_khau']), 'google': _co(tk['co_google']), 'apple': _co(tk['co_apple'])};
    final so = co.values.where((x) => x).length, an = _co(tk['email_an']);
    Widget dong(String k, String ten, String phu, Widget? chua) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(ten, style: const TextStyle(fontSize: 16)),
          Text(phu, style: mo),
        ])),
        const SizedBox(width: 10),
        if (co[k]!) (so > 1 ? _nutNho(tr('Gỡ'), () => _go(k, tr(ten))) : Text(tr('Cách đăng nhập duy nhất'), style: mo)) else ?chua,
      ]),
    );
    final ds = <Widget>[
      dong('email', 'Email và mật khẩu', an ? '${tr('Email ẩn qua Apple')}. ${tr('Thư đặt lại mật khẩu sẽ đi qua địa chỉ chuyển tiếp của Apple.')}' : '${tk['email'] ?? ''}', _nutNho(tr('Đặt mật khẩu'), _datMatKhau)),
      dong('google', 'Google', tr(co['google']! ? 'Đã gắn' : 'Chưa gắn'), kIsWeb
          ? (_googleWeb ? Stack(children: [_nutNho(tr('Gắn'), () {}), Positioned.fill(child: nutGoogleWeb(rong: 200))]) : null)
          : _nutNho(tr('Gắn'), _ganGoogle)),
      if (_coApple || co['apple']!) dong('apple', 'Apple', tr(co['apple']! ? 'Đã gắn' : 'Chưa gắn'), _nutNho(tr('Gắn'), _ganApple)),
    ];
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(padding: const EdgeInsets.fromLTRB(4, 0, 4, 8), child: Text('Cách đăng nhập', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: cs.onSurfaceVariant))),
      Container(
        decoration: BoxDecoration(border: Border.all(color: cs.outline), borderRadius: BorderRadius.circular(16)),
        child: Column(children: [for (final (n, w) in ds.indexed) ...[if (n > 0) Divider(height: 1, indent: 16, color: cs.outline), w]]),
      ),
      const SizedBox(height: 20),
    ]);
  }
}
