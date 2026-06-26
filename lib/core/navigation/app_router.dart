import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/main_navigation_shell.dart';
import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../../features/calendar/presentation/screens/calendar_screen.dart';
import '../../features/clients/presentation/screens/clients_screen.dart';
import '../../features/services/presentation/screens/services_catalog_screen.dart';
import '../../features/services/presentation/screens/settings_screen.dart';
import '../../features/portfolio/presentation/screens/portfolio_screen.dart';
import '../../features/appointments/presentation/screens/add_appointment_screen.dart';
import '../../features/appointments/presentation/screens/edit_appointment_screen.dart';
import '../../features/clients/presentation/screens/client_form_screen.dart';
import '../../features/clients/presentation/screens/client_detail_screen.dart';
import '../../features/expenses/presentation/screens/expenses_screen.dart';
import '../../features/clients/domain/client_model.dart';
import '../../features/appointments/domain/appointment_model.dart';
import '../../features/services/domain/service_model.dart';
import '../../features/services/presentation/screens/add_service_screen.dart';
import '../../features/services/presentation/screens/edit_service_screen.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorDashboardKey = GlobalKey<NavigatorState>(debugLabel: 'dashboardShell');
final _shellNavigatorCalendarKey = GlobalKey<NavigatorState>(debugLabel: 'calendarShell');
final _shellNavigatorClientsKey = GlobalKey<NavigatorState>(debugLabel: 'clientsShell');
final _shellNavigatorCatalogKey = GlobalKey<NavigatorState>(debugLabel: 'catalogShell');
final _shellNavigatorSettingsKey = GlobalKey<NavigatorState>(debugLabel: 'settingsShell');

final appRouter = GoRouter(
  initialLocation: '/analytics',
  navigatorKey: rootNavigatorKey,
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return MainNavigationShell(navigationShell: navigationShell);
      },
      branches: [
        StatefulShellBranch(
          navigatorKey: _shellNavigatorDashboardKey,
          routes: [
            GoRoute(
              path: '/analytics',
              builder: (context, state) => const DashboardScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          navigatorKey: _shellNavigatorCalendarKey,
          routes: [
            GoRoute(
              path: '/calendar',
              builder: (context, state) => const CalendarScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          navigatorKey: _shellNavigatorClientsKey,
          routes: [
            GoRoute(
              path: '/clients',
              builder: (context, state) => const ClientsScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          navigatorKey: _shellNavigatorCatalogKey,
          routes: [
            GoRoute(
              path: '/catalog',
              builder: (context, state) => const ServicesCatalogScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          navigatorKey: _shellNavigatorSettingsKey,
          routes: [
            GoRoute(
              path: '/settings',
              builder: (context, state) => const SettingsScreen(),
            ),
          ],
        ),
      ],
    ),
    
    // Top-level detail/form routes pushed on root navigator
    GoRoute(
      path: '/portfolio',
      parentNavigatorKey: rootNavigatorKey,
      builder: (context, state) => const PortfolioScreen(),
    ),
    GoRoute(
      path: '/appointments/add',
      parentNavigatorKey: rootNavigatorKey,
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>?;
        final initialClient = extra?['initialClient'] as Client?;
        final initialDate = extra?['initialDate'] as DateTime?;
        return AddAppointmentScreen(
          initialClient: initialClient,
          initialDate: initialDate,
        );
      },
    ),
    GoRoute(
      path: '/appointments/edit',
      parentNavigatorKey: rootNavigatorKey,
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>?;
        final appointment = extra?['appointment'] as Appointment;
        return EditAppointmentScreen(
          appointment: appointment,
        );
      },
    ),
    GoRoute(
      path: '/client-form',
      parentNavigatorKey: rootNavigatorKey,
      builder: (context, state) {
        final client = state.extra as Client?;
        return ClientFormScreen(client: client);
      },
    ),
    GoRoute(
      path: '/client-detail',
      parentNavigatorKey: rootNavigatorKey,
      builder: (context, state) {
        final client = state.extra as Client;
        return ClientDetailScreen(client: client);
      },
    ),
    GoRoute(
      path: '/expenses',
      parentNavigatorKey: rootNavigatorKey,
      builder: (context, state) => const ExpensesScreen(),
    ),
    GoRoute(
      path: '/services/add',
      parentNavigatorKey: rootNavigatorKey,
      builder: (context, state) => const AddServiceScreen(),
    ),
    GoRoute(
      path: '/services/edit',
      parentNavigatorKey: rootNavigatorKey,
      builder: (context, state) {
        final service = state.extra as Service;
        return EditServiceScreen(service: service);
      },
    ),
  ],
);
