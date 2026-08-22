import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:trading_app/app/theme.dart';
import 'package:trading_app/core/app_strings.dart';
import 'package:trading_app/features/watchlist/application/watchlist_controller.dart';
import 'package:trading_app/features/watchlist/presentation/widgets/stock_pick_row.dart';

/// Create flow: name + search + all-stocks checkboxes (Explore-style).
class CreateWatchlistSheet extends ConsumerStatefulWidget {
  const CreateWatchlistSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const CreateWatchlistSheet(),
    );
  }

  @override
  ConsumerState<CreateWatchlistSheet> createState() =>
      _CreateWatchlistSheetState();
}

class _CreateWatchlistSheetState extends ConsumerState<CreateWatchlistSheet> {
  final _name = TextEditingController();
  final _search = TextEditingController();
  final _selected = <String>{};
  String _query = '';
  String? _nameError;

  @override
  void dispose() {
    _name.dispose();
    _search.dispose();
    super.dispose();
  }

  void _toggle(String symbol) {
    setState(() {
      if (_selected.contains(symbol)) {
        _selected.remove(symbol);
      } else {
        _selected.add(symbol);
      }
    });
  }

  void _submit() {
    if (_selected.isEmpty) {
      setState(() => _nameError = AppStrings.selectAtLeastOneStock);
      return;
    }
    final trimmed = _name.text.trim();
    final name = trimmed.isEmpty
        ? ref.read(watchlistControllerProvider.notifier).suggestName()
        : trimmed;
    final id = ref
        .read(watchlistControllerProvider.notifier)
        .createWithSymbols(name, _selected.toList());
    if (id == null) return;
    Navigator.pop(context);
    context.push('/watchlists/$id');
  }

  @override
  Widget build(BuildContext context) {
    final stocks = filterSeedStocks(_query);
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: EdgeInsets.only(bottom: bottom),
      child: DraggableScrollableSheet(
        initialChildSize: 0.92,
        minChildSize: 0.55,
        maxChildSize: 0.96,
        expand: false,
        builder: (context, scrollController) {
          return Material(
            color: context.cardBg,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppRadius.xl),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                const SizedBox(height: AppSpacing.md),
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: context.borderColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Expanded(
                  child: CustomScrollView(
                    controller: scrollController,
                    slivers: [
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.xl,
                          AppSpacing.xl,
                          AppSpacing.xl,
                          AppSpacing.sm,
                        ),
                        sliver: SliverToBoxAdapter(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                AppStrings.newWatchlist,
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              Text(
                                AppStrings.watchlistNameHelper,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(color: scheme.onSurfaceVariant),
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              TextField(
                                controller: _name,
                                textCapitalization: TextCapitalization.words,
                                decoration: InputDecoration(
                                  labelText: AppStrings.watchlistNameLabel,
                                  hintText: AppStrings.watchlistNameHint,
                                  errorText: _nameError,
                                ),
                                onChanged: (_) {
                                  if (_nameError != null) {
                                    setState(() => _nameError = null);
                                  }
                                },
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              TextField(
                                controller: _search,
                                textInputAction: TextInputAction.search,
                                decoration: InputDecoration(
                                  hintText: AppStrings.searchStocks,
                                  prefixIcon:
                                      const Icon(Icons.search_rounded),
                                  suffixIcon: _query.isEmpty
                                      ? null
                                      : IconButton(
                                          icon: const Icon(Icons.close_rounded),
                                          onPressed: () {
                                            _search.clear();
                                            setState(() => _query = '');
                                          },
                                        ),
                                ),
                                onChanged: (v) => setState(() => _query = v),
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              Row(
                                children: [
                                  Text(
                                    AppStrings.allStocks,
                                    style:
                                        Theme.of(context).textTheme.titleSmall,
                                  ),
                                  const Spacer(),
                                  Text(
                                    AppStrings.stocksSelected(_selected.length),
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(
                                          color: scheme.primary,
                                          fontWeight: FontWeight.w700,
                                        ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.sm),
                            ],
                          ),
                        ),
                      ),
                      if (stocks.isEmpty)
                        SliverFillRemaining(
                          hasScrollBody: false,
                          child: Center(
                            child: Text(
                              AppStrings.noSearchResults,
                              style: TextStyle(color: scheme.onSurfaceVariant),
                            ),
                          ),
                        )
                      else
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.xl,
                            0,
                            AppSpacing.xl,
                            AppSpacing.sm,
                          ),
                          sliver: SliverList.separated(
                            itemCount: stocks.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: AppSpacing.sm),
                            itemBuilder: (context, index) {
                              final stock = stocks[index];
                              final picked =
                                  _selected.contains(stock.symbol);
                              return StockPickRow(
                                key: ValueKey(stock.symbol),
                                stock: stock,
                                isSelected: picked,
                                onToggle: () => _toggle(stock.symbol),
                              );
                            },
                          ),
                        ),
                      const SliverToBoxAdapter(
                        child: SizedBox(height: AppSpacing.xxxl),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.xl,
                    AppSpacing.sm,
                    AppSpacing.xl,
                    AppSpacing.lg,
                  ),
                  child: FilledButton(
                    onPressed: _submit,
                    child: const Text(AppStrings.createWatchlist),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
