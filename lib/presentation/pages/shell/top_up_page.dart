import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../domain/entities/account.dart';
import '../../controllers/account_controller.dart';
import '../../controllers/auth_controller.dart';
import '../../widgets/premium_button.dart';
import '../../widgets/premium_text_field.dart';

const List<double> _quickAmounts = [25, 50, 100, 250];

/// Adds funds to one of the user's accounts (e.g. from an external card or
/// bank), incrementing the balance and recording a ledger entry.
class TopUpPage extends StatefulWidget {
  const TopUpPage({super.key});

  @override
  State<TopUpPage> createState() => _TopUpPageState();
}

class _TopUpPageState extends State<TopUpPage> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  AccountType? _targetType;
  String? _errorMessage;

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accountController = Get.find<AccountController>();
    final authController = Get.find<AuthController>();

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        title: const Text('Top Up'),
        backgroundColor: AppColors.cream,
        elevation: 0,
      ),
      body: Obx(() {
        final accounts = accountController.accounts;
        final targetType = _targetType ?? (accounts.isNotEmpty ? accounts.first.type : AccountType.checking);

        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('ADD TO', style: AppTextStyles.label),
                  const SizedBox(height: 10),
                  if (accounts.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.ivory,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.hairline),
                      ),
                      child: Text('No accounts available yet.', style: AppTextStyles.bodyMuted),
                    )
                  else
                    Row(
                      children: [
                        for (final account in accounts) ...[
                          Expanded(
                            child: _TargetChip(
                              account: account,
                              isSelected: account.type == targetType,
                              onTap: () => setState(() => _targetType = account.type),
                            ),
                          ),
                          if (account != accounts.last) const SizedBox(width: 12),
                        ],
                      ],
                    ),
                  const SizedBox(height: 24),
                  Text('AMOUNT', style: AppTextStyles.label),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      for (final amount in _quickAmounts)
                        _QuickAmountChip(
                          amount: amount,
                          onTap: () => setState(() {
                            _amountController.text = amount.toStringAsFixed(0);
                          }),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  PremiumTextField(
                    label: 'Custom amount',
                    controller: _amountController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) return 'Enter an amount.';
                      final parsed = double.tryParse(value.trim());
                      if (parsed == null || parsed <= 0) return 'Enter a valid amount.';
                      return null;
                    },
                    suffixIcon: const Padding(
                      padding: EdgeInsets.only(right: 12, top: 14),
                      child: Text('USD', style: AppTextStyles.bodyMuted),
                    ),
                  ),
                  const SizedBox(height: 20),
                  PremiumTextField(label: 'Note (optional)', controller: _noteController),
                  if (_errorMessage != null) ...[
                    const SizedBox(height: 16),
                    _ErrorText(message: _errorMessage!),
                  ],
                  const SizedBox(height: 32),
                  Obx(() => PremiumButton(
                        label: 'Add Funds',
                        isLoading: accountController.isSubmitting.value,
                        onPressed: accounts.isEmpty
                            ? null
                            : () => _submit(accountController, authController, accounts, targetType),
                      )),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }

  Future<void> _submit(
    AccountController accountController,
    AuthController authController,
    List<Account> accounts,
    AccountType targetType,
  ) async {
    setState(() => _errorMessage = null);
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final userId = authController.currentUser.value?.id;
    if (userId == null) return;

    final amount = double.parse(_amountController.text.trim());
    final note = _noteController.text.trim().isEmpty ? null : _noteController.text.trim();
    final account = accounts.firstWhere((a) => a.type == targetType);

    try {
      await accountController.topUp(userId: userId, account: account, amount: amount, note: note);
      if (!mounted) return;
      _amountController.clear();
      _noteController.clear();
      HapticFeedback.mediumImpact();
      await _showSuccess(amount);
    } catch (e) {
      setState(() => _errorMessage = e.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> _showSuccess(double amount) async {
    if (!mounted) return;
    await showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => _TopUpSuccessSheet(amount: amount),
    );
    if (mounted) Navigator.of(context).maybePop();
  }
}

class _TargetChip extends StatelessWidget {
  const _TargetChip({required this.account, required this.isSelected, required this.onTap});

  final Account account;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final label = account.type == AccountType.checking ? 'Checking' : 'Savings';

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.gold.withValues(alpha: 0.12) : AppColors.ivory,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isSelected ? AppColors.gold : AppColors.hairline, width: isSelected ? 1.4 : 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: AppTextStyles.body.copyWith(fontSize: 13, fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            Text('\$${account.balance.toStringAsFixed(2)}', style: AppTextStyles.bodyMuted.copyWith(fontSize: 12)),
          ],
        ),
      ),
    );
  }
}

class _QuickAmountChip extends StatelessWidget {
  const _QuickAmountChip({required this.amount, required this.onTap});

  final double amount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 18),
        decoration: BoxDecoration(
          color: AppColors.ivory,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.hairline),
        ),
        child: Text(
          '\$${amount.toStringAsFixed(0)}',
          style: AppTextStyles.body.copyWith(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.ink),
        ),
      ),
    );
  }
}

class _ErrorText extends StatelessWidget {
  const _ErrorText({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.danger.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.danger.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: AppColors.danger, size: 18),
          const SizedBox(width: 10),
          Expanded(child: Text(message, style: AppTextStyles.bodyMuted.copyWith(color: AppColors.danger))),
        ],
      ),
    );
  }
}

class _TopUpSuccessSheet extends StatelessWidget {
  const _TopUpSuccessSheet({required this.amount});

  final double amount;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          color: AppColors.ivory,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: AppColors.success.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check, color: AppColors.success, size: 30),
            ),
            const SizedBox(height: 16),
            Text('Funds added', style: AppTextStyles.title),
            const SizedBox(height: 8),
            Text(
              '\$${amount.toStringAsFixed(2)} added to your account.',
              style: AppTextStyles.bodyMuted,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text('Done', style: AppTextStyles.body.copyWith(color: AppColors.gold, fontWeight: FontWeight.w600)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
