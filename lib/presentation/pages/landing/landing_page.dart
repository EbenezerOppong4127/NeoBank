import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../widgets/pwa_install_button.dart';
import '../auth/login_page.dart';
import '../auth/register_page.dart';

/// Animated marketing landing page shown before authentication.
/// Sets the "private banking" tone with a moving gold-light backdrop,
/// a staged hero entrance, and a feature showcase before the CTAs.
class LandingPage extends StatefulWidget {
  const LandingPage({super.key});

  @override
  State<LandingPage> createState() => _LandingPageState();
}

class _LandingPageState extends State<LandingPage> with TickerProviderStateMixin {
  late final AnimationController _backdropController;
  late final AnimationController _heroController;

  late final Animation<double> _logoFade;
  late final Animation<Offset> _logoSlide;
  late final Animation<double> _titleFade;
  late final Animation<Offset> _titleSlide;
  late final Animation<double> _subtitleFade;
  late final Animation<Offset> _subtitleSlide;
  late final Animation<double> _actionsFade;
  late final Animation<Offset> _actionsSlide;
  late final Animation<double> _featuresFade;

  static const _features = [
    _Feature(
      icon: Icons.shield_outlined,
      title: 'Bank-grade security',
      description: 'Your credentials are hashed and your session is stored in encrypted device storage.',
    ),
    _Feature(
      icon: Icons.account_balance_outlined,
      title: 'Checking & savings',
      description: 'Two accounts, opened instantly, with masked account numbers by default.',
    ),
    _Feature(
      icon: Icons.bolt_outlined,
      title: 'Built for speed',
      description: 'A native, offline-first experience — no waiting on a server round trip.',
    ),
  ];

  @override
  void initState() {
    super.initState();

    _backdropController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();

    _heroController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );

    Offset slideUp(double begin) => Offset(0, begin);

    _logoFade = _stagedFade(0.0, 0.45);
    _logoSlide = _stagedSlide(0.0, 0.45, slideUp(0.4));

    _titleFade = _stagedFade(0.15, 0.6);
    _titleSlide = _stagedSlide(0.15, 0.6, slideUp(0.4));

    _subtitleFade = _stagedFade(0.3, 0.75);
    _subtitleSlide = _stagedSlide(0.3, 0.75, slideUp(0.3));

    _actionsFade = _stagedFade(0.5, 0.95);
    _actionsSlide = _stagedSlide(0.5, 0.95, slideUp(0.3));

    _featuresFade = _stagedFade(0.65, 1.0);

