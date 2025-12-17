import 'package:flutter/foundation.dart';
import '../models/transaction.dart';
import '../services/hive_database_helper.dart';

class TransactionProvider with ChangeNotifier {
  List<Transaction> _transactions = [];
  bool _isLoading = false;
  String? _errorMessage;
  Map<String, double> _statistics = {
    'income': 0.0,
    'expense': 0.0,
    'balance': 0.0,
  };

  List<Transaction> get transactions => _transactions;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  Map<String, double> get statistics => _statistics;

  // Filter transactions
  List<Transaction> get incomeTransactions =>
      _transactions.where((t) => t.type == 'income').toList();

  List<Transaction> get expenseTransactions =>
      _transactions.where((t) => t.type == 'expense').toList();

  // Load all transactions from database
  Future<void> loadTransactions() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _transactions = await HiveDatabaseHelper.readAllTransactions();
      await _loadStatistics();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // Load statistics
  Future<void> _loadStatistics() async {
    try {
      _statistics = await HiveDatabaseHelper.getStatistics();
    } catch (e) {
      _errorMessage = e.toString();
    }
  }

  // Add new transaction
  Future<void> addTransaction(Transaction transaction) async {
    try {
      final newTransaction = await HiveDatabaseHelper.create(transaction);
      _transactions.insert(0, newTransaction);
      await _loadStatistics();
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  // Update transaction
  Future<void> updateTransaction(Transaction transaction) async {
    try {
      await HiveDatabaseHelper.update(transaction);
      final index = _transactions.indexWhere((t) => t.id == transaction.id);
      if (index != -1) {
        _transactions[index] = transaction;
        await _loadStatistics();
        notifyListeners();
      }
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  // Delete transaction
  Future<void> deleteTransaction(int id) async {
    try {
      await HiveDatabaseHelper.delete(id);
      _transactions.removeWhere((t) => t.id == id);
      await _loadStatistics();
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  // Get transaction by category
  List<Transaction> getTransactionsByCategory(String category) {
    return _transactions.where((t) => t.category == category).toList();
  }

  // Get transactions by type
  List<Transaction> getTransactionsByType(String type) {
    return _transactions.where((t) => t.type == type).toList();
  }

  // Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}