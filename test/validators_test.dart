import 'package:flutter_test/flutter_test.dart';
import 'package:neobanks/core/utils/validators.dart';

void main() {
  group('Validators', () {
    test('name validator', () {
      expect(Validators.name(null), isNotNull);
      expect(Validators.name(''), isNotNull);
      expect(Validators.name('A'), isNotNull);
      expect(Validators.name('John Doe'), isNull);
    });

    test('email validator', () {
      expect(Validators.email(null), isNotNull);
      expect(Validators.email(''), isNotNull);
      expect(Validators.email('not-an-email'), isNotNull);
      expect(Validators.email('user@example.com'), isNull);
    });

    test('password validator', () {
      expect(Validators.password(null), isNotNull);
      expect(Validators.password(''), isNotNull);
      expect(Validators.password('12345'), isNotNull);
      expect(Validators.password('123456'), isNull);
    });

    test('confirmPassword validator', () {
      expect(Validators.confirmPassword(null, 'abc'), isNotNull);
      expect(Validators.confirmPassword('', 'abc'), isNotNull);
      expect(Validators.confirmPassword('mismatch', 'abc'), isNotNull);
      expect(Validators.confirmPassword('abc', 'abc'), isNull);
    });
  });
}
