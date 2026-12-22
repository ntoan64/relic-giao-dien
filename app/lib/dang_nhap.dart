import 'package:url_launcher/url_launcher.dart';
import 'dart:ui';
import 'package:flutter/foundation.dart';
import 'dart:async';
import 'package:flutter/material.dart' hide Text, InputDecoration;
import 'ngon_ngu.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'api.dart';
import 'giao_dien.dart';
import 'khung.dart';
import 'chuan_giao_dien.dart';
import 'cach_vao.dart';
import 'nut_google.dart' if (dart.library.js_interop) 'nut_google_web.dart';

bool get laWeb => kIsWeb || DangNhap.thuWeb;

class DangNhap extends StatefulWidget {
  static bool thuWeb = false, thuApple = false;
  const DangNhap({super.key, this.themMay = false, this.maMay = '', this.quayLai = false});
  final bool themMay, quayLai;
  final String maMay;
  @override
  State<DangNhap> createState() => _DangNhapState();
}

class _DangNhapState extends State<DangNhap> {
  final _email = TextEditingController(), _mk = TextEditingController(), _mkLai = TextEditingController();
  late final _may = TextEditingController(text: widget.maMay);
  bool _dangGui = false, _hienMk = false, _dongY = false;
  late bool _coMa = widget.maMay.isNotEmpty;
  late int _man = widget.themMay ? 3 : 1;
  String _duong = 'email', _emailMoi = '';
  String? _tokenGoogle, _loi;
  Widget? _nutGG;
  bool _nutGGToi = false;
  double _nutGGRong = 0;
  final Map<String, String> _loiO = {};
  bool _googleWeb = false, _coApple = DangNhap.thuApple;
  String? _veApple;
  ChoApple? _choApple;
  StreamSubscription? _ggSub;

  bool get _them => widget.themMay;

  @override
  void initState() {
    super.initState();
    if (_them) _duong = 'them';
    if (!DangNhap.thuApple && !_them) ApiRelic.i.appleId().then((id) { if (mounted) setState(() => _coApple = id != null); });
    if (DangNhap.thuWeb) { _googleWeb = true; return; }
    if (!kIsWeb) return;
    ApiRelic.i.batGoogleWeb().then((_) {
      _ggSub = GoogleSignIn.instance.authenticationEvents.listen((e) {
        final token = e is GoogleSignInAuthenticationEventSignIn ? e.user.authentication.idToken : null;
        if (token != null) _vaoGoogle(token);
      }, onError: (_) { if (mounted) setState(() => _loi = 'Chưa vào được bằng Google. Thử lại hoặc dùng email.'); });
      if (mounted) setState(() => _googleWeb = true);
    }, onError: (_) {});
  }

  @override
  void dispose() { _ggSub?.cancel(); _choApple?.huy(); super.dispose(); }

