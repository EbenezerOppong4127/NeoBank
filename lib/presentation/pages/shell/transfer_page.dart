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

enum _TransferMode { ownAccounts, external }

/// Full transfer flow: move money between the user's own accounts, or send
/// to an external recipient (debits the source account only, since this
/// demo has no other user to credit).
class TransferPage extends StatefulWidget {
  const TransferPage({super.key});

  @override
  State<TransferPage> createState() => _TransferPageState();
}

class _TransferPageState extends State<TransferPage> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  final _recipientNameController = TextEditingController();
  final _recipientAccountController = TextEditingController();

  _TransferMode _mode = _TransferMode.ownAccounts;
  AccountType? _fromType;
  AccountType? _toType;
  String? _errorMessage;

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    _recipientNameController.dispose();
    _recipientAccountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accountController = Get.find<AccountController>();
    final authController = Get.find<AuthController>();

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        title: const Text('Transfer'),
        backgroundColor: AppColors.cream,
        elevation: 0,
      ),
      body: Obx(() {
        final accounts = accountController.accounts;
        if (accounts.length < 2 && _mode == _TransferMode.ownAccounts) {
          _mode = _TransferMode.external;
        }

        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _ModeSelector(
                    mode: _mode,
                    canUseOwnAccounts: accounts.length >= 2,
                    onChanged: (mode) => setState(() {
                      _mode = mode;
                      _errorMessage = null;
                    }),
                  ),
                  const SizedBox(height: 28),
                  if (_mode == _TransferMode.ownAccounts)
                    _OwnAccountsForm(
                      accounts: accounts,
                      fromType: _fromType ?? accounts.first.type,
                      toType: _toType ??
                          (accounts.length > 1
                              ? accounts.firstWhere((a) => a.type != (_fromType ?? accounts.first.type)).type
                              : accounts.first.type),
                      onFromChanged: (type) => setState(() => _fromType = type),
                      onToChanged: (type) => setState(() => _toType = type),
                    )
                  else
                    _ExternalRecipientForm(
                      accounts: accounts,
                      fromType: _fromType ?? (accounts.isNotEmpty ? accounts.first.type : AccountType.checking),
                      onFromChanged: (type) => setState(() => _fromType = type),
                      nameController: _recipientNameController,
                      accountController: _recipientAccountController,
                    ),
                  const SizedBox(height: 20),
                  PremiumTextField(
                    label: 'Amount',
                    controller: _amountController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    validator: _validateAmount,
                    suffixIcon: const Padding(
                      padding: EdgeInsets.only(right: 12, top: 14),
                      child: Text('USD', style: AppTextStyles.bodyMuted),
                    ),
                  ),
                  const SizedBox(height: 20),
                  PremiumTextField(
                    label: 'Note (optional)',
                    controller: _noteController,
                  ),
                  const SizedBox(height: 20),
                  _EstimateCard(mode: _mode, amountController: _amountController),
                  if (_errorMessage != null) ...[
                    const SizedBox(height: 16),
                    _ErrorBanner(message: _errorMessage!),
                  ],
                  const SizedBox(height: 32),
                  Obx(() => PremiumButton(
                        label: 'Review & Send',
                        isLoading: accountController.isSubmitting.value,
                        onPressed: accounts.isEmpty
                            ? null
                            : () => _submit(accountController, authController, accounts),
                      )),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }

  String? _validateAmount(String? value) {
    if (value == null || value.trim().isEmpty) return 'Enter an amount.';
    final parsed = double.tryParse(value.trim());
    if (parsed == null || parsed <= 0) return 'Enter a valid amount.';
    return null;
  }

  Future<void> _submit(
    AccountController accountController,
    AuthController authController,
    List<Account> accounts,
  ) async {
    setState(() => _errorMessage = null);
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final userId = authController.currentUser.value?.id;
    if (userId == null) return;

    final amount = double.parse(_amountController.text.trim());
    final note = _noteController.text.trim().isEmpty ? null : _noteController.text.trim();

    try {
      if (_mode == _TransferMode.ownAccounts) {
        final fromType = _fromType ?? accounts.first.type;
        final toType = _toType ?? accounts.last.type;
        final from = accounts.firstWhere((a) => a.type == fromType);
        final to = accounts.firstWhere((a) => a.type == toType);

        if (from.id == to.id) {
          setState(() => _errorMessage = 'Choose two different accounts.');
          return;
        }

        await accountController.transferBetweenOwnAccounts(
          userId: userId,
          from: from,
          to: to,
          amount: amount,
          note: note,
        );
      } else {
        final fromType = _fromType ?? accounts.first.type;
        final from = accounts.firstWhere((a) => a.type == fromType);
        final name = _recipientNameController.text.trim();
        final accountNumber = _recipientAccountController.text.trim();

        if (name.isEmpty) {
          setState(() => _errorMessage = 'Enter a recipient name.');
          return;
        }
        if (accountNumber.length < 6) {
          setState(() => _errorMessage = 'Enter a valid recipient account number.');
          return;
        }

        await accountController.transferToExternalRecipient(
          userId: userId,
          from: from,
          amount: amount,
          recipientName: name,
          recipientAccountNumber: accountNumber,
          note: note,
        );
      }

      if (!mounted) return;
      _amountController.clear();
      _noteController.clear();
      _recipientNameController.clear();
      _recipientAccountController.clear();
      HapticFeedback.mediumImpact();
      await _showSuccess(amount);
    } catch (e) {
      setState(() => _errorMessage = _friendlyError(e));
    }
  }

  String _friendlyError(Object e) {
    final message = e.toString();
    return message.replaceFirst('Exception: ', '');
  }

  Future<void> _showSuccess(double amount) async {
    if (!mounted) return;
    final isExternal = _mode == _TransferMode.external;
    await showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => _SuccessSheet(amount: amount, isExternal: isExternal),
    );
    if (mounted) Navigator.of(context).maybePop();
  }
}

