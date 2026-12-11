import 'package:flutter/material.dart';

import 'package:market_pulse/app/di/app_scope.dart';
import 'package:market_pulse/app/theme/app_theme.dart';
import 'package:market_pulse/features/market/domain/entities/quote.dart';
import 'package:market_pulse/features/market/presentation/widgets/quote_tile.dart';
import 'package:market_pulse/features/portfolio/domain/entities/trade_order.dart';
import 'package:market_pulse/features/trading/domain/usecases/place_market_order.dart';
import 'package:market_pulse/features/trading/domain/validation/order_rejection.dart';
import 'package:market_pulse/features/trading/domain/validation/order_validator.dart';
import 'package:market_pulse/features/trading/domain/validation/quantity_parser.dart';
import 'package:market_pulse/features/trading/presentation/screens/order_confirmation_screen.dart';

/// Simulated market order ticket.
///
/// The LTP, projected value and validation all re-evaluate on every tick of
/// the selected symbol, so "insufficient balance" can appear/disappear live.
class OrderTicketScreen extends StatefulWidget {
  const OrderTicketScreen({
    super.key,
    required this.symbol,
    this.initialSide = OrderSide.buy,
  });

  final String symbol;
  final OrderSide initialSide;

  @override
  State<OrderTicketScreen> createState() => _OrderTicketScreenState();
}