  void _vaoApp() => widget.quayLai ? Navigator.of(context).pop(ApiRelic.i.daVao && !ApiRelic.i.xemThu) : Navigator.of(context).pushReplacement(PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 420),
        pageBuilder: (_, _, _) => const KhungRelic(),
        transitionsBuilder: (_, a, _, con) => FadeTransition(opacity: a, child: con),
      ));

  void _veMan(int man) => setState(() { _man = man; _loi = null; _loiO.clear(); });

  Future<void> _hoiThemThe(String ma) async {
    final co = await moHop<bool>(context: context, builder: (c) => AlertDialog(
      title: const Text('Thêm thẻ này vào tài khoản?'),
      content: Text(nn('Mã $ma sẽ được gắn vào tài khoản bạn vừa đăng nhập.', 'Code $ma will be added to the account you just signed in to.')),
      actions: [TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Không')), FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Thêm thẻ'))]));
    if (co == true) { try { await ApiRelic.i.kichHoatMay(ma); } on LoiRelic catch (_) {} }
    _may.clear();
    if (mounted) _vaoApp();
  }

  void _ketQua(Map d) {
    if (!mounted) return;
    if (d['ma'] is String) {
      final ma = _may.text.trim();
      if (_man != 3 && !_them && ma.isNotEmpty) { _hoiThemThe(ma); return; }
      return _vaoApp();
    }
    if (d['can_ma_may'] == true && _man != 3) {
      setState(() { _emailMoi = '${d['email'] ?? _email.text.trim()}'; _dongY = false; _man = 3; _loi = null; _loiO.clear(); });
      return;
    }
    final o = {'email': 'email', 'mk': 'mk', 'ma': 'may', 'dong_y': 'dong_y'}[d['o']];
    setState(() { _loiO.clear(); if (o != null) { _loiO[o] = '${d['loi']}'; _loi = null; } else { _loi = '${d['loi'] ?? 'Relic đang bận. Thử lại sau ít phút.'}'; } });
  }

  Future<void> _gui(Future<Map> Function() viec) async {
    FocusScope.of(context).unfocus();
    setState(() { _dangGui = true; _loi = null; });
    try {
      _ketQua(await viec());
    } on LoiRelic catch (e) {
      if (mounted) setState(() => _loi = e.chu);
    } finally {
      if (mounted) setState(() => _dangGui = false);
    }
  }

  void _vaoGoogle(String token) { _tokenGoogle = token; _duong = 'google'; _gui(() => ApiRelic.i.vaoGoogleTho(token)); }

  Future<void> _bamGoogle() async {
    setState(() { _dangGui = true; _loi = null; });
    try {
      final token = await ApiRelic.i.layTokenGoogle();
      if (mounted) setState(() => _dangGui = false);
      _vaoGoogle(token);
    } on LoiRelic catch (e) {
      if (mounted) setState(() { _loi = e.chu; _dangGui = false; });
    }
  }

  Future<void> _bamApple() async {
    final cho = _choApple = ChoApple();
    setState(() { _dangGui = true; _loi = null; });
    try {
      final d = await cho.chay();
      if (!mounted || cho != _choApple) return;
      if (d == null) { setState(() => _loi = 'Hết thời gian chờ Apple. Bấm lại để thử.'); return; }
      if (d['can_ma_may'] == true) { _veApple = '${d['ve']}'; _duong = 'apple'; if (d['email'] == null) d['email'] = tr('Email ẩn qua Apple'); }
      _ketQua(d);
    } on LoiRelic catch (e) {
      if (mounted) setState(() => _loi = e.chu);
    } finally {
      if (mounted && cho == _choApple) setState(() { _dangGui = false; _choApple = null; });
    }
  }

  void _huyApple() { _choApple?.huy(); setState(() { _choApple = null; _dangGui = false; }); }

  void _guiEmail() {
    final email = _email.text.trim();
    final loi = <String, String>{
      if (email.isEmpty) 'email': 'Điền email.' else if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) 'email': 'Email chưa đúng, ví dụ ten@email.com.',
      if (_mk.text.isEmpty) 'mk': 'Điền mật khẩu.',
    };
    setState(() { _loiO..clear()..addAll(loi); _loi = null; });
    if (loi.isNotEmpty) return;
    _duong = 'email';
    _gui(() => ApiRelic.i.vao(email, _mk.text));
  }

  Future<void> _guiMa() async {
    final ma = _may.text.trim();
    final loi = <String, String>{
      if (ma.isEmpty) 'may': 'Nhập mã in trong hộp.',
      if (!_them && _duong == 'email' && _mkLai.text != _mk.text) 'mk_lai': 'Hai mật khẩu chưa giống nhau. Bạn nhập lại nha.',
      if (!_them && ma.isNotEmpty && !_dongY) 'dong_y': 'Tích ô đồng ý để tiếp tục.',
    };
    setState(() { _loiO..clear()..addAll(loi); _loi = null; });
    if (loi.isNotEmpty) return;
    if (_them) {
      setState(() => _dangGui = true);
      try {
        final d = await ApiRelic.i.kichHoatMay(ma);
        if (!mounted) return;
        Navigator.of(context).pop(d['da_dung'] == true ? 'Đã thêm máy. Mã này đã tặng Pro trước đó nên không cộng thêm.' : 'Đã thêm máy vào tài khoản.');
      } on LoiRelic catch (e) {
        if (mounted) setState(() { _loiO['may'] = e.chu; _dangGui = false; });
      }
      return;
    }
    _gui(() => _duong == 'google' && _tokenGoogle != null
        ? ApiRelic.i.vaoGoogleTho(_tokenGoogle!, maMay: ma, dongY: true)
        : _duong == 'apple' && _veApple != null ? ApiRelic.i.vaoAppleVe(_veApple!, maMay: ma, dongY: true)
        : ApiRelic.i.vao(_email.text.trim(), _mk.text, maMay: ma, dongY: true, matKhauLai: _mkLai.text));
  }

  void _huyMa() {
    if (_them) { Navigator.of(context).pop(); return; }
    _tokenGoogle = null; _veApple = null; _duong = 'email';
    try { GoogleSignIn.instance.signOut(); } catch (_) {}
    _veMan(1);
  }

  Widget _chuDongY(String dau, Color mau, double co) {
    final kieu = TextStyle(color: mau, fontSize: co, height: 1.45);
    Widget lk(String chu, String duong) => GestureDetector(
        onTap: () => launchUrl(Uri.parse('$diaChiRelic$duong'), mode: LaunchMode.externalApplication),
        child: Text(chu, style: kieu.copyWith(decoration: TextDecoration.underline, color: Theme.of(context).colorScheme.onSurface)));
    return Text.rich(TextSpan(style: kieu, children: [
      TextSpan(text: dau),
      WidgetSpan(alignment: PlaceholderAlignment.baseline, baseline: TextBaseline.alphabetic, child: lk(nn('Điều khoản', 'Terms'), '/dieu-khoan')),
      TextSpan(text: nn(' và ', ' and ')),
      WidgetSpan(alignment: PlaceholderAlignment.baseline, baseline: TextBaseline.alphabetic, child: lk(nn('Chính sách bảo vệ dữ liệu', 'Privacy Policy'), '/chinh-sach-bao-mat')),
      TextSpan(text: nn(' của Relic.', '.')),
    ]));
  }

  Future<void> _quenMk() async {
    final o = TextEditingController(text: _email.text.trim());
    final gui = await moHop<bool>(context: context, builder: (c) => AlertDialog(
      title: const Text('Đặt lại mật khẩu'),
      content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Nhập email tài khoản. Relic gửi liên kết đặt mật khẩu mới, hết hạn sau 1 giờ.'),
        const SizedBox(height: 14),
        const Text('Email tài khoản', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
        const SizedBox(height: 6),
        TextField(controller: o, keyboardType: TextInputType.emailAddress, autofocus: true, decoration: const InputDecoration(hintText: 'ten@email.com')),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Huỷ')),
        FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Gửi liên kết')),
      ],
    ));
    if (gui != true || !o.text.contains('@') || !mounted) return;
    final tb = ScaffoldMessenger.of(context);
    try {
      await ApiRelic.i.quenMatKhau(o.text);
      tb.showSnackBar(const SnackBar(content: Text('Nếu email có tài khoản Relic, link đã được gửi. Xem cả mục Spam.')));
    } on LoiRelic catch (e) {
      tb.showSnackBar(SnackBar(content: Text(e.chu)));
    }
  }

  Widget _o(String nhan, TextEditingController c, {String? goiY, bool an = false, Widget? duoi, TextInputType? kieu, Iterable<String>? tuDien, VoidCallback? xong, String? khoa, TextCapitalization hoa = TextCapitalization.none}) =>
      Padding(padding: const EdgeInsets.only(bottom: 14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(nhan, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
        const SizedBox(height: 6),
        TextField(controller: c, obscureText: an, keyboardType: kieu, autofillHints: tuDien, textCapitalization: hoa,
            textInputAction: xong == null ? TextInputAction.next : TextInputAction.done, onSubmitted: xong == null ? null : (_) => xong(),
            onChanged: khoa == null ? null : (_) { if (_loiO.containsKey(khoa)) setState(() => _loiO.remove(khoa)); },
            decoration: InputDecoration(hintText: goiY, suffixIcon: duoi, errorText: khoa == null || _loiO[khoa] == null ? null : tr(_loiO[khoa]!))),
      ]));

  Widget _nutChinh(String chu, VoidCallback onBam) => FilledButton(
        onPressed: _dangGui ? null : onBam,
        style: FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.onSurface, foregroundColor: Theme.of(context).colorScheme.surface,
            minimumSize: const Size.fromHeight(56), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
        child: AnimatedSwitcher(duration: const Duration(milliseconds: 200),
            child: _dangGui ? const _ChoNhip(key: ValueKey('cho')) : Row(key: ValueKey(chu), mainAxisSize: MainAxisSize.min, children: [
              const LogoRelic(rong: 30), const SizedBox(width: 10),
              Flexible(child: Text(chu, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600))),
            ])),
      );

  Widget _chuLoi() => _loi == null ? const SizedBox.shrink() : Padding(padding: const EdgeInsets.only(bottom: 12),
      child: Text(_loi!, style: TextStyle(color: Theme.of(context).colorScheme.error, fontSize: 14)));

  List<Widget> _manV1(Color mo) => [
        const SizedBox(height: 4),
        const Text('Vào Relic', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600, letterSpacing: -.4)),
        const SizedBox(height: 4),
        Text('Đăng nhập, hoặc tạo tài khoản bằng mã in trong hộp thẻ.', style: TextStyle(color: mo, fontSize: 14, height: 1.4)),
        const SizedBox(height: 18),
        Row(children: [
          if (_coApple) ...[Expanded(child: NutApple(onPressed: _dangGui ? null : _bamApple)), const SizedBox(width: 10)],
          Expanded(child: Semantics(button: true, label: tr('Tiếp tục với Google'), excludeSemantics: _coApple, child: Stack(children: [
            OutlinedButton(
              key: const ValueKey('nut-google'),
              onPressed: _dangGui ? null : laWeb ? () {} : _bamGoogle,
              style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(54), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
              child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                const LogoGoogle(), const SizedBox(width: 10),
                Flexible(child: Text(_coApple ? 'Google' : 'Tiếp tục với Google', overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600))),
              ]),
            ),
            if (laWeb && _googleWeb) Positioned.fill(child: IgnorePointer(ignoring: _dangGui, child: LayoutBuilder(builder: (_, kt) {
              final toi = Theme.of(context).brightness == Brightness.dark;
              if (_nutGG == null || _nutGGToi != toi || (_nutGGRong - kt.maxWidth).abs() > 24) { _nutGG = nutGoogleWeb(toi: toi, rong: kt.maxWidth); _nutGGToi = toi; _nutGGRong = kt.maxWidth; }
              return _nutGG!;
            }))),
          ]))),
        ]),
        if (_choApple != null) Padding(padding: const EdgeInsets.only(top: 10), child: Row(children: [
          Expanded(child: Text('Đang chờ Apple. Xong ở trình duyệt thì quay lại đây.', style: TextStyle(color: mo, fontSize: 13))),
          TextButton(onPressed: _huyApple, child: const Text('Huỷ')),
        ])),
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: _dangGui ? null : () => _veMan(2),
          style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(54), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
          child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(Icons.mail_outline, size: 21), SizedBox(width: 10),
            Flexible(child: Text('Tiếp tục với email', overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600))),
          ]),
        ),
        const SizedBox(height: 12),
        if (!_coMa) OutlinedButton(
          onPressed: _dangGui ? null : () => setState(() => _coMa = true),
          style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(54), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
          child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(Icons.inventory_2_outlined, size: 21), SizedBox(width: 10),
            Flexible(child: Text('Tôi có mã trong hộp', overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600))),
          ]),
        ) else ...[
          const Text('Mã in trong hộp', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
          const SizedBox(height: 6),
          TextField(controller: _may, autofocus: true, textCapitalization: TextCapitalization.characters, autocorrect: false,
              onChanged: (_) => setState(() {}), decoration: const InputDecoration(hintText: 'RELIC-XXXX-XXXX')),
          const SizedBox(height: 6),
          Text(RegExp(r'^relic[-\s]?[a-z0-9]{4}[-\s]?[a-z0-9]{4}$', caseSensitive: false).hasMatch(_may.text.trim())
              ? 'Đã nhận mã. Giờ chọn Google hoặc email ở trên.' : 'Nhập mã rồi chọn Google hoặc email ở trên để tạo tài khoản.', style: TextStyle(color: mo, fontSize: 13)),
        ],
        if (_loi != null) Padding(padding: const EdgeInsets.only(top: 12), child: Text(_loi!, style: TextStyle(color: Theme.of(context).colorScheme.error, fontSize: 14))),
        const SizedBox(height: 12),
        TextButton(
          onPressed: _dangGui ? null : _vaoApp,
          child: Text('Xem thử, chưa cần tài khoản', style: TextStyle(color: mo)),
        ),
      ];

  List<Widget> _manV2(Color mo) => [
        Align(alignment: Alignment.centerLeft, child: TextButton.icon(
          onPressed: _dangGui ? null : () => _veMan(1),
          icon: const Icon(Icons.arrow_back, size: 18), label: const Text('Cách khác'),
          style: TextButton.styleFrom(padding: EdgeInsets.zero, foregroundColor: mo),
        )),
        const SizedBox(height: 8),
        const Text('Email và mật khẩu', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600)),
        const SizedBox(height: 4),
        Text('Chưa có tài khoản thì Relic tạo luôn với email này.', style: TextStyle(color: mo, fontSize: 14)),
        const SizedBox(height: 22),
        _o('Email', _email, goiY: 'ten@email.com', kieu: TextInputType.emailAddress, tuDien: const [AutofillHints.email], khoa: 'email'),
        _o('Mật khẩu', _mk, goiY: 'Ít nhất 8 ký tự', an: !_hienMk, khoa: 'mk', tuDien: const [AutofillHints.password], xong: _guiEmail,
            duoi: TextButton(onPressed: () => setState(() => _hienMk = !_hienMk), child: Text(_hienMk ? 'Ẩn' : 'Hiện'))),
        _chuLoi(),
        _nutChinh('Tiếp tục', _guiEmail),
        Align(child: TextButton(onPressed: _dangGui ? null : _quenMk, child: Text('Quên mật khẩu?', style: TextStyle(color: mo)))),
      ];

  List<Widget> _manV3(Color mo) => [
        const SizedBox(height: 8),
        Text(_them ? 'Thêm máy Relic' : 'Mã in trong hộp', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w600)),
        const SizedBox(height: 4),
        Text(_them ? 'Nhập mã in trong hộp của thẻ mới.' : 'Mỗi thẻ Relic có một mã, dùng một lần. Kích hoạt là được tặng Pro.', style: TextStyle(color: mo, fontSize: 14)),
        if (!_them) ...[
          const SizedBox(height: 14),
          Text.rich(TextSpan(children: [TextSpan(text: nn('Tài khoản mới: ', 'New account: ')), TextSpan(text: _emailMoi, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16))]), style: TextStyle(color: mo, fontSize: 14)),
        ],
        const SizedBox(height: 18),
        _o('Mã thẻ', _may, goiY: 'RELIC-XXXX-XXXX', khoa: 'may', hoa: TextCapitalization.characters, xong: _guiMa),
        if (!_them && _duong == 'email') _o('Nhập lại mật khẩu', _mkLai, an: true, khoa: 'mk_lai', xong: _guiMa),
        if (!_them) CheckboxListTile(
          value: _dongY, onChanged: (v) => setState(() { _dongY = v ?? false; _loiO.remove('dong_y'); }),
          contentPadding: EdgeInsets.zero, controlAffinity: ListTileControlAffinity.leading, dense: true,
          title: _chuDongY(nn('Tôi đồng ý với ', "I agree to Relic's "), mo, 13),
          subtitle: _loiO['dong_y'] == null ? null : Text(_loiO['dong_y']!, style: TextStyle(color: Theme.of(context).colorScheme.error, fontSize: 13)),
        ),
        const SizedBox(height: 6),
        _chuLoi(),
        _nutChinh(_them ? 'Thêm máy' : 'Mở Relic', _guiMa),
        const SizedBox(height: 10),
        OutlinedButton(
          onPressed: _dangGui ? null : _huyMa,
          style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(50), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
          child: Text(_them ? 'Huỷ' : 'Dùng tài khoản khác'),
        ),
        if (!_them) Wrap(alignment: WrapAlignment.center, children: [
          TextButton(onPressed: () => launchUrl(Uri.parse('$diaChiRelic/may-relic'), mode: LaunchMode.externalApplication), child: Text('Chưa có thẻ? Xem máy Relic', style: TextStyle(color: mo))),
          TextButton(onPressed: _dangGui ? null : _vaoApp, child: Text('Xem thử', style: TextStyle(color: mo))),
        ]),
      ];

  @override
  Widget build(BuildContext context) {
    final mo = Theme.of(context).colorScheme.onSurfaceVariant;
    final cs = Theme.of(context).colorScheme, cao = MediaQuery.sizeOf(context).height;
    return Scaffold(
      backgroundColor: cs.surface,
      body: _bocRong(context, Stack(children: [
        const Positioned.fill(child: _NenDau()),
        Positioned.fill(child: LayoutBuilder(builder: (_, kt) => SingleChildScrollView(
          child: ConstrainedBox(constraints: BoxConstraints(minHeight: kt.maxHeight), child: IntrinsicHeight(child: Column(children: [
            Expanded(child: ConstrainedBox(constraints: BoxConstraints(minHeight: cao * .26), child: const _DauTrang())),
            Material(
              color: cs.surface,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
              child: Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
              child: Align(alignment: Alignment.topCenter, child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: SafeArea(top: false, child: AutofillGroup(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  ...switch (_man) { 2 => _manV2(mo), 3 => _manV3(mo), _ => _manV1(mo) },
                  const SizedBox(height: 10),
                  if (!_them) Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    for (final (ten, duong) in const [('Chính sách bảo mật', '/chinh-sach-bao-mat'), ('Điều khoản dịch vụ', '/dieu-khoan')])
                      Flexible(child: TextButton(onPressed: () => launchUrl(Uri.parse('$diaChiRelic$duong'), mode: LaunchMode.externalApplication),
                          child: Text(ten, overflow: TextOverflow.ellipsis, style: TextStyle(color: mo, fontSize: 13)))),
                  ]),
                  ]),
                )),
              )),
            )),
          ]))),
        ))),
        Positioned(top: 0, right: 0, child: SafeArea(child: Padding(padding: const EdgeInsets.fromLTRB(0, 8, 12, 0),
            child: const NutNgonNgu()))),
        if (_dangGui && !_them) const Positioned.fill(child: _ManCho()),
      ])),
    );
  }

  Widget _bocRong(BuildContext context, Widget con) => MediaQuery.sizeOf(context).width < 900 ? con
      : Row(children: [const Expanded(child: _BenVao()), SizedBox(width: 520, child: con)]);
}

