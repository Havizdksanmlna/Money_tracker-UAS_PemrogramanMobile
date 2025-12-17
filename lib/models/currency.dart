class Currency {
  final String code;
  final String name;
  final double rate;

  Currency({
    required this.code,
    required this.name,
    required this.rate,
  });

  factory Currency.fromJson(String code, dynamic rateValue) {
    double rate = 1.0;

    if (rateValue is int) {
      rate = rateValue.toDouble();
    } else if (rateValue is double) {
      rate = rateValue;
    } else if (rateValue is num) {
      rate = rateValue.toDouble();
    }

    return Currency(
      code: code,
      name: _getCurrencyName(code),
      rate: rate,
    );
  }

  static String _getCurrencyName(String code) {
    final names = {
      'USD': 'US Dollar',
      'EUR': 'Euro',
      'GBP': 'British Pound',
      'JPY': 'Japanese Yen',
      'CNY': 'Chinese Yuan',
      'SGD': 'Singapore Dollar',
      'MYR': 'Malaysian Ringgit',
      'AUD': 'Australian Dollar',
      'THB': 'Thai Baht',
      'KRW': 'South Korean Won',
    };
    return names[code] ?? code;
  }
}