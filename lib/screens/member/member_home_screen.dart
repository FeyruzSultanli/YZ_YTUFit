import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/data_provider.dart';
import '../../theme/app_theme.dart';

class MemberHomeScreen extends StatelessWidget {
  const MemberHomeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final data = Provider.of<DataProvider>(context);
    final member = data.currentMember;

    if (member == null) {
      return const Center(child: Text('Üye bilgisi bulunamadı.'));
    }

    final activePackage = data.packages.firstWhere(
      (p) => p.id == member.activePackageId,
      orElse: () => data.packages.first,
    );

    return Padding(
      padding: const EdgeInsets.all(32.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Hoş Geldin, ${member.firstName}!', style: Theme.of(context).textTheme.displayLarge),
          const SizedBox(height: 32),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 2,
                child: Column(
                  children: [
                    _buildInfoCard(
                      context,
                      title: 'Aktif Abonelik',
                      content: activePackage.name,
                      subtitle: activePackage.description,
                      icon: Icons.card_membership,
                      color: AppTheme.primaryColor,
                    ),
                    const SizedBox(height: 24),
                    _buildInfoCard(
                      context,
                      title: 'Sağlık Raporu Durumu',
                      content: member.isHealthReportValid ? 'Geçerli' : 'Süresi Doldu!',
                      subtitle: member.isHealthReportValid
                          ? 'Kalan gün: ${member.daysUntilHealthReportExpiry}'
                          : 'Lütfen yeni bir sağlık raporu yükleyin.',
                      icon: Icons.health_and_safety,
                      color: member.isHealthReportValid ? Colors.greenAccent : AppTheme.errorColor,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 32),
              Expanded(
                flex: 1,
                child: Card(
                  color: AppTheme.surfaceColor,
                  child: Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.qr_code_2, size: 120, color: Colors.white),
                        const SizedBox(height: 24),
                        ElevatedButton.icon(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Turnikeden başarıyla geçiş yapıldı!'),
                                backgroundColor: AppTheme.primaryColor,
                              ),
                            );
                          },
                          icon: const Icon(Icons.login),
                          label: const Text('Salona Giriş Yap'),
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(double.infinity, 50),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(BuildContext context, {required String title, required String content, required String subtitle, required IconData icon, required Color color}) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
              child: Icon(icon, color: color, size: 40),
            ),
            const SizedBox(width: 24),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.bodyMedium),
                  const SizedBox(height: 8),
                  Text(content, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold, color: color)),
                  const SizedBox(height: 8),
                  Text(subtitle, style: Theme.of(context).textTheme.bodyLarge),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