class _NenDau extends StatelessWidget {
  const _NenDau();
  @override
  Widget build(BuildContext context) {
    final nen = Theme.of(context).colorScheme.surface, dam = Theme.of(context).brightness == Brightness.dark ? .12 : .10;
    return DecoratedBox(
        decoration: BoxDecoration(color: nen, gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
            colors: [MauRelic.listen.withValues(alpha: dam), nen, MauRelic.action.withValues(alpha: dam)])),
      );
  }
}

class _DauTrang extends StatelessWidget {
  const _DauTrang();
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return SafeArea(bottom: false, child: Padding(padding: const EdgeInsets.fromLTRB(24, 48, 24, 36),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        const LogoTho(rong: 140),
        const SizedBox(height: 14),
        ChuRelic(co: 30, mau: cs.onSurface),
        if (MediaQuery.sizeOf(context).width < 900) ...[
          const SizedBox(height: 10),
          Text(ChuanChu.khauHieu, textAlign: TextAlign.center, style: TextStyle(color: cs.onSurface, fontSize: 20, fontWeight: FontWeight.w600, letterSpacing: -.3)),
        ],
        const SizedBox(height: 4),
        Text(ChuanChu.moTa, textAlign: TextAlign.center, style: TextStyle(color: cs.onSurfaceVariant, fontSize: 15)),
      ])));
  }
}

