import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'icon_relic_du_lieu.dart';

final _mauLogo = RegExp('#3B6BFF|#2BD46B|#FF8A1F');

class IconRelic extends StatelessWidget {
  const IconRelic(this.ten, {super.key, this.co = 24, this.mau, this.donSac = false});
  final bool donSac;
  final String ten;
  final double co;
  final Color? mau;

  @override
  Widget build(BuildContext context) {
    final m = mau ?? IconTheme.of(context).color ?? Theme.of(context).colorScheme.onSurface;
    final svg = iconRelicSvg[ten] ?? '<svg viewBox="0 0 96 96"/>';
    return SvgPicture.string(donSac ? svg.replaceAll(_mauLogo, 'currentColor') : svg, width: co, height: co, theme: SvgTheme(currentColor: m));
  }
}
