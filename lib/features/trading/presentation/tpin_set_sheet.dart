import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trading_app/core/app_strings.dart';
import 'package:trading_app/app/theme.dart';
import 'package:trading_app/features/trading/application/tpin_controller.dart';
import 'package:trading_app/features/trading/presentation/tpin_digit_input.dart';

class TpinSetSheet extends ConsumerStatefulWidget {
  const TpinSetSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const TpinSetSheet(),
    );
  }

  @override
  ConsumerState<TpinSetSheet> createState() => _TpinSetSheetState();
}

class _TpinSetSheetState extends ConsumerState<TpinSetSheet> {
  final _newKey = GlobalKey<TpinDigitInputState>();
  final _confirmKey = GlobalKey<TpinDigitInputState>();
  String? _error;
  bool _saving = false;

  Future<void> _save() async {
    final pin = _newKey.currentState?.pin ?? '';
    final confirm = _confirmKey.currentState?.pin ?? '';

    if (!tpinFormatValid(pin)) {
      setState(() => _error = AppStrings.tpinEnterFourDigit);
      return;
    }
    if (pin != confirm) {
      setState(() {
        _error = AppStrings.tpinMismatch;
        _confirmKey.currentState?.clear();
      });
      HapticFeedback.heavyImpact();
      return;
    }

    setState(() {
      _error = null;
      _saving = true;
    });
    final ok = await ref.read(tpinControllerProvider.notifier).updatePin(pin);
    if (!mounted) return;

    if (ok) {
      HapticFeedback.lightImpact();
      final messenger = ScaffoldMessenger.of(context);
      Navigator.pop(context);
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          content: Text(AppStrings.tpinUpdated(maskedTpin(pin))),
        ),
      );
    } else {
      setState(() {
        _saving = false;
        _error = AppStrings.tpinSaveFailed;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    final current = ref.watch(tpinControllerProvider);

    return Padding(
      padding: EdgeInsets.only(bottom: bottom),
      child: Material(
        color: context.cardBg,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppRadius.xl),
        ),
        clipBehavior: Clip.antiAlias,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.md,
            AppSpacing.xl,
            AppSpacing.xl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: context.borderColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Icon(Icons.pin_rounded, color: scheme.primary, size: 36),
              const SizedBox(height: AppSpacing.md),
              Text(
                AppStrings.setSellTpin,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                '${AppStrings.tpinCurrent(maskedTpin(current))}${AppStrings.tpinRequiredForSell}',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),
              Text(
                AppStrings.newTpin,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: AppSpacing.md),
              TpinDigitInput(
                key: _newKey,
                autofocus: true,
                onChanged: (_) {
                  if (_error != null) setState(() => _error = null);
                },
                onCompleted: (_) {},
              ),
              const SizedBox(height: AppSpacing.xl),
              Text(
                AppStrings.confirmTpin,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: AppSpacing.md),
              TpinDigitInput(
                key: _confirmKey,
                autofocus: false,
                errorText: _error,
                onChanged: (_) {
                  if (_error != null) setState(() => _error = null);
                },
                onCompleted: (_) => _save(),
              ),
              const SizedBox(height: AppSpacing.xxl),
              FilledButton(
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text(AppStrings.saveTpin),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
