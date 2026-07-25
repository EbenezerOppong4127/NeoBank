import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../domain/entities/account.dart';
import '../../controllers/account_controller.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/nav_controller.dart';
import '../../widgets/masked_account_text.dart';
import 'more_page.dart';
import 'top_up_page.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Animation<double> _fade(double start, double end) => CurvedAnimation(
        parent: _controller,
        curve: Interval(start, end, curve: Curves.easeOut),
      );

  Animation<Offset> _slide(double start, double end) => Tween<Offset>(
        begin: const Offset(0, 0.06),
        end: Offset.zero,
      ).animate(CurvedAnimation(
        parent: _controller,
        curve: Interval(start, end, curve: Curves.easeOutCubic),
      ));

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();
    final accountController = Get.find<AccountController>();

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.gold,
          onRefresh: () async {
            final userId = authController.currentUser.value?.id;
            if (userId != null) await accountController.loadAccounts(userId);
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
            child: Obx(() {
              final user = authController.currentUser.value;
              final isLoading = accountController.isLoading.value;
              final checking = accountController.checking;
              final savings = accountController.savings;
              final netWorth = accountController.netWorth;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FadeTransition(
                    opacity: _fade(0.0, 0.4),
                    child: SlideTransition(
                      position: _slide(0.0, 0.4),
                      child: _GreetingHeader(name: user?.name),
                    ),
                  ),
                  const SizedBox(height: 28),
                  FadeTransition(
                    opacity: _fade(0.05, 0.5),
                    child: SlideTransition(
                      position: _slide(0.05, 0.5),
                      child: _NetWorthCard(value: netWorth, isLoading: isLoading),
                    ),
                  ),
                  const SizedBox(height: 24),
                  FadeTransition(
                    opacity: _fade(0.15, 0.6),
                    child: SlideTransition(
                      position: _slide(0.15, 0.6),
                      child: const _QuickActionsRow(),
                    ),
                  ),
                  const SizedBox(height: 32),
                  FadeTransition(
                    opacity: _fade(0.2, 0.65),
                    child: Text('YOUR ACCOUNTS', style: AppTextStyles.label),
                  ),
                  const SizedBox(height: 14),
                  if (isLoading)
                    const _AccountCardSkeleton()
                  else ...[
                    FadeTransition(
                      opacity: _fade(0.25, 0.7),
                      child: SlideTransition(
                        position: _slide(0.25, 0.7),
                        child: _AccountCard(
                          label: 'CHECKING',
                          account: checking,
                          dark: true,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    FadeTransition(
                      opacity: _fade(0.35, 0.8),
                      child: SlideTransition(
                        position: _slide(0.35, 0.8),
                        child: _AccountCard(
                          label: 'SAVINGS',
                          account: savings,
                          dark: false,
                        ),
                      ),
                    ),
                  ],
                ],
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _GreetingHeader extends StatelessWidget {
  const _GreetingHeader({required this.name});

  final String? name;

  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 18) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final firstName = (name ?? 'there').trim().split(' ').first;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('$_greeting,', style: AppTextStyles.bodyMuted),
              const SizedBox(height: 2),
              Text(firstName, style: AppTextStyles.headline),
            ],
          ),
        ),
        Container(
          width: 46,
          height: 46,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            gradient: AppColors.goldGradient,
            shape: BoxShape.circle,
          ),
          child: Text(
            firstName.isNotEmpty ? firstName[0].toUpperCase() : '?',
            style: AppTextStyles.title.copyWith(color: AppColors.ink),
          ),
        ),
      ],
    );
  }
}

class _NetWorthCard extends StatelessWidget {
  const _NetWorthCard({required this.value, required this.isLoading});

  final double value;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('TOTAL NET WORTH', style: AppTextStyles.label),
          const SizedBox(height: 10),
          isLoading
              ? const _ShimmerBlock(width: 180, height: 40)
              : TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: value),
                  duration: const Duration(milliseconds: 900),
                  curve: Curves.easeOutCubic,
                  builder: (context, animatedValue, _) => Text(
                    '\$${_formatAmount(animatedValue)}',
                    style: AppTextStyles.display,
                  ),
                ),
        ],
      ),
    );
  }
}

