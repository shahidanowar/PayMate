import 'package:hive/hive.dart';

part 'transaction.g.dart';

@HiveType(typeId: 0)
class Transaction extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String description;

  @HiveField(2)
  final double amount;

  @HiveField(3)
  final String category;

  @HiveField(4)
  final DateTime date;

  @HiveField(5)
  final bool isGPay;

  @HiveField(6)
  final String? payeeName;

  Transaction({
    required this.id,
    required this.description,
    required this.amount,
    required this.category,
    required this.date,
    this.isGPay = false,
    this.payeeName,
  });

  Transaction copyWith({
    String? id,
    String? description,
    double? amount,
    String? category,
    DateTime? date,
    bool? isGPay,
    String? payeeName,
  }) {
    return Transaction(
      id: id ?? this.id,
      description: description ?? this.description,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      date: date ?? this.date,
      isGPay: isGPay ?? this.isGPay,
      payeeName: payeeName ?? this.payeeName,
    );
  }
}
