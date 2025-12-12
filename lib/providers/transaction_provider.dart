import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import '../models/transaction.dart';
import '../models/category.dart';
import '../services/storage_service.dart';

class TransactionProvider extends ChangeNotifier {
  final StorageService _storageService;
  List<Transaction> _transactions = [];
  final Uuid _uuid = const Uuid();

  TransactionProvider(this._storageService) {
    _loadTransactions();
  }

  List<Transaction> get transactions => _transactions;

  List<Transaction> get recentTransactions => _transactions.take(10).toList();

  double get totalSpend => _transactions.fold(0, (sum, t) => sum + t.amount);

  int get transactionCount => _transactions.length;

  double get averageTransaction =>
      _transactions.isEmpty ? 0 : totalSpend / transactionCount;

  void _loadTransactions() {
    _transactions = _storageService.getAllTransactions();
    notifyListeners();
  }

  Future<int> checkPendingTransactions() async {
    // This requires shared_preferences, but we don't have it in this file yet.
    // However, since we are in a Provider, we can just load it.
    // Ideally, we'd inject SharedPreferences or a Service.
    // Let's assume we can get SharedPreferences instance.
    // For now, I'll use a delayed check or just call it from UI (Main/Dashboard).
    // Actually, I should probably add this logic to StorageService.
    final count = await _storageService.processPendingTransactions();
    if (count > 0) {
      _loadTransactions();
    }
    return count;
  }

  Future<void> addTransaction({
    required String description,
    required double amount,
    required String category,
    required DateTime date,
    bool isGPay = false,
    String? payeeName,
  }) async {
    final transaction = Transaction(
      id: _uuid.v4(),
      description: description,
      amount: amount,
      category: category,
      date: date,
      isGPay: isGPay,
      payeeName: payeeName,
    );

    await _storageService.addTransaction(transaction);
    _loadTransactions();
  }

  Future<void> updateTransaction(Transaction transaction) async {
    await _storageService.updateTransaction(transaction);
    _loadTransactions();
  }

  Future<void> deleteTransaction(String id) async {
    await _storageService.deleteTransaction(id);
    _loadTransactions();
  }

  // Get spending data for last 7 days
  Map<DateTime, double> getSpendingByDay() {
    final now = DateTime.now();
    final Map<DateTime, double> dailySpending = {};

    for (int i = 6; i >= 0; i--) {
      final date = DateTime(now.year, now.month, now.day - i);
      dailySpending[date] = 0;
    }

    for (final transaction in _transactions) {
      final transactionDate = DateTime(
        transaction.date.year,
        transaction.date.month,
        transaction.date.day,
      );

      if (dailySpending.containsKey(transactionDate)) {
        dailySpending[transactionDate] =
            dailySpending[transactionDate]! + transaction.amount;
      }
    }

    return dailySpending;
  }

  // Get spending by category
  Map<String, double> getSpendingByCategory() {
    final Map<String, double> categorySpending = {};

    for (final category in Categories.names) {
      categorySpending[category] = 0;
    }

    for (final transaction in _transactions) {
      categorySpending[transaction.category] =
          (categorySpending[transaction.category] ?? 0) + transaction.amount;
    }

    // Remove categories with 0 spending
    categorySpending.removeWhere((key, value) => value == 0);

    return categorySpending;
  }

  // Generate transaction summary for AI
  String getTransactionSummary() {
    if (_transactions.isEmpty) {
      return 'No transactions recorded yet.';
    }

    final categorySpending = getSpendingByCategory();
    final buffer = StringBuffer();

    buffer.writeln('Total transactions: $transactionCount');
    buffer.writeln('Total spending: ₹${totalSpend.toStringAsFixed(2)}');
    buffer.writeln(
      'Average transaction: ₹${averageTransaction.toStringAsFixed(2)}',
    );
    buffer.writeln('\nSpending by category:');

    categorySpending.forEach((category, amount) {
      buffer.writeln('- $category: ₹${amount.toStringAsFixed(2)}');
    });

    buffer.writeln('\nRecent transactions (last 20):');
    for (final t in recentTransactions.take(20)) {
      buffer.writeln(
        '- ${DateFormat('yyyy-MM-dd').format(t.date)}: ${t.description} - ₹${t.amount} (${t.category})${t.payeeName != null ? " to ${t.payeeName}" : ""}',
      );
    }

    return buffer.toString();
  }
}
