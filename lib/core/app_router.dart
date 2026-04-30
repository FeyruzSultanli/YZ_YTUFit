import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../screens/dashboard_screen.dart';
import '../screens/members_screen.dart';
import '../screens/packages_screen.dart';
import '../screens/equipment_screen.dart';
import '../screens/finance_screen.dart';
import '../screens/login_screen.dart';
import '../screens/member/member_home_screen.dart';
import '../widgets/main_layout.dart';
import '../widgets/member_layout.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');
final GlobalKey<NavigatorState> _staffShellKey = GlobalKey<NavigatorState>(debugLabel: 'staffShell');
final GlobalKey<NavigatorState> _memberShellKey = GlobalKey<NavigatorState>(debugLabel: 'memberShell');

final GoRouter appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/login',
  routes: [
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginScreen(),
    ),
    // Personel (Staff) Routes
    ShellRoute(
      navigatorKey: _staffShellKey,
      builder: (context, state, child) => MainLayout(child: child),
      routes: [
        GoRoute(
          path: '/staff/dashboard',
          builder: (context, state) => const DashboardScreen(),
        ),
        GoRoute(
          path: '/staff/members',
          builder: (context, state) => const MembersScreen(),
        ),
        GoRoute(
          path: '/staff/packages',
          builder: (context, state) => const PackagesScreen(),
        ),
        GoRoute(
          path: '/staff/equipment',
          builder: (context, state) => const EquipmentScreen(),
        ),
        GoRoute(
          path: '/staff/finance',
          builder: (context, state) => const FinanceScreen(),
        ),
      ],
    ),
    // Üye (Member) Routes
    ShellRoute(
      navigatorKey: _memberShellKey,
      builder: (context, state, child) => MemberLayout(child: child),
      routes: [
        GoRoute(
          path: '/member/home',
          builder: (context, state) => const MemberHomeScreen(),
        ),
      ],
    ),
  ],
);
