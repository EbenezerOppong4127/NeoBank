import 'dart:math';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../controllers/auth_controller.dart';
import '../../../widgets/premium_button.dart';
import '../../../widgets/premium_text_field.dart';

/// Support request form. Submitting generates a ticket reference the user
/// can quote when following up — there is no live support backend in this
/// demo, so the "sent" confirmation is the end of the flow.
class ContactSupportPage extends StatefulWidget {
  const ContactSupportPage({super.key});

  @override
  State<ContactSupportPage> createState() => _ContactSupportPageState();
}

class _ContactSupportPageState extends State<ContactSupportPage> {
  final _formKey = GlobalKey<FormState>();
  final _subjectController = TextEditingController();
  final _messageController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _subjectController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = Get.find<AuthController>().currentUser.value;

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        title: const Text('Contact Support'),
        backgroundColor: AppColors.cream,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'We typically respond within one business day.',
                  style: AppTextStyles.bodyMuted,
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.ivory,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.hairline),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.person_outline, size: 18, color: AppColors.gold),
                      const SizedBox(width: 10),
                      Text(user?.email ?? 'guest', style: AppTextStyles.bodyMuted),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                PremiumTextField(
                  label: 'Subject',
                  controller: _subjectController,
                  validator: (value) => (value == null || value.trim().isEmpty) ? 'Enter a subject.' : null,
                ),
                const SizedBox(height: 20),
                _MessageField(controller: _messageController),
                const SizedBox(height: 32),
                PremiumButton(
                  label: 'Send Message',
                  isLoading: _isSubmitting,
                  onPressed: _submit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isSubmitting = true);
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;
    setState(() => _isSubmitting = false);

    final ticket = _generateTicketId();
    await showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => _TicketSheet(ticketId: ticket),
    );
    if (mounted) Navigator.of(context).maybePop();
  }

  String _generateTicketId() {
    final random = Random();
    final digits = List.generate(6, (_) => random.nextInt(10)).join();
    return 'NB-$digits';
  }
}

class _MessageField extends StatelessWidget {
  const _MessageField({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('MESSAGE', style: AppTextStyles.label),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          maxLines: 5,
          style: AppTextStyles.body.copyWith(color: AppColors.ink),
          validator: (value) => (value == null || value.trim().isEmpty) ? 'Describe your issue.' : null,
          decoration: const InputDecoration(hintText: 'Tell us what\'s going on…'),
        ),
      ],
    );
  }
}

class _TicketSheet extends StatelessWidget {
  const _TicketSheet({required this.ticketId});

  final String ticketId;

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
            Text('Message sent', style: AppTextStyles.title),
            const SizedBox(height: 8),
            Text(
              'Reference $ticketId. Our team will reach out to your registered email.',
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
