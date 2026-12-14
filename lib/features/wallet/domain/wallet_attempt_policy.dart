import '../../../core/validators.dart';

/// Encapsulates the practical's OTP acceptance and lockout policy.
/// It deliberately accepts every six-digit value except the reserved 000000.
class WalletAttemptPolicy {
  WalletAttemptPolicy({this.maximumAttempts = 3});

  final int maximumAttempts;
  int _failedAttempts = 0;

  int get failedAttempts => _failedAttempts;
  int get remainingAttempts =>
      (maximumAttempts - _failedAttempts).clamp(0, maximumAttempts);
  bool get isLocked => _failedAttempts >= maximumAttempts;

  bool verify(String code) {
    if (isLocked) return false;
    if (WmValidators.validOtp(code)) return true;
    _failedAttempts++;
    return false;
  }

  void reset() => _failedAttempts = 0;
}
