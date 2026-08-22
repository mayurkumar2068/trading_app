import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:trading_app/app/theme.dart';

/// Shared 4-digit PIN entry — visible boxes, paste-friendly, used for
/// sell confirmation and TPIN setup.
class TpinDigitInput extends StatefulWidget {
  const TpinDigitInput({
    super.key,
    required this.onCompleted,
    this.onChanged,
    this.errorText,
    this.autofocus = true,
  });

  final ValueChanged<String> onCompleted;
  final ValueChanged<String>? onChanged;
  final String? errorText;
  final bool autofocus;

  @override
  State<TpinDigitInput> createState() => TpinDigitInputState();
}

class TpinDigitInputState extends State<TpinDigitInput> {
  final _controllers = List.generate(4, (_) => TextEditingController());
  final _nodes = List.generate(4, (_) => FocusNode());

  @override
  void initState() {
    super.initState();
    if (widget.autofocus) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _nodes.first.requestFocus();
      });
    }
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    for (final n in _nodes) {
      n.dispose();
    }
    super.dispose();
  }

  String get pin => _controllers.map((c) => c.text).join();

  void clear() {
    for (final c in _controllers) {
      c.clear();
    }
    _nodes.first.requestFocus();
    setState(() {});
  }

  void _notify() {
    widget.onChanged?.call(pin);
    if (pin.length == 4) widget.onCompleted(pin);
  }

  void _applyDigits(String raw, int startIndex) {
    final digits = raw.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return;
    for (var i = 0; i < digits.length && startIndex + i < 4; i++) {
      _controllers[startIndex + i].text = digits[i];
    }
    final next = (startIndex + digits.length).clamp(0, 3);
    _nodes[next].requestFocus();
    setState(_notify);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            for (var i = 0; i < 4; i++)
              SizedBox(
                width: 56,
                height: 56,
                child: TextField(
                  controller: _controllers[i],
                  focusNode: _nodes[i],
                  textAlign: TextAlign.center,
                  keyboardType: TextInputType.number,
                  obscureText: true,
                  maxLength: 1,
                  style: Theme.of(context).textTheme.headlineSmall,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(
                    counterText: '',
                    contentPadding: const EdgeInsets.symmetric(vertical: 14),
                    filled: true,
                    fillColor: scheme.surface,
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                      borderSide: BorderSide(color: context.borderColor),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                      borderSide: BorderSide(color: scheme.primary, width: 1.6),
                    ),
                    errorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                      borderSide: BorderSide(color: scheme.error),
                    ),
                  ),
                  onChanged: (v) {
                    if (v.length > 1) {
                      _applyDigits(v, i);
                      return;
                    }
                    if (v.isNotEmpty && i < 3) _nodes[i + 1].requestFocus();
                    if (v.isEmpty && i > 0) _nodes[i - 1].requestFocus();
                    setState(_notify);
                  },
                ),
              ),
          ],
        ),
        if (widget.errorText != null) ...[
          const SizedBox(height: AppSpacing.md),
          Text(
            widget.errorText!,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: scheme.error,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ],
    );
  }
}
