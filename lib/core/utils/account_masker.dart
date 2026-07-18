/// Masks all but the last 4 digits of an account number, e.g. •••• •••• 4821.
class AccountMasker {
  AccountMasker._();

  static String mask(String accountNumber) {
    final digits = accountNumber.trim();
    if (digits.length <= 4) return digits;

    final lastFour = digits.substring(digits.length - 4);
    final maskedLength = digits.length - 4;
    final groups = <String>[];

    var remaining = maskedLength;
    while (remaining > 0) {
      final groupSize = remaining >= 4 ? 4 : remaining;
      groups.add('•' * groupSize);
      remaining -= groupSize;
    }

    return '${groups.join(' ')} $lastFour'.trim();
  }

  static String reveal(String accountNumber) => accountNumber.trim();
}
