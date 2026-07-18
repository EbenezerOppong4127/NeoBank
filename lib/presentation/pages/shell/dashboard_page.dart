import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../widgets/masked_account_text.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(title: const Text('Dashboard')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Total Net Worth', style: AppTextStyles.label),
              const SizedBox(height: 8),
              Text('\$0.00', style: AppTextStyles.display),
              const SizedBox(height: 28),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: AppColors.inkGradient,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'CHECKING',
                      style: AppTextStyles.label.copyWith(color: AppColors.goldLight),
                    ),
                    const SizedBox(height: 12),
                    const MaskedAccountText(accountNumber: '400128340091'),
                    const SizedBox(height: 20),
                    Text(
                      '\$0.00',
                      style: AppTextStyles.headline.copyWith(color: AppColors.ivory),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.ivory,
                  border: Border.all(color: AppColors.hairline),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('SAVINGS', style: AppTextStyles.label),
                    const SizedBox(height: 12),
                    const MaskedAccountText(accountNumber: '400128340092'),
                    const SizedBox(height: 20),
                    Text('\$0.00', style: AppTextStyles.headline),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
