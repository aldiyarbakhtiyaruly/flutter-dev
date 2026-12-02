import 'package:flutter_test/flutter_test.dart';
import 'package:validated_form/validators.dart';

void main() {
  test('email requires a local part, domain, and suffix', () {
    expect(validateEmail(' person@example.com '), isNull);
    expect(validateEmail('person@example'), isNotNull);
    expect(validateEmail('@example.com'), isNotNull);
    expect(validateEmail(null), isNotNull);
  });
}
