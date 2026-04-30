import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/data_provider.dart';
import '../theme/app_theme.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final data = Provider.of<DataProvider>(context);
    final expiredReports = data.members.where((m) => !m.isHealthReportValid).length;

    return Padding(
      padding: const EdgeInsets.all(32.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Dashboard',
            style: Theme.of(context).textTheme.displayLarge,
          ),
          const SizedBox(height: 32),
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  context,
                  title: 'Toplam Üye',
                  value: data.members.length.toString(),
                  icon: Icons.people,
                  color: AppTheme.secondaryColor,
                ),
              ),
              const SizedBox(width: 24),
              Expanded(
                child: _buildStatCard(
                  context,
                  title: 'Alet Sayısı',
                  value: data.equipments.length.toString(),
                  icon: Icons.fitness_center,
                  color: Colors.orangeAccent,
                ),
              ),
              const SizedBox(width: 24),
              Expanded(
                child: _buildStatCard(
                  context,
                  title: 'Net Bütçe',
                  value: '₺${data.netBudget.toStringAsFixed(2)}',
                  icon: Icons.account_balance_wallet,
                  color: data.netBudget >= 0 ? AppTheme.primaryColor : AppTheme.errorColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),
          if (expiredReports > 0)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.errorColor.withOpacity(0.1),
                border: Border.all(color: AppTheme.errorColor),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.warning_amber_rounded, color: AppTheme.errorColor),
                  const SizedBox(width: 16),
                  Text(
                    'Dikkat: $expiredReports üyenin sağlık raporu süresi dolmuş!',
                    style: const TextStyle(color: AppTheme.errorColor, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildStatCard(BuildContext context, {required String title, required String value, required IconData icon, required Color color}) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 32),
            ),
            const SizedBox(width: 24),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 8),
                Text(value, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