class _ManCho extends StatelessWidget {
  const _ManCho();
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ClipRect(child: BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
      child: ColoredBox(color: cs.surface.withValues(alpha: .7), child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
        const LogoTho(rong: 120),
        const SizedBox(height: 22),
        const Text('Đang mở Relic…', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        Text('Relic đang mở sổ việc của bạn', style: TextStyle(color: cs.onSurfaceVariant, fontSize: 14)),
      ]))),
    ));
  }
}

class _ChoNhip extends StatefulWidget {
  const _ChoNhip({super.key});
  @override
  State<_ChoNhip> createState() => _ChoNhipState();
}

class _ChoNhipState extends State<_ChoNhip> with SingleTickerProviderStateMixin {
  late final _n = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..repeat(reverse: true);
  @override
  void dispose() { _n.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) =>
      FadeTransition(opacity: Tween(begin: .45, end: 1.0).animate(_n), child: const LogoRelic(rong: 44));
}


class LogoGoogle extends StatelessWidget {
  const LogoGoogle({super.key, this.co = 20});
  final double co;
  @override
  Widget build(BuildContext context) => CustomPaint(size: Size.square(co), painter: _VeGoogle());
}

class _VeGoogle extends CustomPainter {
  @override
  void paint(Canvas c, Size s) {
    final r = s.width / 2, tam = Offset(r, r), net = s.width * .2, rr = r - net / 2;
    final hinh = Rect.fromCircle(center: tam, radius: rr);
    Paint but(int mau) => Paint()..color = Color(mau)..style = PaintingStyle.stroke..strokeWidth = net;
    const d = 3.14159265 / 180;
    c.drawArc(hinh, -40 * d, -95 * d, false, but(0xFFEA4335));
    c.drawArc(hinh, -135 * d, -90 * d, false, but(0xFFFBBC05));
    c.drawArc(hinh, 135 * d, -90 * d, false, but(0xFF34A853));
    c.drawArc(hinh, 45 * d, -45 * d, false, but(0xFF4285F4));
    c.drawRect(Rect.fromLTRB(r, r - net / 2, s.width - net * .05, r + net / 2), Paint()..color = const Color(0xFF4285F4));
  }