    _heroController.forward();
  }

  Animation<double> _stagedFade(double start, double end) {
    return CurvedAnimation(
      parent: _heroController,
      curve: Interval(start, end, curve: Curves.easeOut),
    );
  }

  Animation<Offset> _stagedSlide(double start, double end, Offset begin) {
    return Tween<Offset>(begin: begin, end: Offset.zero).animate(
      CurvedAnimation(
        parent: _heroController,
        curve: Interval(start, end, curve: Curves.easeOutCubic),
      ),
    );
  }

  @override
  void dispose() {
    _backdropController.dispose();
    _heroController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.ink,
      body: Stack(
        children: [
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _backdropController,
              builder: (context, _) => CustomPaint(
                painter: _AuroraPainter(progress: _backdropController.value),
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 24),
                    FadeTransition(
                      opacity: _logoFade,
                      child: SlideTransition(
                        position: _logoSlide,
                        child: _Wordmark(),
                      ),
                    ),
                    const SizedBox(height: 56),
                    FadeTransition(
                      opacity: _titleFade,
                      child: SlideTransition(
                        position: _titleSlide,
                        child: Text(
                          'Private banking,\nreimagined for your pocket.',
                          style: AppTextStyles.display.copyWith(
                            color: AppColors.ivory,
                            fontSize: 38,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    FadeTransition(
                      opacity: _subtitleFade,
                      child: SlideTransition(
                        position: _subtitleSlide,
                        child: Text(
                          'Open a checking and savings account in minutes. '
                          'Elegant, secure, and entirely on-device.',
                          style: AppTextStyles.body.copyWith(color: AppColors.goldLight),
                        ),
                      ),
                    ),
                    const SizedBox(height: 40),
                    FadeTransition(
                      opacity: _actionsFade,
                      child: SlideTransition(
                        position: _actionsSlide,
                        child: _CtaRow(
                          onOpenAccount: () => Navigator.of(context).push(
                            _fadeThroughRoute(const RegisterPage()),
                          ),
                          onSignIn: () => Navigator.of(context).push(
                            _fadeThroughRoute(const LoginPage()),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    FadeTransition(
                      opacity: _actionsFade,
                      child: const Align(
                        alignment: Alignment.centerLeft,
                        child: PwaInstallButton(outlined: true),
                      ),
                    ),
                    const SizedBox(height: 64),
                    FadeTransition(
                      opacity: _featuresFade,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'WHY NEOBANK',
                            style: AppTextStyles.label.copyWith(color: AppColors.gold),
                          ),
                          const SizedBox(height: 16),
                          ..._features.asMap().entries.map(
                                (entry) => _FeatureTile(
                                  feature: entry.value,
                                  delay: entry.key * 120,
                                  controller: _heroController,
                                ),
                              ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Route<T> _fadeThroughRoute<T>(Widget page) {
    return PageRouteBuilder<T>(
      transitionDuration: const Duration(milliseconds: 420),
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.04),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
    );
  }
}

class _Wordmark extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: const BoxDecoration(
            gradient: AppColors.goldGradient,
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.account_balance_outlined, color: AppColors.ink, size: 20),
        ),
        const SizedBox(width: 12),
        Text(
          'NEOBANK',
          style: AppTextStyles.label.copyWith(
            color: AppColors.ivory,
            fontSize: 16,
            letterSpacing: 2.4,
          ),
        ),
      ],
    );
  }
}

class _CtaRow extends StatelessWidget {
  const _CtaRow({required this.onOpenAccount, required this.onSignIn});

  final VoidCallback onOpenAccount;
  final VoidCallback onSignIn;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 56,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: AppColors.goldGradient,
              borderRadius: BorderRadius.circular(4),
              boxShadow: [
                BoxShadow(
                  color: AppColors.gold.withValues(alpha: 0.35),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: ElevatedButton(
              onPressed: onOpenAccount,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                elevation: 0,
              ),
              child: Text(
                'Open your account',
                style: AppTextStyles.button.copyWith(color: AppColors.ink),
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 56,
          child: OutlinedButton(
            onPressed: onSignIn,
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: AppColors.goldLight, width: 1.2),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
            ),
            child: Text(
              'Sign in',
              style: AppTextStyles.button.copyWith(color: AppColors.ivory),
            ),
          ),
        ),
      ],
    );
  }
}

class _Feature {
  const _Feature({required this.icon, required this.title, required this.description});

  final IconData icon;
  final String title;
  final String description;
}

class _FeatureTile extends StatelessWidget {
  const _FeatureTile({
    required this.feature,
    required this.delay,
    required this.controller,
  });

  final _Feature feature;
  final int delay;
  final AnimationController controller;

  @override
  Widget build(BuildContext context) {
    final start = (0.65 + delay / 1000).clamp(0.0, 0.95);
    final end = (start + 0.25).clamp(0.0, 1.0);

    final slide = Tween<Offset>(begin: const Offset(0.08, 0), end: Offset.zero).animate(
      CurvedAnimation(parent: controller, curve: Interval(start, end, curve: Curves.easeOutCubic)),
    );
    final fade = CurvedAnimation(parent: controller, curve: Interval(start, end, curve: Curves.easeOut));

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: FadeTransition(
        opacity: fade,
        child: SlideTransition(
          position: slide,
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.04),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.gold.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(feature.icon, color: AppColors.gold, size: 20),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        feature.title,
                        style: AppTextStyles.title.copyWith(color: AppColors.ivory, fontSize: 16),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        feature.description,
                        style: AppTextStyles.bodyMuted.copyWith(color: AppColors.hairline),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Paints a slowly drifting aurora of gold light over the ink background.
class _AuroraPainter extends CustomPainter {
  _AuroraPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final base = Paint()..color = AppColors.ink;
    canvas.drawRect(Offset.zero & size, base);

    void blob(double cx, double cy, double radius, Color color, double alpha) {
      final center = Offset(cx * size.width, cy * size.height);
      final paint = Paint()
        ..shader = RadialGradient(
          colors: [color.withValues(alpha: alpha), color.withValues(alpha: 0)],
        ).createShader(Rect.fromCircle(center: center, radius: radius));
      canvas.drawCircle(center, radius, paint);
    }

    final t = progress * 2 * math.pi;

    blob(
      0.2 + 0.08 * math.sin(t),
      0.15 + 0.05 * math.cos(t * 0.8),
      size.width * 0.55,
      AppColors.gold,
      0.28,
    );
    blob(
      0.85 + 0.06 * math.cos(t * 0.6),
      0.35 + 0.06 * math.sin(t * 1.1),
      size.width * 0.45,
      AppColors.goldLight,
      0.18,
    );
    blob(
      0.5 + 0.1 * math.sin(t * 0.5 + 1),
      0.9 + 0.04 * math.cos(t * 0.7),
      size.width * 0.6,
      AppColors.charcoal,
      0.5,
    );
  }

  @override
  bool shouldRepaint(covariant _AuroraPainter oldDelegate) => oldDelegate.progress != progress;
}
