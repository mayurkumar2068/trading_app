import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:trading_app/app/theme.dart';
import 'package:trading_app/app/widgets/empty_icon.dart';
import 'package:trading_app/app/widgets/fade_slide_in.dart';
import 'package:trading_app/app/widgets/pressable_scale.dart';
import 'package:trading_app/features/watchlist/application/watchlist_controller.dart';

class WatchlistsScreen extends ConsumerWidget {
  const WatchlistsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final watchlists = ref.watch(watchlistControllerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Watchlists')),
      body: watchlists.isEmpty
          ? _EmptyState(onCreate: () => _showCreateDialog(context, ref))
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.lg,
                AppSpacing.xxxl * 2,
              ),
              itemCount: watchlists.length,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
              itemBuilder: (context, index) {
                final w = watchlists[index];
                return FadeSlideIn(
                  key: ValueKey(w.id),
                  delay: Duration(milliseconds: 35 * index),
                  child: PressableScale(
                    onTap: () => context.push('/watchlists/${w.id}'),
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.lg,
                          vertical: AppSpacing.md,
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: AppColors.brand.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(
                                  AppRadius.sm,
                                ),
                              ),
                              alignment: Alignment.center,
                              child: const Icon(
                                Icons.star_rounded,
                                color: AppColors.brand,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    w.name,
                                    style: Theme.of(
                                      context,
                                    ).textTheme.titleSmall,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${w.symbols.length} stock${w.symbols.length == 1 ? '' : 's'}',
                                    style: Theme.of(context).textTheme.bodySmall
                                        ?.copyWith(
                                          color: Theme.of(
                                            context,
                                          ).colorScheme.onSurfaceVariant,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                            PopupMenuButton<String>(
                              icon: const Icon(Icons.more_horiz_rounded),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  AppRadius.sm,
                                ),
                              ),
                              onSelected: (action) {
                                if (action == 'rename') {
                                  _showRenameDialog(context, ref, w.id, w.name);
                                } else if (action == 'delete') {
                                  _confirmDelete(context, ref, w.id, w.name);
                                }
                              },
                              itemBuilder: (context) => const [
                                PopupMenuItem(
                                  value: 'rename',
                                  child: Text('Rename'),
                                ),
                                PopupMenuItem(
                                  value: 'delete',
                                  child: Text('Delete'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: watchlists.isEmpty
          ? null
          : FloatingActionButton.extended(
              onPressed: () => _showCreateDialog(context, ref),
              icon: const Icon(Icons.add_rounded),
              label: const Text('New watchlist'),
            ),
    );
  }

  void _showCreateDialog(BuildContext context, WidgetRef ref) {
    _WatchlistNameSheet.show(
      context,
      title: 'New watchlist',
      submitLabel: 'Create',
      onSubmit: (name) {
        ref.read(watchlistControllerProvider.notifier).create(name);
        return true;
      },
    );
  }

  void _showRenameDialog(
    BuildContext context,
    WidgetRef ref,
    String id,
    String currentName,
  ) {
    _WatchlistNameSheet.show(
      context,
      title: 'Rename watchlist',
      submitLabel: 'Save',
      initialName: currentName,
      onSubmit: (name) =>
          ref.read(watchlistControllerProvider.notifier).rename(id, name),
    );
  }

  void _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    String id,
    String name,
  ) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        title: const Text('Delete watchlist?'),
        content: Text('"$name" will be removed. This can\'t be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.loss),
            onPressed: () {
              ref.read(watchlistControllerProvider.notifier).delete(id);
              Navigator.pop(context);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const EmptyIcon(icon: Icons.star_rounded),
            const SizedBox(height: AppSpacing.xl),
            Text(
              'No watchlists yet',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Create a watchlist to track the stocks you care about.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),
            FilledButton.icon(
              onPressed: onCreate,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Create a watchlist'),
            ),
          ],
        ),
      ),
    );
  }
}

/// A bottom sheet for naming a watchlist — used for both create and
/// rename so the two share one polished, keyboard-aware form instead of
/// a centred [AlertDialog] popping in.
class _WatchlistNameSheet extends StatefulWidget {
  const _WatchlistNameSheet({
    required this.title,
    required this.submitLabel,
    required this.onSubmit,
    this.initialName,
  });

  final String title;
  final String submitLabel;
  final String? initialName;

  /// Returns false to keep the sheet open with an inline error (used by
  /// rename, which rejects a blank name at the controller too).
  final bool Function(String name) onSubmit;

  static Future<void> show(
    BuildContext context, {
    required String title,
    required String submitLabel,
    required bool Function(String name) onSubmit,
    String? initialName,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      builder: (_) => _WatchlistNameSheet(
        title: title,
        submitLabel: submitLabel,
        initialName: initialName,
        onSubmit: onSubmit,
      ),
    );
  }

  @override
  State<_WatchlistNameSheet> createState() => _WatchlistNameSheetState();
}

class _WatchlistNameSheetState extends State<_WatchlistNameSheet> {
  late final _controller = TextEditingController(
    text: widget.initialName ?? '',
  );
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _controller.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'Name cannot be blank');
      return;
    }
    final ok = widget.onSubmit(name);
    if (ok) {
      Navigator.pop(context);
    } else {
      setState(() => _error = 'Name cannot be blank');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.md,
          AppSpacing.lg,
          AppSpacing.xl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: AppSpacing.lg),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.outlineVariant,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Text(widget.title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: AppSpacing.lg),
            TextField(
              controller: _controller,
              autofocus: true,
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(hintText: 'Name', errorText: _error),
              onChanged: (_) {
                if (_error != null) setState(() => _error = null);
              },
              onSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: AppSpacing.lg),
            FilledButton(onPressed: _submit, child: Text(widget.submitLabel)),
          ],
        ),
      ),
    );
  }
}
