import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/dues_provider.dart';
import '../theme/app_theme.dart';
import '../models/due.dart';
import '../widgets/add_due_dialog.dart';
import 'dues_history_screen.dart';

class DuesScreen extends StatefulWidget {
  const DuesScreen({super.key});

  @override
  State<DuesScreen> createState() => _DuesScreenState();
}

class _DuesScreenState extends State<DuesScreen> {
  // 0 = To Pay, 1 = To Receive
  int _currentTab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundDark,
      appBar: AppBar(
        backgroundColor: AppTheme.backgroundDark,
        title: const Text(
          'Active Dues',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.history, color: AppTheme.textSecondary),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const DuesHistoryScreen()),
              );
            },
          ),
        ],
      ),
      body: Consumer<DuesProvider>(
        builder: (context, provider, child) {
          final activeDues = provider.activeDues;

          // Filter based on tab
          // Tab 0: To Pay (isPayable == true)
          // Tab 1: To Receive (isPayable == false)
          final displayedDues = _currentTab == 0
              ? activeDues.where((d) => d.isPayable).toList()
              : activeDues.where((d) => !d.isPayable).toList();

          final totalAmount = _currentTab == 0
              ? provider.totalPayable
              : provider.totalReceivable;

          return Column(
            children: [
              // Custom Tab Switcher
              Padding(
                padding: const EdgeInsets.all(20),
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: AppTheme.cardDark,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      _buildTabButton('To Pay', 0, Colors.red),
                      _buildTabButton('To Receive', 1, AppTheme.primaryGreen),
                    ],
                  ),
                ),
              ),

              // Total Card
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: _buildInfoCard(
                  _currentTab == 0 ? 'Total Payable' : 'Total Receivable',
                  '₹${totalAmount.toStringAsFixed(0)}',
                  _currentTab == 0 ? Colors.red : AppTheme.primaryGreen,
                ),
              ),

              const SizedBox(height: 20),

              // List
              Expanded(
                child: displayedDues.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              _currentTab == 0
                                  ? Icons.money_off
                                  : Icons.attach_money,
                              size: 48,
                              color: AppTheme.textMuted,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              _currentTab == 0
                                  ? 'You are debt free!'
                                  : 'No pending collections',
                              style: const TextStyle(color: AppTheme.textMuted),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        itemCount: displayedDues.length,
                        itemBuilder: (context, index) {
                          return _buildDueItem(displayedDues[index], context);
                        },
                      ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await showDialog(
            context: context,
            builder: (_) => const AddDueDialog(),
          );

          if (result != null && context.mounted) {
            Provider.of<DuesProvider>(context, listen: false).addDue(
              title: result['title'],
              amount: result['amount'],
              isPayable: result['isPayable'],
            );
          }
        },
        backgroundColor: _currentTab == 0 ? Colors.red : AppTheme.primaryGreen,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildTabButton(String text, int index, Color activeColor) {
    final isSelected = _currentTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _currentTab = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected
                ? activeColor.withValues(alpha: 0.15)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: isSelected
                ? Border.all(color: activeColor.withValues(alpha: 0.3))
                : null,
          ),
          child: Center(
            child: Text(
              text,
              style: TextStyle(
                color: isSelected ? activeColor : AppTheme.textMuted,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard(String title, String amount, Color color) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            title,
            style: TextStyle(
              color: color,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            amount,
            style: TextStyle(
              color: color,
              fontSize: 32,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDueItem(Due due, BuildContext context) {
    final isPayable = due.isPayable;
    final color = isPayable ? Colors.red : AppTheme.primaryGreen;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardDark,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borderDark),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isPayable ? Icons.arrow_upward : Icons.arrow_downward,
              color: color,
              size: 20,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  due.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
                Text(
                  DateFormat('MMM d, y').format(due.date),
                  style: const TextStyle(
                    color: AppTheme.textMuted,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '₹${due.amount.toStringAsFixed(0)}',
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              IconButton(
                icon: const Icon(
                  Icons.check_circle_outline,
                  size: 24,
                  color: AppTheme.textMuted,
                ),
                onPressed: () {
                  // Mark as settled
                  Provider.of<DuesProvider>(
                    context,
                    listen: false,
                  ).settleDue(due.id);
                },
                tooltip: 'Mark as Settled',
              ),
            ],
          ),
        ],
      ),
    );
  }
}
