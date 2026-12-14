import 'package:flutter_test/flutter_test.dart';
import 'package:wiremit_mobile/features/wallet/domain/wallet_attempt_policy.dart';

void main() {
  group('WalletAttemptPolicy', () {
    test('accepts any six-digit code except the reserved failure code', () {
      final policy = WalletAttemptPolicy();
      expect(policy.verify('123456'), isTrue);
      expect(policy.verify('000000'), isFalse);
      expect(policy.failedAttempts, 1);
    });

    test('locks after three failed attempts', () {
      final policy = WalletAttemptPolicy();
      expect(policy.verify('000000'), isFalse);
      expect(policy.verify('123'), isFalse);
      expect(policy.verify('abcdef'), isFalse);
      expect(policy.isLocked, isTrue);
      expect(policy.remainingAttempts, 0);
      expect(policy.verify('654321'), isFalse);
    });

    test('reset clears the lockout counter', () {
      final policy = WalletAttemptPolicy();
      policy.verify('000000');
      policy.verify('000000');
      policy.verify('000000');
      policy.reset();
      expect(policy.isLocked, isFalse);
      expect(policy.verify('654321'), isTrue);
    });
  });
}
