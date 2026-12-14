class WmValidators {
  static bool validOtp(String value) =>
      RegExp(r'^\d{6}$').hasMatch(value) && value != '000000';
  static String money(double value) =>
      'USD ${value.toStringAsFixed(2).replaceAllMapped(RegExp(r'(?<=\d)(?=(\d{3})+\.)'), (_) => ',')}';
  static bool supportedDocument(String name, int bytes) =>
      RegExp(r'\.(jpg|jpeg|png|pdf)$', caseSensitive: false).hasMatch(name) &&
      bytes > 0 &&
      bytes <= 5 * 1024 * 1024;
}