/// Simulated processing fee and settlement time for external transfers,
/// mirroring what a real payments rail would quote (instant/free for
/// transfers between the user's own accounts).
class _TransferEstimate {
  const _TransferEstimate({required this.fee, required this.etaLabel});

  final double fee;
  final String etaLabel;

  static _TransferEstimate forExternal(double amount) {
    final fee = (amount * 0.015).clamp(0.25, 15.0);
    return _TransferEstimate(fee: fee, etaLabel: 'Arrives within 1 business day');
  }

  static const instant = _TransferEstimate(fee: 0, etaLabel: 'Instant');
}

class _ModeSelector extends StatelessWidget {
  const _ModeSelector({
    required this.mode,
    required this.canUseOwnAccounts,
    required this.onChanged,
  });

  final _TransferMode mode;
  final bool canUseOwnAccounts;
  final ValueChanged<_TransferMode> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.ivory,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.hairline),
      ),
      child: Row(
        children: [
          Expanded(
            child: _ModeTab(
              label: 'My Accounts',
              isActive: mode == _TransferMode.ownAccounts,
              enabled: canUseOwnAccounts,
              onTap: () => onChanged(_TransferMode.ownAccounts),
            ),
          ),
          Expanded(
            child: _ModeTab(
              label: 'Someone Else',
              isActive: mode == _TransferMode.external,
              enabled: true,
              onTap: () => onChanged(_TransferMode.external),
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeTab extends StatelessWidget {
  const _ModeTab({
    required this.label,
    required this.isActive,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final bool isActive;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isActive ? AppColors.ink : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: AppTextStyles.body.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: enabled
                ? (isActive ? AppColors.ivory : AppColors.ink)
                : AppColors.muted.withValues(alpha: 0.5),
          ),
        ),
      ),
    );
  }
}

class _OwnAccountsForm extends StatelessWidget {
  const _OwnAccountsForm({
    required this.accounts,
    required this.fromType,
    required this.toType,
    required this.onFromChanged,
    required this.onToChanged,
  });

  final List<Account> accounts;
  final AccountType fromType;
  final AccountType toType;
  final ValueChanged<AccountType> onFromChanged;
  final ValueChanged<AccountType> onToChanged;

  @override
  Widget build(BuildContext context) {
    if (accounts.length < 2) {
      return const _EmptyAccountsNotice();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('FROM', style: AppTextStyles.label),
        const SizedBox(height: 8),
        _AccountPicker(
          accounts: accounts,
          selected: fromType,
          onChanged: (type) {
            onFromChanged(type);
            if (type == toType) {
              final other = accounts.firstWhere((a) => a.type != type, orElse: () => accounts.first);
              onToChanged(other.type);
            }
          },
        ),
        const SizedBox(height: 8),
        const Center(child: Icon(Icons.arrow_downward, color: AppColors.gold, size: 18)),
        const SizedBox(height: 8),
        Text('TO', style: AppTextStyles.label),
        const SizedBox(height: 8),
        _AccountPicker(
          accounts: accounts,
          selected: toType,
          onChanged: onToChanged,
        ),
      ],
    );
  }
}

class _AccountPicker extends StatelessWidget {
  const _AccountPicker({
    required this.accounts,
    required this.selected,
    required this.onChanged,
  });

