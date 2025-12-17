import 'package:hive_flutter/hive_flutter.dart';
import '../models/transaction.dart';

class HiveDatabaseHelper {
  static const String _boxName = 'transactions';
  static const String _counterKey = 'transaction_counter';
  static Box? _box;

  // Initialize Hive
  static Future<void> init() async {
    await Hive.initFlutter();
  }

  // Get box instance
  static Future<Box> _getBox() async {
    if (_box != null && _box!.isOpen) {
      return _box!;
    }
    _box = await Hive.openBox(_boxName);
    return _box!;
  }

  // Get next ID
  static Future<int> _getNextId() async {
    final box = await _getBox();
    int currentId = box.get(_counterKey, defaultValue: 0);
    int nextId = currentId + 1;
    await box.put(_counterKey, nextId);
    return nextId;
  }

  // CREATE
  static Future<Transaction> create(Transaction transaction) async {
    final box = await _getBox();
    final id = await _getNextId();
    final transactionWithId = transaction.copyWith(id: id);
    await box.put('txn_$id', transactionWithId.toMap());
    return transactionWithId;
  }

  // READ ALL
  static Future<List<Transaction>> readAllTransactions() async {
    final box = await _getBox();
    final List<Transaction> transactions = [];

    for (var key in box.keys) {
      // Skip counter key
      if (key == _counterKey) continue;

      final data = box.get(key);
      if (data != null && data is Map) {
        try {
          transactions.add(Transaction.fromMap(Map<String, dynamic>.from(data)));
        } catch (e) {
          print('Error parsing transaction: $e');
        }
      }
    }

    // Sort by date descending
    transactions.sort((a, b) => b.date.compareTo(a.date));
    return transactions;
  }

  // READ ONE
  static Future<Transaction?> readTransaction(int id) async {
    final box = await _getBox();
    final data = box.get('txn_$id');
    if (data != null && data is Map) {
      return Transaction.fromMap(Map<String, dynamic>.from(data));
    }
    return null;
  }

  // UPDATE
  static Future<void> update(Transaction transaction) async {
    final box = await _getBox();
    if (transaction.id != null) {
      await box.put('txn_${transaction.id}', transaction.toMap());
    }
  }

  // DELETE
  static Future<void> delete(int id) async {
    final box = await _getBox();
    await box.delete('txn_$id');
  }

  // GET STATISTICS
  static Future<Map<String, double>> getStatistics() async {
    final transactions = await readAllTransactions();

    double income = 0;
    double expense = 0;

    for (var transaction in transactions) {
      if (transaction.type == 'income') {
        income += transaction.amount;
      } else if (transaction.type == 'expense') {
        expense += transaction.amount;
      }
    }

    return {
      'income': income,
      'expense': expense,
      'balance': income - expense,
    };
  }

  // CLOSE
  static Future<void> close() async {
    await _box?.close();
  }

  // CLEAR ALL (untuk testing)
  static Future<void> clearAll() async {
    final box = await _getBox();
    await box.clear();
  }
}