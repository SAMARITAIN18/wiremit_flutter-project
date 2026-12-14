import 'package:flutter_test/flutter_test.dart';
import 'package:wiremit_mobile/core/validators.dart';

void main() {
  group('Wiremit validators', () {
    test('accepts six digit code except reserved failure code', () {
      expect(WmValidators.validOtp('123456'), isTrue);
      expect(WmValidators.validOtp('000000'), isFalse);
      expect(WmValidators.validOtp('12345'), isFalse);
    });
    test('formats currency with two decimals', () {
      expect(WmValidators.money(1240.5), 'USD 1,240.50');
    });
    test('accepts supported document types within 5 MB', () {
      expect(WmValidators.supportedDocument('passport.pdf', 1000), isTrue);
      expect(WmValidators.supportedDocument('image.exe', 1000), isFalse);
      expect(WmValidators.supportedDocument('large.jpg', 6 * 1024 * 1024),
          isFalse);
      expect(WmValidators.supportedDocument('empty.png', 0), isFalse);
    });
  });
}