class _QuickActionsRow extends StatelessWidget {
  const _QuickActionsRow();

  @override
  Widget build(BuildContext context) {
    final actions = [
      (
        icon: Icons.swap_horiz,
        label: 'Transfer',
        onTap: () => Get.find<NavController>().changeTab(2),
      ),
      (
        icon: Icons.add_card_outlined,
        label: 'Top up',
        onTap: () => Get.to(() => const TopUpPage()),
      ),
      (
        icon: Icons.receipt_long_outlined,
        label: 'Ledger',
        onTap: () => Get.find<NavController>().changeTab(1),
      ),
      (
        icon: Icons.more_horiz,
        label: 'More',
        onTap: () => Get.to(() => const MorePage()),
      ),
    ];

    return Row(
      children: [
        for (final action in actions) ...[
          Expanded(child: _QuickActionButton(icon: action.icon, label: action.label, onTap: action.onTap)),
          if (action != actions.last) const SizedBox(width: 12),
        ],
      ],
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  const _QuickActionButton({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Column(
          children: [
            Container(
              width: 52,
              height: 52,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.ivory,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.hairline),
              ),
              child: Icon(icon, color: AppColors.gold, size: 22),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: AppTextStyles.bodyMuted.copyWith(fontSize: 12),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _AccountCard extends StatelessWidget {
  const _AccountCard({
    required this.label,
    required this.account,
    required this.dark,
  });

  final String label;
  final Account? account;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final labelColor = dark ? AppColors.goldLight : AppColors.gold;
    final amountColor = dark ? AppColors.ivory : AppColors.ink;
    final accountNumber = account?.accountNumber ?? '000000000000';
    final balance = account?.balance ?? 0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: dark ? AppColors.inkGradient : null,
        color: dark ? null : AppColors.ivory,
        border: dark ? null : Border.all(color: AppColors.hairline),
        borderRadius: BorderRadius.circular(16),
        boxShadow: dark
            ? [
                BoxShadow(
                  color: AppColors.ink.withValues(alpha: 0.25),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ]
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: AppTextStyles.label.copyWith(color: labelColor)),
              Icon(
                dark ? Icons.credit_card : Icons.savings_outlined,
                size: 18,
                color: labelColor,
              ),
            ],
          ),
          const SizedBox(height: 14),
          MaskedAccountText(accountNumber: accountNumber),
          const SizedBox(height: 22),
          Text(
            '\$${_formatAmount(balance)}',
            style: AppTextStyles.headline.copyWith(color: amountColor),
          ),
        ],
      ),
    );
  }
}

class _AccountCardSkeleton extends StatelessWidget {
  const _AccountCardSkeleton();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: const [
        _ShimmerBlock(width: double.infinity, height: 168, borderRadius: 16),
        SizedBox(height: 16),
        _ShimmerBlock(width: double.infinity, height: 168, borderRadius: 16),
      ],
    );
  }
}

class _ShimmerBlock extends StatelessWidget {
  const _ShimmerBlock({
    required this.width,
    required this.height,
    this.borderRadius = 8,
  });

  final double width;
  final double height;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.hairline.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(borderRadius),
      ),
    );
  }
}

String _formatAmount(double amount) {
  final fixed = amount.toStringAsFixed(2);
  final parts = fixed.split('.');
  final wholePart = parts[0];
  final decimalPart = parts[1];

  final buffer = StringBuffer();
  final digits = wholePart.replaceFirst('-', '');
  for (var i = 0; i < digits.length; i++) {
    if (i != 0 && (digits.length - i) % 3 == 0) buffer.write(',');
    buffer.write(digits[i]);
  }

  final sign = wholePart.startsWith('-') ? '-' : '';
  return '$sign${buffer.toString()}.$decimalPart';
}
