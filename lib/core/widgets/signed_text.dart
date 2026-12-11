import 'package:flutter/material.dart';

import 'package:market_pulse/app/theme/app_theme.dart';

/// Numeric text coloured green / red / grey by [sign].
class SignedText extends StatelessWidget {
  const SignedText(
    this.text, {
    super.key,
    required this.sign,
    this.style,
    this.textAlign,
  });

  final String text;
  final int sign;
  final TextStyle? style;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: textAlign,
      maxLines: 1,
      overflow: TextOverflow.fade,
      softWrap: false,
      style: AppText.numeric
          .merge(style)
          .copyWith(color: AppColors.forSign(sign)),
    );
  }
}
