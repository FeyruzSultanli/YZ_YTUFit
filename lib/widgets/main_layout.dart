import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_theme.dart';

class MainLayout extends StatelessWidget {
  final Widget child;

  const MainLayout({Key? key, required this.child}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          // Yan Menü (Sidebar)
          Container(
            width: 250,
            color: AppTheme.surfaceColor,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 32),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Row(
                    children: [
                      const Icon(Icons.fitness_center, color: AppTheme.primaryColor, size: 32),
                      const SizedBox(width: 12),
                      Text(
                        'YTU Fit',
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                              color: AppTheme.primaryColor,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 48),
                _buildNavItem(context, icon: Icons.dashboard, title: 'Dashboard', path: '/staff/dashboard'),
                _buildNavItem(context, icon: Icons.people, title: 'Üyeler', path: '/staff/members'),
                _buildNavItem(context, icon: Icons.card_membership, title: 'Paketler', path: '/staff/packages'),
                _buildNavItem(context, icon: Icons.sports_gymnastics, title: 'Aletler & Bakım', path: '/staff/equipment'),
                _buildNavItem(context, icon: Icons.account_balance_wallet, title: 'Bütçe Takibi', path: '/staff/finance'),
                const Spacer(),
                ListTile(
                  leading: const Icon(Icons.logout, color: AppTheme.errorColor),
                  title: const Text('Çıkış Yap', style: TextStyle(color: AppTheme.errorColor)),
                  onTap: () {
                    // Veritabanındaki kimlik doğrulama bilgisini temizleyebiliriz
                    context.go('/login');
                  },
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
          // Ana İçerik
          Expanded(
            child: Container(
              color: AppTheme.backgroundColor,
              child: child,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(BuildContext context, {required IconData icon, required String title, required String path}) {
    final currentPath = GoRouterState.of(context).uri.toString();
    final isActive = currentPath == path;

    return ListTile(
      leading: Icon(icon, color: isActive ? AppTheme.primaryColor : AppTheme.textSecondary),
      title: Text(
        title,
        style: TextStyle(
          color: isActive ? AppTheme.primaryColor : AppTheme.textSecondary,
          fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      selected: isActive,
      selectedTileColor: AppTheme.primaryColor.withOpacity(0.1),
      onTap: () {
        context.go(path);
      },
    );
  }
}
