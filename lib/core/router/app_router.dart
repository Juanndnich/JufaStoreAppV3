import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/app_update/presentation/screens/app_update_screen.dart';
import '../../features/calculator/presentation/screens/calculator_main_screen.dart';
import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../../features/investors/presentation/screens/add_investor_screen.dart';
import '../../features/investors/presentation/screens/investors_list_screen.dart';
import '../../features/notifications/presentation/screens/notifications_screen.dart';
import '../../features/onboarding/data/auth_repository.dart';
import '../../features/onboarding/presentation/controllers/onboarding_controller.dart';
import '../../features/onboarding/presentation/screens/pin_lock_screen.dart';
import '../../features/onboarding/presentation/screens/setup_profile_pin_screen.dart';
import '../../features/onboarding/presentation/screens/splash_screen.dart';
import '../../features/onboarding/presentation/screens/welcome_landing_screen.dart';
import '../../features/premium_catalog/presentation/screens/premium_catalog_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/reports/presentation/screens/monthly_report_screen.dart';
import '../../features/sales/presentation/screens/record_sale_screen.dart';
import '../../features/sales/presentation/screens/sale_detail_screen.dart';
import '../../features/sales/presentation/screens/sales_history_screen.dart';
import '../../features/sales/presentation/screens/subscriptions_screen.dart';
import '../../features/sales/presentation/screens/unpaid_sales_screen.dart';
import '../../features/settings/presentation/screens/app_settings_screen.dart';
import '../../features/settings/presentation/screens/backup_sync_screen.dart';
import '../../features/settings/presentation/screens/more_menu_screen.dart';
import '../../features/settings/presentation/screens/theme_settings_screen.dart';
import '../../features/settings/presentation/screens/web_connection_screen.dart';
import '../../features/stock/presentation/screens/add_stock_screen.dart';
import '../../features/stock/presentation/screens/stock_batch_detail_screen.dart';
import '../../features/stock/presentation/screens/stock_main_screen.dart';
import '../../features/web_orders/presentation/screens/web_order_detail_screen.dart';
import '../../features/web_orders/presentation/screens/web_orders_list_screen.dart';
import '../theme/app_motion.dart';
import '../widgets/app_bottom_nav.dart';
import 'app_routes.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>();

final appRouterProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = ValueNotifier<int>(0);
  ref.listen<bool>(sessionLockedProvider, (_, __) {
    refreshNotifier.value++;
  });
  ref.onDispose(refreshNotifier.dispose);

  const publicPaths = {
    AppRoutes.splash,
    AppRoutes.welcome,
    AppRoutes.setupProfilePin,
    AppRoutes.pinLock,
  };

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: AppRoutes.splash,
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final loc = state.matchedLocation;
      if (loc == AppRoutes.splash) return null;

      final auth = ref.read(authRepositoryProvider);
      if (!auth.isOnboardingDone) {
        if (loc == AppRoutes.welcome || loc == AppRoutes.setupProfilePin) {
          return null;
        }
        return AppRoutes.welcome;
      }

      final isLocked = ref.read(sessionLockedProvider);
      if (auth.isPinLockEnabled && isLocked && !publicPaths.contains(loc)) {
        return AppRoutes.pinLock;
      }
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        pageBuilder:
            (context, state) => AppMotion.buildTransitionPage(
              key: state.pageKey,
              child: const SplashScreen(),
            ),
      ),
      GoRoute(
        path: AppRoutes.welcome,
        pageBuilder:
            (context, state) => AppMotion.buildTransitionPage(
              key: state.pageKey,
              child: const WelcomeLandingScreen(),
            ),
      ),
      GoRoute(
        path: AppRoutes.setupProfilePin,
        pageBuilder:
            (context, state) => AppMotion.buildTransitionPage(
              key: state.pageKey,
              child: const SetupProfilePinScreen(),
            ),
      ),
      GoRoute(
        path: AppRoutes.changePin,
        pageBuilder:
            (context, state) => AppMotion.buildTransitionPage(
              key: state.pageKey,
              child: const SetupProfilePinScreen(isChangePinMode: true),
            ),
      ),
      GoRoute(
        path: AppRoutes.pinLock,
        pageBuilder:
            (context, state) => AppMotion.buildTransitionPage(
              key: state.pageKey,
              child: const PinLockScreen(),
            ),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return Scaffold(
            backgroundColor: Colors.transparent,
            body: _AnimatedShellBody(
              currentIndex: navigationShell.currentIndex,
              child: navigationShell,
            ),
            bottomNavigationBar: AppBottomNav(
              currentIndex: navigationShell.currentIndex,
              onTap: (idx) {
                FocusManager.instance.primaryFocus?.unfocus();
                navigationShell.goBranch(
                  idx,
                  initialLocation: idx == navigationShell.currentIndex,
                );
              },
            ),
          );
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (context, state) => const DashboardScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.stock,
                builder: (context, state) => const StockMainScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.calculator,
                builder: (context, state) => const CalculatorMainScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.recordSale,
                builder: (context, state) => const RecordSaleScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.more,
                builder: (context, state) => const MoreMenuScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.addStock,
        pageBuilder:
            (context, state) => AppMotion.buildTransitionPage(
              key: state.pageKey,
              child: const AddStockScreen(),
            ),
      ),
      GoRoute(
        path: '${AppRoutes.stockDetail}/:id',
        pageBuilder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '') ?? 0;
          return AppMotion.buildTransitionPage(
            key: state.pageKey,
            child: StockBatchDetailScreen(batchId: id),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.salesHistory,
        pageBuilder:
            (context, state) => AppMotion.buildTransitionPage(
              key: state.pageKey,
              child: const SalesHistoryScreen(),
            ),
      ),
      GoRoute(
        path: '${AppRoutes.saleDetail}/:id',
        pageBuilder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '') ?? 0;
          return AppMotion.buildTransitionPage(
            key: state.pageKey,
            child: SaleDetailScreen(saleId: id),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.webOrders,
        pageBuilder:
            (context, state) => AppMotion.buildTransitionPage(
              key: state.pageKey,
              child: const WebOrdersListScreen(),
            ),
      ),
      GoRoute(
        path: '${AppRoutes.webOrderDetail}/:id',
        pageBuilder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '') ?? 0;
          return AppMotion.buildTransitionPage(
            key: state.pageKey,
            child: WebOrderDetailScreen(orderId: id),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.appSettings,
        pageBuilder:
            (context, state) => AppMotion.buildTransitionPage(
              key: state.pageKey,
              child: const AppSettingsScreen(),
            ),
      ),
      GoRoute(
        path: AppRoutes.backupSync,
        pageBuilder:
            (context, state) => AppMotion.buildTransitionPage(
              key: state.pageKey,
              child: const BackupSyncScreen(),
            ),
      ),
      GoRoute(
        path: AppRoutes.webConnection,
        pageBuilder:
            (context, state) => AppMotion.buildTransitionPage(
              key: state.pageKey,
              child: const WebConnectionScreen(),
            ),
      ),
      GoRoute(
        path: AppRoutes.appUpdate,
        pageBuilder:
            (context, state) => AppMotion.buildTransitionPage(
              key: state.pageKey,
              child: const AppUpdateScreen(),
            ),
      ),
      GoRoute(
        path: AppRoutes.profile,
        pageBuilder:
            (context, state) => AppMotion.buildTransitionPage(
              key: state.pageKey,
              child: const ProfileScreen(),
            ),
      ),
      GoRoute(
        path: AppRoutes.investors,
        pageBuilder:
            (context, state) => AppMotion.buildTransitionPage(
              key: state.pageKey,
              child: const InvestorsListScreen(),
            ),
      ),
      GoRoute(
        path: AppRoutes.addInvestor,
        pageBuilder:
            (context, state) => AppMotion.buildTransitionPage(
              key: state.pageKey,
              child: const AddInvestorScreen(),
            ),
      ),
      GoRoute(
        path: AppRoutes.themeSettings,
        pageBuilder:
            (context, state) => AppMotion.buildTransitionPage(
              key: state.pageKey,
              child: const ThemeSettingsScreen(),
            ),
      ),
      GoRoute(
        path: AppRoutes.notifications,
        pageBuilder:
            (context, state) => AppMotion.buildTransitionPage(
              key: state.pageKey,
              child: const NotificationsScreen(),
            ),
      ),
      GoRoute(
        path: AppRoutes.premiumCatalog,
        pageBuilder:
            (context, state) => AppMotion.buildTransitionPage(
              key: state.pageKey,
              child: const PremiumCatalogScreen(),
            ),
      ),
      GoRoute(
        path: AppRoutes.subscriptions,
        pageBuilder:
            (context, state) => AppMotion.buildTransitionPage(
              key: state.pageKey,
              child: const SubscriptionsScreen(),
            ),
      ),
      GoRoute(
        path: AppRoutes.unpaidSales,
        pageBuilder:
            (context, state) => AppMotion.buildTransitionPage(
              key: state.pageKey,
              child: const UnpaidSalesScreen(),
            ),
      ),
      GoRoute(
        path: AppRoutes.monthlyReport,
        pageBuilder:
            (context, state) => AppMotion.buildTransitionPage(
              key: state.pageKey,
              child: const MonthlyReportScreen(),
            ),
      ),
    ],
  );
});

class _AnimatedShellBody extends StatefulWidget {
  const _AnimatedShellBody({required this.currentIndex, required this.child});

  final int currentIndex;
  final Widget child;

  @override
  State<_AnimatedShellBody> createState() => _AnimatedShellBodyState();
}

class _AnimatedShellBodyState extends State<_AnimatedShellBody>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final CurvedAnimation _curved;
  late final Animation<double> _fade;
  late Animation<Offset> _slide;
  double _direction = 1.0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppMotion.tabTransition,
      value: 1.0,
    );
    _curved = CurvedAnimation(
      parent: _controller,
      curve: AppMotion.defaultCurve,
    );
    _fade = Tween<double>(begin: 0.72, end: 1.0).animate(_curved);
    _slide = Tween<Offset>(
      begin: Offset(0.022 * _direction, 0),
      end: Offset.zero,
    ).animate(_curved);
  }

  @override
  void didUpdateWidget(covariant _AnimatedShellBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentIndex != widget.currentIndex) {
      _direction = widget.currentIndex > oldWidget.currentIndex ? 1.0 : -1.0;
      _slide = Tween<Offset>(
        begin: Offset(0.022 * _direction, 0),
        end: Offset.zero,
      ).animate(_curved);
      _controller.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _curved.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: FadeTransition(
        opacity: _fade,
        child: SlideTransition(position: _slide, child: widget.child),
      ),
    );
  }
}
