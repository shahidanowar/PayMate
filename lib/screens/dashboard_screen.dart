import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:async';
import '../services/gpay_detection_service.dart';
import '../providers/transaction_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/stat_card.dart';
import '../widgets/spending_chart.dart';
import '../widgets/category_chart.dart';
import '../widgets/transaction_list.dart';
import '../widgets/add_transaction_dialog.dart';
import 'dues_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final GPayDetectionService _gpayService = GPayDetectionService();
  late StreamSubscription _gpaySubscription;

  @override
  void initState() {
    super.initState();
    _initGPayDetection();
  }

  void _initGPayDetection() async {
    // Check for pending transactions from Overlay
    if (mounted) {
      final provider = Provider.of<TransactionProvider>(context, listen: false);
      final count = await provider.checkPendingTransactions();

      if (count > 0 && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Imported $count transactions from Overlay'),
            backgroundColor: AppTheme.primaryGreen,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }

    // Start monitoring
    await _gpayService.startMonitoring();

    // Listen to stream
    _gpaySubscription = _gpayService.onGPayClosed.listen((_) {
      if (mounted) {
        _showAddTransactionDialog(isGPay: true);
      }
    });
  }

  @override
  void dispose() {
    _gpayService.dispose();
    _gpaySubscription.cancel();
    super.dispose();
  }

  void _showAddTransactionDialog({bool isGPay = false, String? payeeName}) {
    showDialog(
      context: context,
      builder: (dialogContext) =>
          AddTransactionDialog(isGPay: isGPay, initialPayeeName: payeeName),
    ).then((result) {
      if (!mounted) return;
      if (result != null) {
        final provider = Provider.of<TransactionProvider>(
          context,
          listen: false,
        );
        provider.addTransaction(
          description: result['description'],
          amount: result['amount'],
          category: result['category'],
          date: result['date'],
          isGPay: result['isGPay'] ?? false,
          payeeName: result['payeeName'],
        );

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Transaction added successfully'),
            backgroundColor: AppTheme.primaryGreen,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundDark,
      body: SafeArea(
        child: Consumer<TransactionProvider>(
          builder: (context, provider, child) {
            return RefreshIndicator(
              onRefresh: () async {
                final count = await provider.checkPendingTransactions();
                if (count > 0 && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Imported $count transactions'),
                      backgroundColor: AppTheme.primaryGreen,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              },
              backgroundColor: AppTheme.cardDark,
              color: AppTheme.primaryGreen,
              child: CustomScrollView(
                slivers: [
                  // Header
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: const Color(
                                        0x2622C55E,
                                      ), // primaryGreen with 0.15 opacity
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: const Icon(
                                      Icons.account_balance_wallet,
                                      color: AppTheme.primaryGreen,
                                      size: 24,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  const Text(
                                    'PayMate',
                                    style: TextStyle(
                                      fontSize: 28,
                                      fontWeight: FontWeight.bold,
                                      color: AppTheme.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                              ElevatedButton.icon(
                                onPressed: () => _showAddTransactionDialog(),
                                icon: const Icon(Icons.add, size: 20),
                                label: const Text('Add'),
                                style: ElevatedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 12,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Track your expenses effortlessly',
                            style: TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 20),

                          // Dues Button (New Location)
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const DuesScreen(),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.receipt_long, size: 20),
                              label: const Text('Manage Dues & Debts'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.cardDark,
                                foregroundColor: AppTheme.primaryGreen,
                                elevation: 0,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  side: const BorderSide(
                                    color: AppTheme.borderDark,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Stats Cards
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          if (constraints.maxWidth > 600) {
                            return Row(
                              children: [
                                Expanded(
                                  child: StatCard(
                                    title: 'Total Spend',
                                    value:
                                        '₹${provider.totalSpend.toStringAsFixed(0)}',
                                    icon: Icons.trending_up,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: StatCard(
                                    title: 'Transactions',
                                    value: provider.transactionCount.toString(),
                                    icon: Icons.receipt_long,
                                    iconColor: Colors.blue,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: StatCard(
                                    title: 'Average',
                                    value:
                                        '₹${provider.averageTransaction.toStringAsFixed(0)}',
                                    icon: Icons.analytics,
                                    iconColor: Colors.orange,
                                  ),
                                ),
                              ],
                            );
                          } else {
                            return Column(
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: StatCard(
                                        title: 'Total Spend',
                                        value:
                                            '₹${provider.totalSpend.toStringAsFixed(0)}',
                                        icon: Icons.trending_up,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: StatCard(
                                        title: 'Transactions',
                                        value: provider.transactionCount
                                            .toString(),
                                        icon: Icons.receipt_long,
                                        iconColor: Colors.blue,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                StatCard(
                                  title: 'Average Transaction',
                                  value:
                                      '₹${provider.averageTransaction.toStringAsFixed(0)}',
                                  icon: Icons.analytics,
                                  iconColor: Colors.orange,
                                ),
                              ],
                            );
                          }
                        },
                      ),
                    ),
                  ),

                  const SliverToBoxAdapter(child: SizedBox(height: 20)),

                  // Spending Chart
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: SpendingChart(
                        dailySpending: provider.getSpendingByDay(),
                      ),
                    ),
                  ),

                  const SliverToBoxAdapter(child: SizedBox(height: 20)),

                  // Category Chart
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: CategoryChart(
                        categorySpending: provider.getSpendingByCategory(),
                      ),
                    ),
                  ),

                  const SliverToBoxAdapter(child: SizedBox(height: 20)),

                  // Recent Transactions
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: TransactionList(
                        transactions: provider.recentTransactions,
                        onDelete: (id) {
                          provider.deleteTransaction(id);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: const Text('Transaction deleted'),
                              backgroundColor: Colors.red[400],
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),

                  const SliverToBoxAdapter(child: SizedBox(height: 100)),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
