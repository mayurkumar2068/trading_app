import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:trading_app/app/bootstrap.dart';
import 'package:trading_app/app/router.dart';
import 'package:trading_app/app/theme.dart';
import 'package:trading_app/core/app_strings.dart';
import 'package:trading_app/data/store/schema.dart';
import 'package:trading_app/features/trading/application/tpin_controller.dart';
import 'package:trading_app/features/trading/presentation/tpin_digit_input.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _page = PageController();
  final _tpinKey = GlobalKey<TpinDigitInputState>();
  int _index = 0;
  bool _showTpinSetup = false;
  String? _tpinError;

  static const _pages = [
    _PageData(
      step: '01',
      icon: Icons.show_chart_rounded,
      tag: AppStrings.onboardingStep1Tag,
      title: AppStrings.onboardingStep1Title,
      body: AppStrings.onboardingStep1Body,
      colors: [Color(0xFF00B386), Color(0xFF00E8B8), Color(0xFFE6FBF5)],
      accent: Color(0xFF007A62),
    ),
    _PageData(
      step: '02',
      icon: Icons.candlestick_chart_rounded,
      tag: AppStrings.onboardingStep2Tag,
      title: AppStrings.onboardingStep2Title,
      body: AppStrings.onboardingStep2Body,
      colors: [Color(0xFF5367FF), Color(0xFF8B9DFF), Color(0xFFEEF0FF)],
      accent: Color(0xFF3D4FC7),
    ),
    _PageData(
      step: '03',
      icon: Icons.account_balance_wallet_rounded,
      tag: AppStrings.onboardingStep3Tag,
      title: AppStrings.onboardingStep3Title,
      body: AppStrings.onboardingStep3Body,
      colors: [Color(0xFF00A67E), Color(0xFF00D09C), Color(0xFFF0FFF9)],
      accent: Color(0xFF006B52),
    ),
  ];

  Future<void> _finish() async {
    if (_showTpinSetup) {
      final pin = _tpinKey.currentState?.pin ?? '';
      if (pin.isNotEmpty) {
        if (!tpinFormatValid(pin)) {
          setState(() => _tpinError = AppStrings.tpinEnterOrSkip);
          return;
        }
        await ref.read(tpinControllerProvider.notifier).updatePin(pin);
      }
    }

    await ref
        .read(keyValueStoreProvider)
        .write(StorageKeys.onboardingDone, '1');
    ref.read(onboardingDoneProvider.notifier).state = true;
    if (mounted) context.go('/home');
  }

  @override
  void dispose() {
    _page.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final page = _pages[_index];
    final isLast = _index == _pages.length - 1;

    return Scaffold(
      body: Stack(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 450),
            curve: Curves.easeOutCubic,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: page.colors,
              ),
            ),
          ),
          Positioned(
            top: -80,
            right: -60,
            child: _Orb(size: 220, color: page.accent.withValues(alpha: 0.18)),
          ),
          Positioned(
            bottom: 120,
            left: -90,
            child: _Orb(size: 260, color: page.accent.withValues(alpha: 0.12)),
          ),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.sm,
                    AppSpacing.lg,
                    0,
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.sm,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.82),
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.9),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.trending_up_rounded,
                              size: 18,
                              color: page.accent,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              AppStrings.appName,
                              style: TextStyle(
                                color: page.accent,
                                fontWeight: FontWeight.w800,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      TextButton(
                        onPressed: _finish,
                        style: TextButton.styleFrom(
                          foregroundColor: page.accent,
                          backgroundColor: Colors.white.withValues(alpha: 0.75),
                        ),
                        child: const Text(AppStrings.skip),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: PageView.builder(
                    controller: _page,
                    itemCount: _pages.length,
                    onPageChanged: (i) => setState(() {
                      _index = i;
                      _tpinError = null;
                    }),
                    itemBuilder: (context, i) {
                      final p = _pages[i];
                      return Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.xxl,
                        ),
                        child: Column(
                          children: [
                            const Spacer(flex: 2),
                            Container(
                              padding: const EdgeInsets.all(AppSpacing.xxxl),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.88),
                                borderRadius: BorderRadius.circular(
                                  AppRadius.xl,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: p.accent.withValues(alpha: 0.18),
                                    blurRadius: 40,
                                    offset: const Offset(0, 16),
                                  ),
                                ],
                              ),
                              child: Icon(p.icon, size: 64, color: p.accent),
                            ),
                            const SizedBox(height: AppSpacing.xxxl),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.md,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.7),
                                borderRadius: BorderRadius.circular(
                                  AppRadius.pill,
                                ),
                              ),
                              child: Text(
                                '${p.step} · ${p.tag}',
                                style: TextStyle(
                                  color: p.accent,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12,
                                  letterSpacing: 0.4,
                                ),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            Text(
                              p.title,
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.headlineMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.ink,
                                    height: 1.15,
                                    letterSpacing: -0.6,
                                  ),
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            Text(
                              p.body,
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodyLarge
                                  ?.copyWith(
                                    color: AppColors.inkMuted,
                                    height: 1.55,
                                  ),
                            ),
                            const Spacer(flex: 3),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                if (isLast) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xxl,
                    ),
                    child: Material(
                      color: Colors.white.withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () => setState(() {
                          _showTpinSetup = !_showTpinSetup;
                          _tpinError = null;
                        }),
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.lock_outline_rounded,
                                    color: page.accent,
                                    size: 20,
                                  ),
                                  const SizedBox(width: AppSpacing.sm),
                                  Expanded(
                                    child: Text(
                                      AppStrings.tpinSetOptional,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleSmall
                                          ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                  ),
                                  Icon(
                                    _showTpinSetup
                                        ? Icons.expand_less_rounded
                                        : Icons.expand_more_rounded,
                                  ),
                                ],
                              ),
                              if (_showTpinSetup) ...[
                                const SizedBox(height: AppSpacing.sm),
                                Text(
                                  AppStrings.tpinOnboardingHint(
                                    TpinController.defaultPin,
                                  ),
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(color: AppColors.inkMuted),
                                ),
                                const SizedBox(height: AppSpacing.lg),
                                TpinDigitInput(
                                  key: _tpinKey,
                                  autofocus: false,
                                  errorText: _tpinError,
                                  onChanged: (_) {
                                    if (_tpinError != null) {
                                      setState(() => _tpinError = null);
                                    }
                                  },
                                  onCompleted: (_) {},
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < _pages.length; i++)
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: i == _index ? 24 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: i == _index
                              ? Colors.white
                              : Colors.white.withValues(alpha: 0.45),
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.xxl,
                    AppSpacing.xl,
                    AppSpacing.xxl,
                    AppSpacing.lg,
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: page.accent,
                        minimumSize: const Size.fromHeight(54),
                      ),
                      onPressed: () {
                        if (_index < _pages.length - 1) {
                          _page.nextPage(
                            duration: const Duration(milliseconds: 360),
                            curve: Curves.easeOutCubic,
                          );
                        } else {
                          _finish();
                        }
                      },
                      child: Text(
                        _index < _pages.length - 1
                            ? AppStrings.continueLabel
                            : AppStrings.getStarted,
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Orb extends StatelessWidget {
  const _Orb({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
  }
}

class _PageData {
  const _PageData({
    required this.step,
    required this.icon,
    required this.tag,
    required this.title,
    required this.body,
    required this.colors,
    required this.accent,
  });

  final String step;
  final IconData icon;
  final String tag;
  final String title;
  final String body;
  final List<Color> colors;
  final Color accent;
}
