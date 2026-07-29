import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';

class _Section {
  const _Section(this.title, this.body);
  final String title;
  final String body;
}

const _sections = [
  _Section(
    'Acceptance of terms',
    'By creating a NeoBank account you agree to these terms. NeoBank is a demonstration banking application; all balances, transfers, and account data exist locally on your device and are not connected to any real financial institution.',
  ),
  _Section(
    'Account data',
    'Your name, email, and password (stored as a salted hash) are kept in a local database on this device. No data is transmitted to external servers.',
  ),
  _Section(
    'Transactions',
    'Transfers, top-ups, and ledger entries created in this app are simulated for demonstration purposes and do not move real money.',
  ),
  _Section(
    'Your responsibilities',
    'Keep your device secure and your password confidential. You are responsible for any activity that occurs through your local session.',
  ),
  _Section(
    'Changes to these terms',
    'We may update these terms as the app evolves. Continued use after an update constitutes acceptance of the revised terms.',
  ),
];

class TermsPrivacyPage extends StatelessWidget {
  const TermsPrivacyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        title: const Text('Terms & Privacy'),
        backgroundColor: AppColors.cream,
        elevation: 0,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
          children: [
            Text('Last updated July 2026', style: AppTextStyles.bodyMuted),
            const SizedBox(height: 20),
            for (final section in _sections) ...[
              Text(section.title, style: AppTextStyles.title.copyWith(fontSize: 17)),
              const SizedBox(height: 8),
              Text(section.body, style: AppTextStyles.body.copyWith(color: AppColors.charcoal)),
              const SizedBox(height: 22),
            ],
          ],
        ),
      ),
    );
  }
}
