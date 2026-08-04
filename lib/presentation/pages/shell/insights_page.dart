import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../domain/entities/transaction.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/ledger_controller.dart';

/// Spending analytics: category breakdown donut chart, top categories list,
/// and a monthly budget progress bar derived from this month's debits.
class InsightsPage extends StatefulWidget {
  const InsightsPage({super.key});

  @override
  State<InsightsPage> createState() => _InsightsPageState();
}

class _InsightsPageState extends State<InsightsPage> {
  static const double _monthlyBudget = 1200.0;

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
        title: const Text('Insights'),
        backgroundColor: AppColors.cream,
        elevation: 0,
      ),
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.gold,
          onRefresh: () async => _load(),
          child: Obx(() {
            if (ledgerController.isLoading.value && ledgerController.transactions.isEmpty) {
              return const _InsightsSkeleton();
            }

            final now = DateTime.now();
            final monthTransactions = ledgerController.transactions.where(
              (t) => t.createdAt.year == now.year && t.createdAt.month == now.month,
            );
            final spending = monthTransactions.where((t) => !t.isCredit).toList();

            if (spending.isEmpty) {
              return LayoutBuilder(
                builder: (context, constraints) => SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: constraints.maxHeight),
                    child: const _EmptyInsights(),
                  ),
                ),
              );
            }

            final categories = _categorize(spending);
            final totalSpent = categories.fold<double>(0, (sum, c) => sum + c.amount);

            return ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
              children: [
                Text('This Month', style: AppTextStyles.label),
                const SizedBox(height: 16),
                _BudgetCard(spent: totalSpent, budget: _monthlyBudget),
                const SizedBox(height: 28),
                Text('Spending by Category', style: AppTextStyles.label),
                const SizedBox(height: 16),
                Center(
                  child: _DonutChart(categories: categories, total: totalSpent),
                ),
                const SizedBox(height: 28),
                for (final category in categories) ...[
                  _CategoryTile(category: category, total: totalSpent),
                  const SizedBox(height: 10),
                ],
              ],
            );
          }),
        ),
      ),
    );
  }

  List<_Category> _categorize(List<Transaction> spending) {
    final buckets = <String, double>{};
    for (final t in spending) {
      final key = _categoryFor(t);
      buckets[key] = (buckets[key] ?? 0) + t.amount;
    }
    final list = buckets.entries.map((e) => _Category(e.key, e.value)).toList();
    list.sort((a, b) => b.amount.compareTo(a.amount));
    return list;
  }

  String _categoryFor(Transaction t) {
    final text = '${t.note ?? ''} ${t.counterpartyName ?? ''}'.toLowerCase();
    if (t.type == TransactionType.transferOut) return 'Internal Transfer';
    if (text.contains('grocer') || text.contains('market') || text.contains('food')) return 'Groceries';
    if (text.contains('electric') || text.contains('internet') || text.contains('bill') || text.contains('isp')) {
      return 'Bills & Utilities';
    }
    if (text.contains('gas') || text.contains('fuel')) return 'Transport';
    if (text.contains('coffee') || text.contains('stream') || text.contains('subscription')) return 'Subscriptions';
    return 'Other';
  }
}

class _Category {
  const _Category(this.label, this.amount);
  final String label;
  final double amount;
}

const _categoryColors = [
  AppColors.gold,
  AppColors.ink,
  AppColors.success,
  AppColors.danger,
  Color(0xFF6B7280),
  Color(0xFF8E6FB0),
];

class _BudgetCard extends StatelessWidget {
  const _BudgetCard({required this.spent, required this.budget});

  final double spent;
  final double budget;

  @override
  Widget build(BuildContext context) {
    final ratio = (spent / budget).clamp(0.0, 1.0);
    final isOverBudget = spent > budget;
    final remaining = budget - spent;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.ivory,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('\$${spent.toStringAsFixed(2)}', style: AppTextStyles.headline.copyWith(fontSize: 26)),
              const SizedBox(width: 6),
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text('of \$${budget.toStringAsFixed(0)} budget', style: AppTextStyles.bodyMuted),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 10,
              backgroundColor: AppColors.hairline,
              valueColor: AlwaysStoppedAnimation(isOverBudget ? AppColors.danger : AppColors.gold),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            isOverBudget
                ? '\$${(-remaining).toStringAsFixed(2)} over budget this month'
                : '\$${remaining.toStringAsFixed(2)} left this month',
            style: AppTextStyles.bodyMuted.copyWith(
              color: isOverBudget ? AppColors.danger : AppColors.muted,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _DonutChart extends StatelessWidget {
  const _DonutChart({required this.categories, required this.total});

  final List<_Category> categories;
  final double total;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 180,
      height: 180,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: const Size(180, 180),
            painter: _DonutPainter(categories: categories, total: total),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('\$${total.toStringAsFixed(0)}', style: AppTextStyles.title),
              Text('spent', style: AppTextStyles.bodyMuted.copyWith(fontSize: 12)),
            ],
          ),
        ],
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  _DonutPainter({required this.categories, required this.total});

  final List<_Category> categories;
  final double total;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    const strokeWidth = 22.0;
    var startAngle = -math.pi / 2;

    for (var i = 0; i < categories.length; i++) {
      final sweep = total == 0 ? 0.0 : (categories[i].amount / total) * 2 * math.pi;
      final paint = Paint()
        ..color = _categoryColors[i % _categoryColors.length]
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.butt;

      canvas.drawArc(
        rect.deflate(strokeWidth / 2),
        startAngle,
        sweep,
        false,
        paint,
      );
      startAngle += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) =>
      oldDelegate.categories != categories || oldDelegate.total != total;
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({required this.category, required this.total});

  final _Category category;
  final double total;

  @override
  Widget build(BuildContext context) {
    final index = _sortedIndex();
    final color = _categoryColors[index % _categoryColors.length];
    final percentage = total == 0 ? 0 : (category.amount / total * 100);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.ivory,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.hairline),
      ),
      child: Row(
        children: [
          Container(width: 12, height: 12, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(category.label, style: AppTextStyles.body.copyWith(fontSize: 14, fontWeight: FontWeight.w600)),
          ),
          Text('${percentage.toStringAsFixed(0)}%', style: AppTextStyles.bodyMuted.copyWith(fontSize: 12)),
          const SizedBox(width: 10),
          Text('\$${category.amount.toStringAsFixed(2)}', style: AppTextStyles.ledgerAmount.copyWith(fontSize: 14)),
        ],
      ),
    );
  }

  int _sortedIndex() {
    // Stable index based on label hash keeps colors consistent across rebuilds.
    return category.label.hashCode.abs();
  }
}

class _EmptyInsights extends StatelessWidget {
  const _EmptyInsights();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.insights_outlined, size: 40, color: AppColors.gold),
            const SizedBox(height: 16),
            Text('No spending this month yet', style: AppTextStyles.title),
            const SizedBox(height: 8),
            Text(
              'Your spending breakdown will appear here once you make transactions.',
              style: AppTextStyles.bodyMuted,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _InsightsSkeleton extends StatelessWidget {
  const _InsightsSkeleton();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
      children: [
        Container(
          height: 120,
          decoration: BoxDecoration(
            color: AppColors.hairline.withValues(alpha: 0.4),
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        const SizedBox(height: 28),
        Center(
          child: Container(
            width: 180,
            height: 180,
            decoration: BoxDecoration(
              color: AppColors.hairline.withValues(alpha: 0.4),
              shape: BoxShape.circle,
            ),
          ),
        ),
      ],
    );
  }
}
