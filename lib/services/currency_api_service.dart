import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/currency.dart';

class CurrencyApiService {
  // Menggunakan API gratis dari Frankfurter (Best for CORS)
  static const String baseUrl = 'https://api.frankfurter.app/latest';

  Future<List<Currency>> getExchangeRates(String baseCurrency) async {
    try {
      print('🌐 Fetching rates from Frankfurter API...');

      // Frankfurter menggunakan EUR sebagai base, jadi kita convert dari EUR
      final url = Uri.parse(baseUrl);
      print('📡 URL: $url');

      final response = await http.get(url);

      print('📥 Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('✅ Data received: ${data.keys}');

        final rates = data['rates'] as Map<String, dynamic>;

        List<Currency> currencies = [];

        // Tambahkan EUR sebagai base (rate = 1)
        currencies.add(Currency(
          code: 'EUR',
          name: 'Euro',
          rate: 1.0,
        ));

        // Ambil semua rates yang tersedia
        rates.forEach((code, rate) {
          currencies.add(Currency.fromJson(code, rate));
        });

        print('✅ Loaded ${currencies.length} currencies');
        return currencies;
      } else {
        print('❌ Error: ${response.statusCode}');
        throw Exception('Failed to load rates: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Exception: $e');
      rethrow;
    }
  }

  Future<double> convertCurrency(
      double amount,
      String from,
      String to,
      ) async {
    try {
      final url = Uri.parse('$baseUrl?from=$from&to=$to');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final rates = data['rates'] as Map<String, dynamic>;
        final rate = rates[to];
        return amount * (rate as num).toDouble();
      } else {
        throw Exception('Failed to convert currency');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }
}