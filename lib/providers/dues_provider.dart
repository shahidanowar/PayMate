import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';
import '../models/due.dart';

class DuesProvider extends ChangeNotifier {
  late Box<Due> _duesBox;
  bool _initialized = false;

  List<Due> get dues {
    if (!_initialized) return [];
    return _duesBox.values.toList()..sort((a, b) => b.date.compareTo(a.date));
  }

  List<Due> get activeDues => dues.where((d) => !d.isSettled).toList();
  List<Due> get historyDues => dues.where((d) => d.isSettled).toList();

  double get totalPayable => activeDues
      .where((d) => d.isPayable)
      .fold(0.0, (sum, d) => sum + d.amount);

  double get totalReceivable => activeDues
      .where((d) => !d.isPayable)
      .fold(0.0, (sum, d) => sum + d.amount);

  DuesProvider() {
    _init();
  }

  void _init() async {
    _duesBox = Hive.box<Due>('dues');
    _initialized = true;
    notifyListeners();
  }

  Future<void> addDue({
    required String title,
    required double amount,
    required bool isPayable,
  }) async {
    final due = Due(
      id: const Uuid().v4(),
      title: title,
      amount: amount,
      isPayable: isPayable,
      date: DateTime.now(),
    );
    await _duesBox.add(due);
    notifyListeners();
  }

  Future<void> settleDue(String id) async {
    final due = _duesBox.values.firstWhere((d) => d.id == id);
    due.isSettled = true;
    due.settledDate = DateTime.now();
    await due.save();
    notifyListeners();
  }

  Future<void> deleteDue(String id) async {
    final due = _duesBox.values.firstWhere((d) => d.id == id);
    await due.delete();
    notifyListeners();
  }
}
