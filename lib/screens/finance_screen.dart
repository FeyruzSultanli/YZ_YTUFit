import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/data_provider.dart';
import '../theme/app_theme.dart';
import '../models/payment.dart';

class FinanceScreen extends StatelessWidget {
  const FinanceScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final data = Provider.of<DataProvider>(context);

    return Padding(
      padding: const EdgeInsets.all(32.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Sol taraf: Grafikler ve Özet
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Bütçe Takibi', style: Theme.of(context).textTheme.displayLarge),
                const SizedBox(height: 32),
                Row(
                  children: [
                    _buildSummaryCard(context, 'Gelir', data.totalIncome, AppTheme.primaryColor),
                    const SizedBox(width: 16),
                    _buildSummaryCard(context, 'Gider', data.totalExpense, AppTheme.errorColor),
                    const SizedBox(width: 16),
                    _buildSummaryCard(context, 'Net', data.netBudget, data.netBudget >= 0 ? AppTheme.primaryColor : AppTheme.errorColor),
                  ],
                ),
                const SizedBox(height: 32),
                Expanded(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: PieChart(
                        PieChartData(
                          sections: [
                            PieChartSectionData(
                              color: AppTheme.primaryColor,
                              value: data.totalIncome,
                              title: 'Gelir',
                              radius: 100,
                              titleStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black),
                            ),
                            PieChartSectionData(
                              color: AppTheme.errorColor,
                              value: data.totalExpense,
                              title: 'Gider',
                              radius: 100,
                              titleStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                            ),
                          ],
                          centerSpaceRadius: 60,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 32),
          // Sağ taraf: İşlem Geçmişi (Liste)
          Expanded(
            flex: 1,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('İşlem Geçmişi', style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 16),
                    Expanded(
                      child: ListView.builder(
                        itemCount: data.transactions.length,
                        itemBuilder: (context, index) {
                          final t = data.transactions[index];
                          final isIncome = t.type == TransactionType.income;
                          return ListTile(
                            leading: Icon(
                              isIncome ? Icons.arrow_upward : Icons.arrow_downward,
                              color: isIncome ? AppTheme.primaryColor : AppTheme.errorColor,
                            ),
                            title: Text(t.description, maxLines: 1, overflow: TextOverflow.ellipsis),
                            subtitle: Text(DateFormat('dd/MM/yyyy').format(t.date)),
                            trailing: Text(
                              "${isIncome ? '+' : '-'}₺ ${t.amount.toStringAsFixed(2)}",
                              style: TextStyle(
                                color: isIncome ? AppTheme.primaryColor : AppTheme.errorColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(BuildContext context, String title, double amount, Color color) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 8),
              Text(
                '₺ ${amount.toStringAsFixed(2)}',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: color, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
