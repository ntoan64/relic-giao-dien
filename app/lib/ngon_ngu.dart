import 'package:flutter/material.dart' as m;
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'dich_du_lieu.dart';

final ngonNgu = ValueNotifier<String>('vi');
const _kho = FlutterSecureStorage();

Future<void> napNgonNgu() async {
  final v = await _kho.read(key: 'relic_ngon_ngu').catchError((_) => null);
  ngonNgu.value = v == 'en' || v == 'vi' ? v! : (PlatformDispatcher.instance.locale.languageCode == 'vi' ? 'vi' : 'en');
}

void datNgonNgu(String v) { ngonNgu.value = v; _kho.write(key: 'relic_ngon_ngu', value: v); }

bool get laAnh => ngonNgu.value == 'en';
String nn(String vi, String en) => laAnh ? en : vi;

final _cho = RegExp(r'\{\}');
final _coViet = RegExp('[ạảấầậắằặếềệịọốồộớờợụứừựỳđĐăâêôơưáàéèíìóòúùýãõ]');
final _mau = [
  for (final e in dichEn.entries)
    if (e.key.contains('{}'))
      (RegExp('^${e.key.split('{}').map(RegExp.escape).join(r'([\s\S]*?)')}\$'), e.value, e.key.replaceAll('{}', '').trim().length < 12),
];

final _ghep = RegExp(' · |  | → |, |\n');

String tr(String s) => laAnh && s.trim().isNotEmpty ? _dich(s, 0) : s;

String _dich(String s, int sau) {
  final d = dichEn[s] ?? dichEn[s.trim()];
  if (d != null) return d;
  if (sau > 3) return s;
  for (final (re, en, ngan) in _mau) {
    final k = re.firstMatch(s);
    if (k == null) continue;
    if (ngan && [for (var g = 1; g <= k.groupCount; g++) k.group(g) ?? ''].any((x) => _coViet.hasMatch(x) && _dich(x, 9) == x)) continue;
    var i = 0;
    return en.replaceAllMapped(_cho, (_) => _dich(k.group(++i) ?? '', sau + 1));
  }
  if (!_ghep.hasMatch(s)) return s;
  final b = StringBuffer();
  var dau = 0;
  for (final g in _ghep.allMatches(s)) { b..write(_dich(s.substring(dau, g.start), sau + 1))..write(g.group(0)); dau = g.end; }
  b.write(_dich(s.substring(dau), sau + 1));
  return b.toString();
}

String? _trN(String? s) => s == null ? null : tr(s);

class Text extends m.Text {
  const Text(super.data, {super.key, super.style, super.strutStyle, super.textAlign, super.textDirection, super.locale, super.softWrap, super.overflow, super.textScaler, super.maxLines, super.semanticsLabel, super.textWidthBasis, super.textHeightBehavior, super.selectionColor});
  const Text.rich(super.textSpan, {super.key, super.style, super.strutStyle, super.textAlign, super.textDirection, super.locale, super.softWrap, super.overflow, super.textScaler, super.maxLines, super.semanticsLabel, super.textWidthBasis, super.textHeightBehavior, super.selectionColor}) : super.rich();
  @override
  String? get data => _trN(super.data);
}

class InputDecoration extends m.InputDecoration {
  const InputDecoration({super.icon, super.label, super.labelText, super.labelStyle, super.helperText, super.hintText, super.hintStyle, super.errorText, super.prefixIcon, super.suffixIcon, super.suffixText, super.prefixText, super.counterText, super.border, super.filled, super.fillColor, super.isDense, super.contentPadding, super.enabledBorder, super.focusedBorder, super.alignLabelWithHint, super.floatingLabelBehavior});
  @override
  String? get labelText => _trN(super.labelText);
  @override
  String? get hintText => _trN(super.hintText);
  @override
  String? get helperText => _trN(super.helperText);
  @override
  String? get errorText => _trN(super.errorText);
  @override
  String? get counterText => super.counterText == null || super.counterText!.isEmpty ? super.counterText : tr(super.counterText!);
}

class NutNgonNgu extends m.StatelessWidget {
  const NutNgonNgu({super.key, this.onDoi});
  final void Function(String)? onDoi;
  @override
  m.Widget build(m.BuildContext context) => m.OutlinedButton.icon(
        onPressed: () { final v = laAnh ? 'vi' : 'en'; datNgonNgu(v); onDoi?.call(v); },
        icon: const m.Icon(m.Icons.language, size: 18),
        label: m.Text(laAnh ? 'Tiếng Việt' : 'English'),
        style: m.OutlinedButton.styleFrom(shape: const m.StadiumBorder(), visualDensity: m.VisualDensity.compact),
      );
}
