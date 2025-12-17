import 'package:flutter/foundation.dart';
import '../models/currency.dart';
import '../services/currency_api_service.dart';

class CurrencyProvider with ChangeNotifier {
  List<Currency> _currencies = [];
  bool _isLoading = false;
  String? _errorMessage;
  String _baseCurrency = 'EUR'; // Frankfurter uses EUR as base

  List<Currency> get currencies => _currencies;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get baseCurrency => _baseCurrency;

  final CurrencyApiService _apiService = CurrencyApiService();

  // Load exchange rates
  Future<void> loadExchangeRates() async {
    print('🔄 CurrencyProvider: Starting to load rates...');

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _currencies = await _apiService.getExchangeRates(_baseCurrency);
      print('✅ CurrencyProvider: Loaded ${_currencies.length} currencies');
      _isLoading = false;
      _errorMessage = null;
      notifyListeners();
    } catch (e) {
      print('❌ CurrencyProvider Error: $e');
      _errorMessage = 'Gagal memuat kurs: ${e.toString()}';
      _isLoading = false;
      _currencies = []; // Clear old data
      notifyListeners();
    }
  }

  // Convert currency
  Future<double?> convertCurrency(double amount, String from, String to) async {
    try {
      return await _apiService.convertCurrency(amount, from, to);
    } catch (e) {
      _errorMessage = 'Gagal konversi: $e';
      notifyListeners();
      return null;
    }
  }

  // Change base currency
  void setBaseCurrency(String currency) {
    _baseCurrency = currency;
    loadExchangeRates();
  }

  // Clear error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}