import 'dart:async';

import 'package:flutter/material.dart';

import 'package:market_pulse/app/di/app_scope.dart';
import 'package:market_pulse/app/navigation/app_navigator.dart';
import 'package:market_pulse/app/theme/app_theme.dart';
import 'package:market_pulse/app/widgets/wallet_chip.dart';
import 'package:market_pulse/core/widgets/empty_state.dart';
import 'package:market_pulse/features/watchlist/domain/entities/watchlist.dart';
import 'package:market_pulse/features/watchlist/presentation/controllers/watchlist_controller.dart';
import 'package:market_pulse/features/watchlist/presentation/widgets/stock_picker_sheet.dart';
import 'package:market_pulse/features/watchlist/presentation/widgets/watchlist_dialogs.dart';
import 'package:market_pulse/features/watchlist/presentation/widgets/watchlist_row.dart';

enum _MenuAction { create, rename, delete }

class WatchlistScreen extends StatelessWidget {
  const WatchlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context).watchlists;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final selected = controller.selected;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Watchlists'),
            actions: [
              const WalletChip(),
              PopupMenuButton<_MenuAction>(
                onSelected: (a) => _onMenu(context, controller, a),
                itemBuilder: (_) => [
                  const PopupMenuItem(
                    value: _MenuAction.create,
                    child: Text('New watchlist'),
                  ),
                  if (selected != null) ...[
                    const PopupMenuItem(
                      value: _MenuAction.rename,
                      child: Text('Rename'),
                    ),
                    const PopupMenuItem(
                      value: _MenuAction.delete,
                      child: Text('Delete'),
                    ),
                  ],
                ],
              ),
            ],
            bottom: controller.hasWatchlists
                ? PreferredSize(
                    preferredSize: const Size.fromHeight(52),
                    child: _WatchlistTabs(
                      controller: controller,
                      onCreate: () => _create(context, controller),
                    ),
                  )
                : null,
          ),
          floatingActionButton: selected == null
              ? null
              : FloatingActionButton.extended(
                  onPressed: () => _addStocks(context, controller, selected),
                  icon: const Icon(Icons.add),
                  label: const Text('Add stocks'),
                ),
          body: Column(
            children: [
              if (controller.lastError != null)
                MaterialBanner(
                  content: Text(controller.lastError!),
                  actions: const [SizedBox.shrink()],
                ),
              Expanded(child: _body(context, controller, selected)),
            ],
          ),
        );
      },
    );
  }

  Widget _body(
    BuildContext context,
    WatchlistController controller,
    Watchlist? selected,
  ) {
    if (selected == null) {
      return EmptyState(
        icon: Icons.bookmarks_outlined,
        title: 'No watchlists',
        message: 'Create a watchlist to track the stocks you care about.',
        actionLabel: 'Create watchlist',
        onAction: () => _create(context, controller),
      );
    }
    if (selected.isEmpty) {
      return EmptyState(
        icon: Icons.playlist_add,
        title: '${selected.name} is empty',
        message: 'Add stocks to see their live prices here.',
        actionLabel: 'Add stocks',
        onAction: () => _addStocks(context, controller, selected),
      );
    }
    final market = AppScope.of(context).market;
    return ReorderableListView.builder(
      // A distinct key per watchlist so switching tabs doesn't animate
      // rows from one list into another.
      key: PageStorageKey(selected.id),
      padding: const EdgeInsets.only(bottom: 88),
      buildDefaultDragHandles: false,
      itemCount: selected.symbols.length,
      onReorder: (from, to) => controller.reorder(selected.id, from, to),
      proxyDecorator: (child, _, _) => Material(
        elevation: 6,
        color: AppColors.surfaceHigh,
        child: child,
      ),
      itemBuilder: (context, index) {
        final symbol = selected.symbols[index];
        return WatchlistRow(
          key: ValueKey('${selected.id}/$symbol'),
          stock: market.stockFor(symbol),
          index: index,
          onTap: () => AppNavigator.openTicket(context, symbol),
          onRemove: () => _remove(context, controller, selected, index),
        );
      },
    );
  }

  void _remove(
    BuildContext context,
    WatchlistController controller,
    Watchlist list,
    int index,
  ) {
    final symbol = list.symbols[index];
    controller.removeSymbol(list.id, symbol);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('$symbol removed from ${list.name}'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => controller.insertSymbol(list.id, index, symbol),
          ),
        ),
      );
  }

  Future<void> _addStocks(
    BuildContext context,
    WatchlistController controller,
    Watchlist list,
  ) async {
    final picked = await StockPickerSheet.show(
      context,
      stocks: AppScope.of(context).market.stocks,
      alreadyAdded: list.symbols.toSet(),
    );
    if (picked != null && picked.isNotEmpty) {
      controller.addSymbols(list.id, picked);
    }
  }

  Future<void> _create(
    BuildContext context,
    WatchlistController controller,
  ) async {
    final name = await showWatchlistNameDialog(
      context,
      title: 'New watchlist',
      confirmLabel: 'Create',
      validate: controller.validateName,
    );
    if (name != null) controller.create(name);
  }

  void _onMenu(
    BuildContext context,
    WatchlistController controller,
    _MenuAction action,
  ) {
    final selected = controller.selected;
    switch (action) {
      case _MenuAction.create:
        unawaited(_create(context, controller));
      case _MenuAction.rename:
        if (selected == null) return;
        unawaited(() async {
          final name = await showWatchlistNameDialog(
            context,
            title: 'Rename watchlist',
            confirmLabel: 'Save',
            initialValue: selected.name,
            validate: (n) => controller.validateName(n, exceptId: selected.id),
          );
          if (name != null) controller.rename(selected.id, name);
        }());
      case _MenuAction.delete:
        if (selected == null) return;
        unawaited(() async {
          if (await confirmDeleteWatchlist(context, selected.name)) {
            controller.delete(selected.id);
          }
        }());
    }
  }
}

class _WatchlistTabs extends StatelessWidget {
  const _WatchlistTabs({required this.controller, required this.onCreate});

  final WatchlistController controller;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final lists = controller.watchlists;
    final selectedId = controller.selected?.id;
    return SizedBox(
      height: 52,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        children: [
          for (final w in lists)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text('${w.name} (${w.symbols.length})'),
                selected: w.id == selectedId,
                onSelected: (_) => controller.select(w.id),
              ),
            ),
          ActionChip(
            avatar: const Icon(Icons.add, size: 18),
            label: const Text('New'),
            onPressed: onCreate,
          ),
        ],
      ),
    );
  }
}
