import 'package:flutter/material.dart';

import 'package:market_pulse/app/theme/app_theme.dart';
import 'package:market_pulse/features/market/domain/entities/quote.dart';

/// Briefly tints its background green (price up) or red (price down)
/// whenever [quote] changes price, then fades out.
class PriceFlash extends StatefulWidget {
  const PriceFlash({
    super.key,
    required this.quote,
    required this.child,
    this.borderRadius = const BorderRadius.all(Radius.circular(6)),
  });

  final Quote quote;
  final Widget child;
  final BorderRadius borderRadius;

  @override
  State<PriceFlash> createState() => _PriceFlashState();
}

class _PriceFlashState extends State<PriceFlash>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 450),
    value: 1, // start "faded out": no flash on first build
  );
  Color _flashColor = Colors.transparent;

  @override
  void didUpdateWidget(PriceFlash oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Never compare prices across different symbols.
    if (oldWidget.quote.symbol != widget.quote.symbol) {
      _controller.value = 1;
      return;
    }
    final delta = widget.quote.ltp.compareTo(oldWidget.quote.ltp);
    if (delta == 0) return;
    _flashColor = delta > 0 ? AppColors.gain : AppColors.loss;
    _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) {
        final alpha = 0.30 * (1 - Curves.easeOut.transform(_controller.value));
        return DecoratedBox(
          decoration: BoxDecoration(
            color: _flashColor.withValues(alpha: alpha),
            borderRadius: widget.borderRadius,
          ),
          child: child,
        );
      },
    );
  }
}