class _OrderTicketScreenState extends State<OrderTicketScreen> {
  final TextEditingController _qty = TextEditingController(text: '1');
  late String _symbol = widget.symbol;
  late OrderSide _side = widget.initialSide;
  bool _submitting = false;
  bool _touched = false;
  String? _submitError;
  Listenable? _live;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _live ??= _buildListenable();
  }

  Listenable _buildListenable() {
    final deps = AppScope.of(context);
    return Listenable.merge([
      deps.quotes.listen(_symbol),
      deps.account,
      _qty,
    ]);
  }

  void _selectSymbol(String? symbol) {
    if (symbol == null || symbol == _symbol) return;
    setState(() {
      _symbol = symbol;
      _submitError = null;
      _live = _buildListenable();
    });
  }

  @override
  void dispose() {
    _qty.dispose();
    super.dispose();
  }

  /// Live validation against the price currently displayed.
  OrderRejection? _validate(Quote quote) {
    final parsed = QuantityParser.parse(_qty.text);
    if (parsed.quantity == null) return parsed.error;
    return OrderValidator.validate(
      side: _side,
      quantity: parsed.quantity!,
      ltp: quote.ltp,
      account: AppScope.of(context).account.account,
      symbol: _symbol,
    );
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() {
      _touched = true;
      _submitting = true;
      _submitError = null;
    });
    final outcome = await AppScope.of(context).placeOrder(
      symbol: _symbol,
      side: _side,
      quantityInput: _qty.text,
    );
    if (!mounted) return;
    switch (outcome) {
      case OrderFilled(:final order, :final account):
        await Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(
            builder: (_) => OrderConfirmationScreen(
              order: order,
              balanceAfter: account.balance,
              quantityHeldAfter: account.quantityHeld(order.symbol),
            ),
          ),
        );
      case OrderRejected(:final reason):
        setState(() {
          _submitting = false;
          _submitError = reason.message;
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final deps = AppScope.of(context);
    final theme = Theme.of(context);
    final sideColor = _side == OrderSide.buy ? AppColors.gain : AppColors.loss;

    return Scaffold(
      appBar: AppBar(title: Text('${_side.label} $_symbol')),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _live!,
          builder: (context, _) {
            final quote = deps.quotes.quoteOf(_symbol);
            final account = deps.account.account;
            final parsed = QuantityParser.parse(_qty.text);
            final rejection = _validate(quote);
            final showError = _touched || _qty.text.isNotEmpty;
            final projected = parsed.quantity == null
                ? null
                : quote.ltp * parsed.quantity!;

            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _StockSelector(
                  value: _symbol,
                  symbols: [for (final s in deps.market.stocks) s.symbol],
                  onChanged: _submitting ? null : _selectSymbol,
                ),
                const SizedBox(height: 12),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.surfaceHigh,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Live LTP',
                            style: theme.textTheme.labelLarge,
                          ),
                        ),
                        QuotePriceColumn(quote: quote),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                SegmentedButton<OrderSide>(
                  segments: const [
                    ButtonSegment(value: OrderSide.buy, label: Text('Buy')),
                    ButtonSegment(value: OrderSide.sell, label: Text('Sell')),
                  ],
                  selected: {_side},
                  onSelectionChanged: _submitting
                      ? null
                      : (s) => setState(() {
                            _side = s.first;
                            _submitError = null;
                          }),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _qty,
                  enabled: !_submitting,
                  keyboardType: const TextInputType.numberWithOptions(
                    signed: true,
                    decimal: true,
                  ),
                  textInputAction: TextInputAction.done,
                  onChanged: (_) => setState(() {
                    _touched = true;
                    _submitError = null;
                  }),
                  decoration: InputDecoration(
                    labelText: 'Quantity (shares)',
                    border: const OutlineInputBorder(),
                    errorText: showError ? rejection?.message : null,
                    helperText: _side == OrderSide.sell
                        ? 'You hold ${account.quantityHeld(_symbol)} shares'
                        : null,
                  ),
                ),
                const SizedBox(height: 16),
                _InfoRow(
                  label: 'Order value (qty × LTP)',
                  value: projected?.format() ?? '—',
                  emphasize: true,
                ),
                _InfoRow(
                  label: 'Available balance',
                  value: account.balance.format(),
                ),
                if (_side == OrderSide.buy && projected != null)
                  _InfoRow(
                    label: 'Balance after order',
                    value: (account.balance - projected).format(),
                    isNegative: (account.balance - projected).isNegative,
                  ),
                const SizedBox(height: 8),
                Text(
                  'Market order — executes at the LTP at the moment you '
                  'submit. The final price may differ from the one shown.',
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: theme.colorScheme.outline),
                ),
                if (_submitError != null) ...[
                  const SizedBox(height: 12),
                  _ErrorBanner(message: _submitError!),
                ],
                const SizedBox(height: 20),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: sideColor,
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(52),
                  ),
                  onPressed: rejection == null && !_submitting ? _submit : null,
                  child: _submitting
                      ? const SizedBox.square(
                          dimension: 22,
                          child: CircularProgressIndicator(strokeWidth: 2.5),
                        )
                      : Text('${_side.label.toUpperCase()} $_symbol'),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _StockSelector extends StatelessWidget {
  const _StockSelector({
    required this.value,
    required this.symbols,
    required this.onChanged,
  });

  final String value;
  final List<String> symbols;
  final ValueChanged<String?>? onChanged;

  @override
  Widget build(BuildContext context) {
    final market = AppScope.of(context).market;
    return InputDecorator(
      decoration: const InputDecoration(
        labelText: 'Stock',
        border: OutlineInputBorder(),
        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          onChanged: onChanged,
          items: [
            for (final s in symbols)
              DropdownMenuItem(
                value: s,
                child: Text('$s · ${market.stockFor(s).name}'),
              ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
    this.emphasize = false,
    this.isNegative = false,
  });

  final String label;
  final String value;
  final bool emphasize;
  final bool isNegative;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final base = emphasize ? theme.textTheme.titleMedium : theme.textTheme.bodyMedium;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: theme.colorScheme.outline),
            ),
          ),
          Text(
            value,
            style: AppText.numeric.merge(base).copyWith(
                  color: isNegative ? AppColors.loss : null,
                  fontWeight: emphasize ? FontWeight.w700 : null,
                ),
          ),
        ],
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.loss.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.loss.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: AppColors.loss),
          const SizedBox(width: 8),
          Expanded(child: Text(message)),
        ],
      ),
    );
  }
}

