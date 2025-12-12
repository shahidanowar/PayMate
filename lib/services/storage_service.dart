import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../models/transaction.dart';
import '../models/due.dart';

class StorageService {
  late Box<Transaction> _transactionBox;

  Future<void> init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(TransactionAdapter());
    Hive.registerAdapter(DueAdapter());

    _transactionBox = await Hive.openBox<Transaction>('transactions');
    await Hive.openBox<Due>('dues');
  }

  List<Transaction> getAllTransactions() {
    return _transactionBox.values.toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  Future<void> addTransaction(Transaction transaction) async {
    await _transactionBox.put(transaction.id, transaction);
  }

  Future<void> updateTransaction(Transaction transaction) async {
    await _transactionBox.put(transaction.id, transaction);
  }

  Future<void> deleteTransaction(String id) async {
    await _transactionBox.delete(id);
  }

  Transaction? getTransaction(String id) {
    return _transactionBox.get(id);
  }

  Future<void> clearAll() async {
    await _transactionBox.clear();
  }

  Future<int> processPendingTransactions() async {
    int count = 0;
    try {
      final prefs = await SharedPreferences.getInstance();
      final pendingJson = prefs.getString('pending_transactions');

      if (pendingJson != null &&
          pendingJson.isNotEmpty &&
          pendingJson != '[]') {
        final List<dynamic> pendingList = jsonDecode(pendingJson);

        for (final item in pendingList) {
          final transaction = Transaction(
            id: const Uuid().v4(),
            description: item['description'],
            amount: (item['amount'] as num).toDouble(),
            category: item['category'],
            date: DateTime.parse(item['date']),
            isGPay: true,
          );
          await addTransaction(transaction);
          count++;
        }

        // Clear pending
        await prefs.setString('pending_transactions', '[]');
      }
    } catch (e) {
      debugPrint('Error processing pending: $e');
    }
    return count;
  }
}