  @override
  bool shouldRepaint(_VeGoogle cu) => false;
}

class _BenVao extends StatelessWidget {
  const _BenVao();
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme, mo = cs.onSurfaceVariant;
    Widget dong(Color mau, String tieu, String chu) => Padding(padding: const EdgeInsets.only(bottom: 16), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(width: 8, height: 8, margin: const EdgeInsets.only(top: 7, right: 14), decoration: BoxDecoration(color: mau, shape: BoxShape.circle)),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(tieu, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: cs.onSurface)),
        Text(chu, style: TextStyle(fontSize: 14, color: mo, height: 1.5)),
      ])),
    ]));
    return ColoredBox(color: cs.surface, child: Center(child: SingleChildScrollView(padding: const EdgeInsets.all(48), child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 440),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [Flexible(child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: ChuRelic(co: 72, mau: cs.onSurface))), const SizedBox(width: 16), const LogoRelic(rong: 78)]),
        const SizedBox(height: 18),
        Text(ChuanChu.khauHieu, style: TextStyle(fontSize: 28, height: 1.25, fontWeight: FontWeight.w500, letterSpacing: -.5, color: cs.onSurface)),
        const SizedBox(height: 12),
        Text('Relic chép lời, tóm tắt và gom việc cần làm từ mỗi lần bạn ghi âm.', style: TextStyle(fontSize: 16, color: mo, height: 1.6)),
        const SizedBox(height: 28),
        dong(MauRelic.listen, 'Record', 'Chép lời tiếng Việt, tách người nói.'),
        dong(MauRelic.action, 'Action', 'Việc, lịch hẹn, người cần nhắc, có câu gốc kèm theo.'),
        const SizedBox(height: 20),
        const Divider(height: 1),
        const SizedBox(height: 8),
        const _BaoVe(),
      ]),
    ))));
  }
}

