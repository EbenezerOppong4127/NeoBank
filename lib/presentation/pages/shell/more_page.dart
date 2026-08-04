import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../data/datasources/local/settings_service.dart';
import '../../controllers/auth_controller.dart';
import '../../widgets/pwa_install_button.dart';
import '../auth/login_page.dart';
import 'more/change_password_page.dart';
import 'more/contact_support_page.dart';
import 'more/help_center_page.dart';
import 'more/manage_devices_page.dart';
import 'more/terms_privacy_page.dart';

/// Secondary settings/support hub. Identity and sign-out live on the
/// Profile tab; this page hosts everything else a real banking app
/// would surface (security, support, legal, app info).
class MorePage extends StatefulWidget {
  const MorePage({super.key});

  @override
  State<MorePage> createState() => _MorePageState();
}

class _MorePageState extends State<MorePage> {
  final _settingsService = SettingsService.instance;
  bool _biometricEnabled = false;
  bool _loadingBiometric = true;

  @override
  void initState() {
    super.initState();
    _loadBiometricSetting();
  }

  Future<void> _loadBiometricSetting() async {
    final enabled = await _settingsService.isBiometricEnabled();
    if (!mounted) return;
    setState(() {
      _biometricEnabled = enabled;
      _loadingBiometric = false;
    });
  }

  Future<void> _toggleBiometric(bool value) async {
    setState(() => _biometricEnabled = value);
    await _settingsService.setBiometricEnabled(value);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(value ? 'Biometric login enabled.' : 'Biometric login disabled.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        title: const Text('More'),
        backgroundColor: AppColors.cream,
        elevation: 0,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
          children: [
            Text('SECURITY', style: AppTextStyles.label),
            const SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(
                color: AppColors.ivory,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.hairline),
              ),
              child: Column(
                children: [
                  _MenuTile(
                    icon: Icons.lock_outline,
                    label: 'Change password',
                    onTap: () => Get.to(() => const ChangePasswordPage()),
                  ),
                  const Divider(height: 1, color: AppColors.hairline, indent: 52),
                  _SwitchTile(
                    icon: Icons.fingerprint,
                    label: 'Biometric login',
                    value: _biometricEnabled,
                    enabled: !_loadingBiometric,
                    onChanged: _toggleBiometric,
                  ),
                  const Divider(height: 1, color: AppColors.hairline, indent: 52),
                  _MenuTile(
                    icon: Icons.devices_other_outlined,
                    label: 'Manage devices',
                    onTap: () => Get.to(() => const ManageDevicesPage()),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            Text('SUPPORT', style: AppTextStyles.label),
            const SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(
                color: AppColors.ivory,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.hairline),
              ),
              child: Column(
                children: [
                  _MenuTile(
                    icon: Icons.help_outline,
                    label: 'Help center',
                    onTap: () => Get.to(() => const HelpCenterPage()),
                  ),
                  const Divider(height: 1, color: AppColors.hairline, indent: 52),
                  _MenuTile(
                    icon: Icons.chat_bubble_outline,
                    label: 'Contact support',
                    onTap: () => Get.to(() => const ContactSupportPage()),
                  ),
                  const Divider(height: 1, color: AppColors.hairline, indent: 52),
                  _MenuTile(
                    icon: Icons.description_outlined,
                    label: 'Terms & privacy',
                    onTap: () => Get.to(() => const TermsPrivacyPage()),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            Text('APP', style: AppTextStyles.label),
            const SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(
                color: AppColors.ivory,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.hairline),
              ),
              child: const PwaInstallButton(),
            ),
            const SizedBox(height: 28),
            Text('ACCOUNT', style: AppTextStyles.label),
            const SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(
                color: AppColors.ivory,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.hairline),
              ),
              child: _MenuTile(
                icon: Icons.logout,
                label: 'Sign out',
                isDestructive: true,
                onTap: () => _signOut(context),
              ),
            ),
            const SizedBox(height: 28),
            Center(
              child: Text('NeoBank · v1.0.0', style: AppTextStyles.bodyMuted.copyWith(fontSize: 12)),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _signOut(BuildContext context) async {
    await Get.find<AuthController>().logout();
    Get.offAll(() => const LoginPage());
  }
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isDestructive = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isDestructive;

  @override
  Widget build(BuildContext context) {
    final color = isDestructive ? AppColors.danger : AppColors.ink;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(icon, size: 20, color: isDestructive ? AppColors.danger : AppColors.gold),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                label,
                style: AppTextStyles.body.copyWith(fontSize: 14, fontWeight: FontWeight.w600, color: color),
              ),
            ),
            if (!isDestructive) const Icon(Icons.chevron_right, size: 18, color: AppColors.muted),
          ],
        ),
      ),
    );
  }
}

class _SwitchTile extends StatelessWidget {
  const _SwitchTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.enabled,
    required this.onChanged,
  });

  final IconData icon;
  final String label;
  final bool value;
  final bool enabled;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.gold),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              label,
              style: AppTextStyles.body.copyWith(fontSize: 14, fontWeight: FontWeight.w600),
            ),
          ),
          Switch(
            value: value,
            onChanged: enabled ? onChanged : null,
            activeColor: AppColors.gold,
          ),
        ],
      ),
    );
  }
}
