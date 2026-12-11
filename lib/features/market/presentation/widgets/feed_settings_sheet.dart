import 'package:flutter/material.dart';

import 'package:market_pulse/core/config/feed_config.dart';
import 'package:market_pulse/features/market/domain/repositories/market_repository.dart';

/// Debug panel: change tick rate live, pause/resume the feed, stress test.
class FeedSettingsSheet extends StatefulWidget {
  const FeedSettingsSheet({super.key, required this.market});

  final MarketRepository market;

  static Future<void> show(BuildContext context, MarketRepository market) {
    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (_) => FeedSettingsSheet(market: market),
    );
  }

  @override
  State<FeedSettingsSheet> createState() => _FeedSettingsSheetState();
}

class _FeedSettingsSheetState extends State<FeedSettingsSheet> {
  late double _rate = widget.market.ticksPerSecondPerStock;
  late bool _running = widget.market.isStreaming;

  void _setRate(double value) {
    setState(() => _rate = value);
    widget.market.setTicksPerSecondPerStock(value);
  }

  void _toggle(bool running) {
    setState(() => _running = running);
    if (running) {
      widget.market.start();
    } else {
      widget.market.pause();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final total = _rate * widget.market.stocks.length;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Market feed', style: theme.textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(
              'Mock exchange feed - the only source of prices in the app.',
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: theme.colorScheme.outline),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Streaming'),
              value: _running,
              onChanged: _toggle,
            ),
            Text(
              '${_rate.toStringAsFixed(1)} ticks/s per stock '
              '· ${total.toStringAsFixed(0)} ticks/s overall',
              style: theme.textTheme.bodyMedium,
            ),
            Slider(
              value: _rate,
              min: FeedConfig.minTicksPerSecondPerStock,
              max: FeedConfig.maxTicksPerSecondPerStock,
              divisions: 39,
              label: _rate.toStringAsFixed(1),
              onChanged: _setRate,
            ),
            Wrap(
              spacing: 8,
              children: [
                ActionChip(
                  label: const Text('Calm (1/s)'),
                  onPressed: () => _setRate(1),
                ),
                ActionChip(
                  label: const Text('Normal (2/s)'),
                  onPressed: () => _setRate(2),
                ),
                ActionChip(
                  avatar: const Icon(Icons.bolt, size: 18),
                  label: const Text('Stress (10/s)'),
                  onPressed: () =>
                      _setRate(FeedConfig.stressTicksPerSecondPerStock),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
