import 'package:flutter/widgets.dart';
import 'package:google_sign_in_web/web_only.dart' as web;

Widget nutGoogleWeb({bool toi = false, double rong = 400}) => SizedBox(height: 44, child: web.renderButton(configuration: web.GSIButtonConfiguration(
    theme: toi ? web.GSIButtonTheme.filledBlack : web.GSIButtonTheme.outline, size: web.GSIButtonSize.large, text: web.GSIButtonText.continueWith,
    shape: web.GSIButtonShape.pill, minimumWidth: rong.clamp(200, 400).toDouble(), locale: 'vi')));