class _BaoVe extends StatefulWidget {
  const _BaoVe();
  @override
  State<_BaoVe> createState() => _BaoVeState();
}

class _BaoVeState extends State<_BaoVe> {
  bool _mo = false;
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme, mo = cs.onSurfaceVariant;
    Widget dong(String chu) => Padding(padding: const EdgeInsets.only(bottom: 8), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Padding(padding: EdgeInsets.only(top: 2), child: Icon(Icons.check, size: 15, color: MauRelic.trangThai)), const SizedBox(width: 9),
      Expanded(child: Text(chu, style: TextStyle(fontSize: 13, color: mo, height: 1.5))),
    ]));
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      TextButton.icon(
        onPressed: () => setState(() => _mo = !_mo),
        iconAlignment: IconAlignment.end,
        icon: AnimatedRotation(turns: _mo ? .5 : 0, duration: const Duration(milliseconds: 200), child: const Icon(Icons.expand_more, size: 18)),
        label: const Text('Relic bảo vệ dữ liệu của bạn thế nào', style: TextStyle(fontSize: 14)),
        style: TextButton.styleFrom(padding: EdgeInsets.zero, foregroundColor: _mo ? cs.onSurface : mo),
      ),
      AnimatedSize(duration: const Duration(milliseconds: 220), curve: Curves.easeOut, alignment: Alignment.topLeft, child: !_mo ? const SizedBox(width: double.infinity) : Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          dong('Chỉ chạy qua HTTPS, dữ liệu được mã hoá khi truyền.'),
          dong('Lời chép, biên bản, file âm thanh và ghi nhớ mã hoá AES-256, mỗi tài khoản một khoá riêng.'),
          dong('Mật khẩu băm PBKDF2, Relic không đọc được mật khẩu gốc.'),
          dong('Sai mật khẩu nhiều lần thì tạm khoá. Đổi mật khẩu thì các phiên khác bị thoát.'),
          GestureDetector(
            onTap: () => launchUrl(Uri.parse('$diaChiRelic/chinh-sach-bao-mat#bao-mat'), mode: LaunchMode.externalApplication),
            child: Text('Xem chính sách bảo mật', style: TextStyle(fontSize: 13, color: cs.onSurface, decoration: TextDecoration.underline)),
          ),
        ]),
      )),
    ]);
  }
}
