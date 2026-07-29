import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';

class _Faq {
  const _Faq(this.question, this.answer);
  final String question;
  final String answer;
}

const _faqs = [
  _Faq(
    'How do I transfer money between my accounts?',
    'Go to the Transfer tab, choose "My Accounts", pick a source and destination account, enter an amount, and confirm. The transfer is instant.',
  ),
  _Faq(
    'How do I send money to someone else?',
    'On the Transfer screen, switch to "Someone Else", enter the recipient\'s name and account number, then confirm the amount.',
  ),
  _Faq(
    'How do I add funds to my account?',
    'Use "Top up" from the dashboard\'s quick actions, choose the account to credit, pick a quick amount or enter a custom one, then confirm.',
  ),
  _Faq(
    'Where can I see my transaction history?',
    'The Ledger tab lists every transfer and top-up, grouped by date, with credits shown in green and debits in red.',
  ),
  _Faq(
    'Is my account information secure?',
    'Account numbers are masked by default. Tap the eye icon next to any account number to reveal it temporarily.',
  ),
  _Faq(
    'How do I change my password?',
    'Go to More → Security → Change password, and enter your current and new password.',
  ),
];

class HelpCenterPage extends StatefulWidget {
  const HelpCenterPage({super.key});

  @override
  State<HelpCenterPage> createState() => _HelpCenterPageState();
}

class _HelpCenterPageState extends State<HelpCenterPage> {
  int? _expandedIndex;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        title: const Text('Help Center'),
        backgroundColor: AppColors.cream,
        elevation: 0,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
          children: [
            Text('FREQUENTLY ASKED QUESTIONS', style: AppTextStyles.label),
            const SizedBox(height: 12),
            for (var i = 0; i < _faqs.length; i++) ...[
              _FaqTile(
                faq: _faqs[i],
                isExpanded: _expandedIndex == i,
                onTap: () => setState(() => _expandedIndex = _expandedIndex == i ? null : i),
              ),
              const SizedBox(height: 10),
            ],
          ],
        ),
      ),
    );
  }
}

class _FaqTile extends StatelessWidget {
  const _FaqTile({required this.faq, required this.isExpanded, required this.onTap});

  final _Faq faq;
  final bool isExpanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.ivory,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      faq.question,
                      style: AppTextStyles.body.copyWith(fontSize: 14, fontWeight: FontWeight.w600),
                    ),
                  ),
                  AnimatedRotation(
                    turns: isExpanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 180),
                    child: const Icon(Icons.keyboard_arrow_down, color: AppColors.gold),
                  ),
                ],
              ),
            ),
          ),
          AnimatedCrossFade(
            firstChild: const SizedBox(width: double.infinity),
            secondChild: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Text(faq.answer, style: AppTextStyles.bodyMuted),
            ),
            crossFadeState: isExpanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 180),
            sizeCurve: Curves.easeOut,
          ),
        ],
      ),
    );
  }
}
