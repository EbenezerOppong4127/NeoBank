import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/utils/pwa_install_service.dart';

/// "Install app" button that surfaces the browser's native PWA install
/// prompt. Hides itself if the app isn't installable (already installed,
/// non-web platform, or the browser hasn't fired the prompt yet).
class PwaInstallButton extends StatefulWidget {
  const PwaInstallButton({super.key, this.outlined = false});

  /// When true, renders as an outlined chip (for use on dark landing
  /// backgrounds); otherwise renders as a filled gold menu tile.
  final bool outlined;

  @override
  State<PwaInstallButton> createState() => _PwaInstallButtonState();
}

class _PwaInstallButtonState extends State<PwaInstallButton> {
  final _service = PwaInstallService.instance;
  bool _installing = false;
  bool _dismissed = false;

  @override
  Widget build(BuildContext context) {
    if (_dismissed || !_service.isAvailable) return const SizedBox.shrink();

    if (widget.outlined) {
      return OutlinedButton.icon(
        onPressed: _installing ? null : _install,
        icon: _installing
            ? const SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.goldLight),
              )
            : const Icon(Icons.install_mobile, size: 18, color: AppColors.goldLight),
        label: Text(
          _installing ? 'Installing…' : 'Install app',
          style: AppTextStyles.button.copyWith(color: AppColors.ivory, fontSize: 13),
        ),
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: AppColors.goldLight, width: 1),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        ),
      );
    }

    return InkWell(
      onTap: _installing ? null : _install,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            _installing
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.gold),
                  )
                : const Icon(Icons.install_mobile, size: 20, color: AppColors.gold),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                'Install app on this device',
                style: AppTextStyles.body.copyWith(fontSize: 14, fontWeight: FontWeight.w600),
              ),
            ),
            const Icon(Icons.chevron_right, size: 18, color: AppColors.muted),
          ],
        ),
      ),
    );
  }

  Future<void> _install() async {
    setState(() => _installing = true);
    final accepted = await _service.promptInstall();
    if (!mounted) return;
    setState(() {
      _installing = false;
      _dismissed = accepted || !_service.isAvailable;
    });
  }
}
