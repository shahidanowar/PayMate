import 'package:hive/hive.dart';

part 'due.g.dart';

@HiveType(typeId: 1)
class Due extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title; // Name of person or description

  @HiveField(2)
  final double amount;

  @HiveField(3)
  final bool isPayable; // true = To Pay (Liability), false = To Receive (Asset)

  @HiveField(4)
  final DateTime date;

  @HiveField(5)
  bool isSettled;

  @HiveField(6)
  DateTime? settledDate;

  Due({
    required this.id,
    required this.title,
    required this.amount,
    required this.isPayable,
    required this.date,
    this.isSettled = false,
    this.settledDate,
  });

  Due copyWith({
    String? id,
    String? title,
    double? amount,
    bool? isPayable,
    DateTime? date,
    bool? isSettled,
    DateTime? settledDate,
  }) {
    return Due(
      id: id ?? this.id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      isPayable: isPayable ?? this.isPayable,
      date: date ?? this.date,
      isSettled: isSettled ?? this.isSettled,
      settledDate: settledDate ?? this.settledDate,
    );
  }
}
