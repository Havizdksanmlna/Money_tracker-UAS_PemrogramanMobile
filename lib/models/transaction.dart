import 'package:hive/hive.dart';

part 'transaction.g.dart'; // ✅ Tambahkan ini - file akan di-generate

@HiveType(typeId: 0) // ✅ Daftarkan sebagai Hive Type
class Transaction extends HiveObject { // ✅ Extend HiveObject
  @HiveField(0) // ✅ Tandai setiap field
  final int? id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final double amount;

  @HiveField(3)
  final String category;

  @HiveField(4)
  final String type; // 'income' atau 'expense'

  @HiveField(5)
  final DateTime date;

  @HiveField(6)
  final String? notes;

  Transaction({
    this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.type,
    required this.date,
    this.notes,
  });

  // Convert Transaction to Map (masih berguna untuk backup/export)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'amount': amount,
      'category': category,
      'type': type,
      'date': date.toIso8601String(),
      'notes': notes,
    };
  }

  // Create Transaction from Map
  factory Transaction.fromMap(Map<String, dynamic> map) {
    return Transaction(
      id: map['id'],
      title: map['title'],
      amount: (map['amount'] as num).toDouble(),
      category: map['category'],
      type: map['type'],
      date: DateTime.parse(map['date']),
      notes: map['notes'],
    );
  }

  // Copy with method untuk update
  Transaction copyWith({
    int? id,
    String? title,
    double? amount,
    String? category,
    String? type,
    DateTime? date,
    String? notes,
  }) {
    return Transaction(
      id: id ?? this.id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      type: type ?? this.type,
      date: date ?? this.date,
      notes: notes ?? this.notes,
    );
  }
}