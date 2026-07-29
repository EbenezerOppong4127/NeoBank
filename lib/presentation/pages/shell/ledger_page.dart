import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../domain/entities/transaction.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/ledger_controller.dart';

class LedgerPage extends StatefulWidget {
  const LedgerPage({super.key});

  @override
  State<LedgerPage> createState() => _LedgerPageState();
}

class _LedgerPageState extends State<LedgerPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  void _load() {
    final userId = Get.find<AuthController>().currentUser.value?.id;
    if (userId != null) Get.find<LedgerController>().loadTransactions(userId);
  }

  @override
  Widget build(BuildContext context) {
    final ledgerController = Get.find<LedgerController>();

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        title: const Text('Transaction Ledger'),
        backgroundColor: AppColors.cream,
        elevation: 0,
      ),
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.gold,
          onRefresh: () async => _load(),
          child: Obx(() {
            if (ledgerController.isLoading.value && ledgerController.transactions.isEmpty) {
              return const _LedgerSkeleton();
            }

            final transactions = ledgerController.transactions;
            if (transactions.isEmpty) {
              return LayoutBuilder(
                builder: (context, constraints) => SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: constraints.maxHeight),
                    child: const _EmptyLedger(),
                  ),
                ),
              );
            }

            final groups = _groupByDate(transactions);

            return ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
              itemCount: groups.length,
              itemBuilder: (context, index) {
                final group = groups[index];
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.only(top: index == 0 ? 8 : 24, bottom: 10),
                      child: Text(group.label, style: AppTextStyles.label),
                    ),
                    for (final transaction in group.transactions) ...[
                      _TransactionTile(transaction: transaction),
                      if (transaction != group.transactions.last) const SizedBox(height: 10),
                    ],
                  ],
                );
              },
            );
          }),
        ),
      ),
    );
  }

  List<_TransactionGroup> _groupByDate(List<Transaction> transactions) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));

    final buckets = <String, List<Transaction>>{};
    for (final transaction in transactions) {
      final date = transaction.createdAt;
      final day = DateTime(date.year, date.month, date.day);
      final label = day == today
          ? 'TODAY'
          : day == yesterday
              ? 'YESTERDAY'
              : _formatDate(date);
      buckets.putIfAbsent(label, () => []).add(transaction);
    }

    return buckets.entries.map((e) => _TransactionGroup(e.key, e.value)).toList();
  }

  String _formatDate(DateTime date) {
    const months = [
      'JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN', 'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC',
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }
}

class _TransactionGroup {
  const _TransactionGroup(this.label, this.transactions);
  final String label;
  final List<Transaction> transactions;
}

class _TransactionTile extends StatelessWidget {
  const _TransactionTile({required this.transaction});

  final Transaction transaction;

  @override
  Widget build(BuildContext context) {
    final isCredit = transaction.isCredit;
    final color = isCredit ? AppColors.success : AppColors.danger;
    final sign = isCredit ? '+' : '-';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.ivory,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.hairline),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.10),
              shape: BoxShape.circle,
            ),
            child: Icon(_iconFor(transaction.type), color: color, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_titleFor(transaction), style: AppTextStyles.body.copyWith(fontSize: 14, fontWeight: FontWeight.w600)),
                const SizedBox(height: 3),
                Text(_subtitleFor(transaction), style: AppTextStyles.bodyMuted.copyWith(fontSize: 12)),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(
            '$sign\$${transaction.amount.toStringAsFixed(2)}',
            style: AppTextStyles.ledgerAmount.copyWith(color: color, fontSize: 15),
          ),
        ],
      ),
    );
  }

  IconData _iconFor(TransactionType type) {
    switch (type) {
      case TransactionType.transferIn:
        return Icons.call_received;
      case TransactionType.transferOut:
        return Icons.call_made;
      case TransactionType.externalTransfer:
        return Icons.north_east;
      case TransactionType.topUp:
        return Icons.add_card_outlined;
    }
  }

  String _titleFor(Transaction transaction) {
    switch (transaction.type) {
      case TransactionType.transferIn:
        return 'Transfer from ${transaction.counterpartyName ?? "account"}';
      case TransactionType.transferOut:
        return 'Transfer to ${transaction.counterpartyName ?? "account"}';
      case TransactionType.externalTransfer:
        return 'Sent to ${transaction.counterpartyName ?? "recipient"}';
      case TransactionType.topUp:
        return 'Top up';
    }
  }

  String _subtitleFor(Transaction transaction) {
    final time = TimeOfDay.fromDateTime(transaction.createdAt);
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    final timeLabel = '$hour:$minute $period';

    if (transaction.note != null && transaction.note!.isNotEmpty) {
      return '${transaction.note} · $timeLabel';
    }
    return timeLabel;
  }
}

class _EmptyLedger extends StatelessWidget {
  const _EmptyLedger();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.receipt_long_outlined, size: 40, color: AppColors.gold),
            const SizedBox(height: 16),
            Text('No transactions yet', style: AppTextStyles.title),
            const SizedBox(height: 8),
            Text(
              'Your transaction history will appear here.',
              style: AppTextStyles.bodyMuted,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _LedgerSkeleton extends StatelessWidget {
  const _LedgerSkeleton();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
      children: [
        for (var i = 0; i < 5; i++) ...[
          Container(
            height: 72,
            decoration: BoxDecoration(
              color: AppColors.hairline.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          if (i != 4) const SizedBox(height: 10),
        ],
      ],
    );
  }
}
