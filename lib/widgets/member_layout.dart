import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../providers/data_provider.dart';
import '../theme/app_theme.dart';

class MemberLayout extends StatelessWidget {
  final Widget child;

  const MemberLayout({Key? key, required this.child}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('YTU Fit - Üye Portalı', style: TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: AppTheme.errorColor),
            onPressed: () {
              Provider.of<DataProvider>(context, listen: false).logout();
              context.go('/login');
            },
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: Container(
        color: AppTheme.backgroundColor,
        child: child,
      ),
    );
  }
}
