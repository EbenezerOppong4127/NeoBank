import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../controllers/auth_controller.dart';
import '../../widgets/premium_button.dart';
import '../auth/login_page.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthController authController = Get.put(AuthController());

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(title: const Text('Profile')),
      body: SafeArea(
        child: Scrollbar(
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Obx(() {
                  final user = authController.currentUser.value;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(user?.name ?? 'Guest', style: AppTextStyles.headline),
                      const SizedBox(height: 4),
                      Text(user?.email ?? '', style: AppTextStyles.bodyMuted),
                    ],
                  );
                }),
                const SizedBox(height: 40),
                PremiumButton(
                  label: 'Sign Out',
                  filled: false,
                  onPressed: () async {
                    await authController.logout();
                    Get.offAll(() => const LoginPage());
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    ),
    );
  }
}
