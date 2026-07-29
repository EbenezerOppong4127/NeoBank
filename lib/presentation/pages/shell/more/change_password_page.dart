import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/utils/validators.dart';
import '../../../controllers/auth_controller.dart';
import '../../../widgets/premium_button.dart';
import '../../../widgets/premium_text_field.dart';

class ChangePasswordPage extends StatefulWidget {
  const ChangePasswordPage({super.key});

  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _currentController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();
  String? _errorMessage;

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        title: const Text('Change Password'),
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
                  'Choose a strong password you don\'t use elsewhere.',
                  style: AppTextStyles.bodyMuted,
                ),
                const SizedBox(height: 24),
                PremiumTextField(
                  label: 'Current password',
                  controller: _currentController,
                  obscureText: true,
                  validator: (value) =>
                      (value == null || value.isEmpty) ? 'Enter your current password.' : null,
                ),
                const SizedBox(height: 20),
                PremiumTextField(
                  label: 'New password',
                  controller: _newController,
                  obscureText: true,
                  validator: Validators.password,
                ),
                const SizedBox(height: 20),
                PremiumTextField(
                  label: 'Confirm new password',
                  controller: _confirmController,
                  obscureText: true,
                  validator: (value) => Validators.confirmPassword(value, _newController.text),
                ),
                if (_errorMessage != null) ...[
                  const SizedBox(height: 16),
                  Container(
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
                            _errorMessage!,
                            style: AppTextStyles.bodyMuted.copyWith(color: AppColors.danger),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 32),
                Obx(() => PremiumButton(
                      label: 'Update Password',
                      isLoading: authController.isLoading.value,
                      onPressed: () => _submit(authController),
                    )),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _submit(AuthController authController) async {
    setState(() => _errorMessage = null);
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final success = await authController.changePassword(
      currentPassword: _currentController.text,
      newPassword: _newController.text,
    );

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password updated successfully.')),
      );
      Navigator.of(context).maybePop();
    } else {
      setState(() {
        _errorMessage =
            authController.errorMessage.value?.replaceFirst('Exception: ', '') ??
                'Could not update password.';
      });
    }
  }
}
