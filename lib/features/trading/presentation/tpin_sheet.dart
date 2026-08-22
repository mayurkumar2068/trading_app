import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trading_app/app/theme.dart';
import 'package:trading_app/core/app_strings.dart';
import 'package:trading_app/features/trading/application/tpin_controller.dart';
import 'package:trading_app/features/trading/presentation/tpin_digit_input.dart';

/// Groww-style sell gate — validates against the user’s stored TPIN.
class TpinSheet extends ConsumerStatefulWidget {
  const TpinSheet({super.key, required this.sideLabel});

  final String sideLabel;

  static Future<bool> confirm(BuildContext context, {required String sideLabel}) async {
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      isDismissible: false,
      enableDrag: false,
      builder: (_) => TpinSheet(sideLabel: sideLabel),
    );
    return ok == true;
  }

  @override
  ConsumerState<TpinSheet> createState() => _TpinSheetState();
}

class _TpinSheetState extends ConsumerState<TpinSheet> {
  final _inputKey = GlobalKey<TpinDigitInputState>();
  String? _error;

  void _submit(String pin) {
    final expected = ref.read(tpinControllerProvider);
    if (!tpinFormatValid(pin)) {
      setState(() => _error = AppStrings.tpinEnterFourDigits);
      return;
    }
    if (!isTpinValid(pin, expected)) {
      setState(() {
        _error = AppStrings.tpinIncorrect;
        _inputKey.currentState?.clear();
      });
      HapticFeedback.heavyImpact();
      return;
    }
    HapticFeedback.lightImpact();
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final bottom = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottom),
      child: Material(
        color: context.cardBg,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppRadius.xl),
        ),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.md,
            AppSpacing.xl,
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
                  decoration: BoxDecoration(
                    color: context.borderColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Icon(Icons.lock_rounded, color: scheme.primary, size: 36),
              const SizedBox(height: AppSpacing.md),
              Text(
                AppStrings.enterTpinTo(widget.sideLabel),
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                AppStrings.tpinSellHint,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),
              TpinDigitInput(
                key: _inputKey,
                errorText: _error,
                onChanged: (_) {
                  if (_error != null) setState(() => _error = null);
                },
                onCompleted: _submit,
              ),
              const SizedBox(height: AppSpacing.xxl),
              FilledButton(
                onPressed: () {
                  final pin = _inputKey.currentState?.pin ?? '';
                  _submit(pin);
                },
                child: Text(AppStrings.confirmSide(widget.sideLabel)),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text(AppStrings.cancel),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
