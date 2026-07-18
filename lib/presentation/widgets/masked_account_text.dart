import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/utils/account_masker.dart';

class MaskedAccountText extends StatefulWidget {
  const MaskedAccountText({super.key, required this.accountNumber});

  final String accountNumber;

  @override
  State<MaskedAccountText> createState() => _MaskedAccountTextState();
}

class _MaskedAccountTextState extends State<MaskedAccountText> {
  bool _revealed = false;

  @override
  Widget build(BuildContext context) {
    final display = _revealed
        ? AccountMasker.reveal(widget.accountNumber)
        : AccountMasker.mask(widget.accountNumber);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(display, style: AppTextStyles.monoAccount),
        const SizedBox(width: 12),
        GestureDetector(
          onTap: () => setState(() => _revealed = !_revealed),
          child: Icon(
            _revealed ? Icons.visibility_off_outlined : Icons.visibility_outlined,
            size: 20,
            color: AppColors.gold,
          ),
        ),
      ],
    );
  }
}