  final List<Account> accounts;
  final AccountType selected;
  final ValueChanged<AccountType> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final account in accounts) ...[
          Expanded(
            child: _AccountChip(
              account: account,
              isSelected: account.type == selected,
              onTap: () => onChanged(account.type),
            ),
          ),
          if (account != accounts.last) const SizedBox(width: 12),
        ],
      ],
    );
  }
}

class _AccountChip extends StatelessWidget {
  const _AccountChip({
    required this.account,
    required this.isSelected,
    required this.onTap,
  });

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
            Text(
              '\$${account.balance.toStringAsFixed(2)}',
              style: AppTextStyles.bodyMuted.copyWith(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExternalRecipientForm extends StatelessWidget {
  const _ExternalRecipientForm({
    required this.accounts,
    required this.fromType,
    required this.onFromChanged,
    required this.nameController,
    required this.accountController,
  });

  final List<Account> accounts;
  final AccountType fromType;
  final ValueChanged<AccountType> onFromChanged;
  final TextEditingController nameController;
  final TextEditingController accountController;

  @override
  Widget build(BuildContext context) {
    if (accounts.isEmpty) {
      return const _EmptyAccountsNotice();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('FROM', style: AppTextStyles.label),
        const SizedBox(height: 8),
        _AccountPicker(accounts: accounts, selected: fromType, onChanged: onFromChanged),
        const SizedBox(height: 20),
        PremiumTextField(label: 'Recipient name', controller: nameController),
        const SizedBox(height: 20),
        PremiumTextField(
          label: 'Recipient account number',
          controller: accountController,
          keyboardType: TextInputType.number,
        ),
      ],
    );
  }
}

class _EmptyAccountsNotice extends StatelessWidget {
  const _EmptyAccountsNotice();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.ivory,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.hairline),
      ),
      child: Text(
        'No accounts available to transfer from yet.',
        style: AppTextStyles.bodyMuted,
      ),
    );
  }
}

class _EstimateCard extends StatefulWidget {
  const _EstimateCard({required this.mode, required this.amountController});

  final _TransferMode mode;
  final TextEditingController amountController;

  @override
  State<_EstimateCard> createState() => _EstimateCardState();
}

class _EstimateCardState extends State<_EstimateCard> {
  @override
  void initState() {
    super.initState();
    widget.amountController.addListener(_onAmountChanged);
  }

  @override
  void dispose() {
    widget.amountController.removeListener(_onAmountChanged);
    super.dispose();
  }

  void _onAmountChanged() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final amount = double.tryParse(widget.amountController.text.trim()) ?? 0;
    final isExternal = widget.mode == _TransferMode.external;
    final estimate = isExternal ? _TransferEstimate.forExternal(amount) : _TransferEstimate.instant;
    final total = amount + estimate.fee;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.gold.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.25)),
      ),
      child: Column(
        children: [
          _EstimateRow(label: 'Processing fee', value: estimate.fee == 0 ? 'Free' : '\$${estimate.fee.toStringAsFixed(2)}'),
          const SizedBox(height: 8),
          _EstimateRow(label: 'Estimated arrival', value: estimate.etaLabel),
          if (amount > 0) ...[
            const SizedBox(height: 8),
            const Divider(height: 1, color: AppColors.hairline),
            const SizedBox(height: 8),
            _EstimateRow(
              label: 'Total debited',
              value: '\$${total.toStringAsFixed(2)}',
              emphasize: true,
            ),
          ],
        ],
      ),
    );
  }
}

class _EstimateRow extends StatelessWidget {
  const _EstimateRow({required this.label, required this.value, this.emphasize = false});

  final String label;
  final String value;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTextStyles.bodyMuted.copyWith(fontSize: 13)),
        Text(
          value,
          style: emphasize
              ? AppTextStyles.body.copyWith(fontSize: 14, fontWeight: FontWeight.w700)
              : AppTextStyles.body.copyWith(fontSize: 13, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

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
          Expanded(
            child: Text(
              message,
              style: AppTextStyles.bodyMuted.copyWith(color: AppColors.danger),
            ),
          ),
        ],
      ),
    );
  }
}

class _SuccessSheet extends StatelessWidget {
  const _SuccessSheet({required this.amount, this.isExternal = false});

  final double amount;
  final bool isExternal;

  @override
  Widget build(BuildContext context) {
    final estimate = isExternal ? _TransferEstimate.forExternal(amount) : _TransferEstimate.instant;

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
            Text('Transfer complete', style: AppTextStyles.title),
            const SizedBox(height: 8),
            Text(
              '\$${amount.toStringAsFixed(2)} sent successfully.',
              style: AppTextStyles.bodyMuted,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              estimate.etaLabel,
              style: AppTextStyles.bodyMuted.copyWith(color: AppColors.gold, fontWeight: FontWeight.w600),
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
