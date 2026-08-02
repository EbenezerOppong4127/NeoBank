import 'package:flutter_test/flutter_test.dart';
import 'package:neobanks/core/utils/password_hasher.dart';

void main() {
  test('hash and verify', () {
    final plain = 'correct horse battery staple';
    final hashed = PasswordHasher.hash(plain);

    expect(hashed, isNotNull);
    expect(hashed, isNot(plain));
    expect(PasswordHasher.verify(plain, hashed), isTrue);
    expect(PasswordHasher.verify('wrong', hashed), isFalse);
  });
}
