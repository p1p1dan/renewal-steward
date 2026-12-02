import 'package:go_router/go_router.dart';

import 'assets/assets_hub_page.dart';
import 'cards/card_detail_page.dart';
import 'cards/card_edit_page.dart';
import 'cards/card_list_page.dart';
import 'dashboard/dashboard_page.dart';
import 'dashboard/todos_page.dart';
import 'domains/domain_detail_page.dart';
import 'domains/domain_edit_page.dart';
import 'domains/domain_list_page.dart';
import 'ips/ip_detail_page.dart';
import 'ips/ip_edit_page.dart';
import 'ips/ip_list_page.dart';
import 'ledger/category_page.dart';
import 'ledger/ledger_edit_page.dart';
import 'ledger/ledger_page.dart';
import 'servers/app_edit_page.dart';
import 'servers/server_detail_page.dart';
import 'servers/server_edit_page.dart';
import 'servers/server_list_page.dart';
import 'settings/settings_page.dart';
import 'shell.dart';
import 'teams/joined_seat_detail_page.dart';
import 'teams/joined_seat_edit_page.dart';
import 'teams/joined_seat_list_page.dart';
import 'teams/seat_add_page.dart';
import 'teams/team_detail_page.dart';
import 'teams/team_edit_page.dart';
import 'teams/team_seats_page.dart';
import 'subscriptions/subscription_detail_page.dart';
import 'subscriptions/subscription_edit_page.dart';
import 'subscriptions/subscription_list_page.dart';
import 'teams/team_list_page.dart';
import 'wizard/team_wizard_page.dart';

GoRouter createRouter({String initialLocation = '/dashboard'}) {
  return GoRouter(
    initialLocation: initialLocation,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            HomeShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/dashboard',
                builder: (context, state) => const DashboardPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/assets',
                builder: (context, state) => const AssetsHubPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/ledger',
                builder: (context, state) => const LedgerPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/me',
                builder: (context, state) => const SettingsPage(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(path: '/wizard', builder: (c, s) => const TeamWizardPage()),
      GoRoute(path: '/cards', builder: (c, s) => const CardListPage()),
      GoRoute(path: '/cards/new', builder: (c, s) => const CardEditPage()),
      GoRoute(
        path: '/cards/:id',
        builder: (c, s) => CardDetailPage(id: int.parse(s.pathParameters['id']!)),
      ),
      GoRoute(
        path: '/cards/:id/edit',
        builder: (c, s) => CardEditPage(id: int.parse(s.pathParameters['id']!)),
      ),
      GoRoute(path: '/domains', builder: (c, s) => const DomainListPage()),
      GoRoute(path: '/domains/new', builder: (c, s) => const DomainEditPage()),
      GoRoute(
        path: '/domains/:id',
        builder: (c, s) => DomainDetailPage(id: int.parse(s.pathParameters['id']!)),
      ),
      GoRoute(
        path: '/domains/:id/edit',
        builder: (c, s) => DomainEditPage(id: int.parse(s.pathParameters['id']!)),
      ),
      GoRoute(path: '/ips', builder: (c, s) => const IpListPage()),
      GoRoute(path: '/ips/new', builder: (c, s) => const IpEditPage()),
      GoRoute(
        path: '/ips/:id',
        builder: (c, s) => IpDetailPage(id: int.parse(s.pathParameters['id']!)),
      ),
      GoRoute(
        path: '/ips/:id/edit',
        builder: (c, s) => IpEditPage(id: int.parse(s.pathParameters['id']!)),
      ),
      GoRoute(path: '/servers', builder: (c, s) => const ServerListPage()),
      GoRoute(path: '/servers/new', builder: (c, s) => const ServerEditPage()),
      GoRoute(
        path: '/servers/:id',
        builder: (c, s) => ServerDetailPage(id: int.parse(s.pathParameters['id']!)),
      ),
      GoRoute(
        path: '/servers/:id/edit',
        builder: (c, s) => ServerEditPage(id: int.parse(s.pathParameters['id']!)),
      ),
      GoRoute(
        path: '/servers/:serverId/apps/new',
        builder: (c, s) => AppEditPage(serverId: int.parse(s.pathParameters['serverId']!)),
      ),
      GoRoute(
        path: '/apps/:id/edit',
        builder: (c, s) => AppEditPage(id: int.parse(s.pathParameters['id']!)),
      ),

      GoRoute(path: '/subscriptions', builder: (c, s) => const SubscriptionListPage()),
      GoRoute(path: '/subscriptions/new', builder: (c, s) => const SubscriptionEditPage()),
      GoRoute(
        path: '/subscriptions/:id',
        builder: (c, s) => SubscriptionDetailPage(id: int.parse(s.pathParameters['id']!)),
      ),
      GoRoute(
        path: '/subscriptions/:id/edit',
        builder: (c, s) => SubscriptionEditPage(id: int.parse(s.pathParameters['id']!)),
      ),

      GoRoute(path: '/todos', builder: (c, s) => const TodosPage()),
      GoRoute(path: '/joined', builder: (c, s) => const JoinedSeatListPage()),
      GoRoute(path: '/joined/new', builder: (c, s) => const JoinedSeatEditPage()),
      GoRoute(
        path: '/joined/:id',
        builder: (c, s) => JoinedSeatDetailPage(id: int.parse(s.pathParameters['id']!)),
      ),
      GoRoute(
        path: '/joined/:id/edit',
        builder: (c, s) => JoinedSeatEditPage(id: int.parse(s.pathParameters['id']!)),
      ),
      GoRoute(
        path: '/seats/new',
        builder: (c, s) => SeatAddPage(teamId: s.extra is int ? s.extra as int : int.tryParse('${s.uri.queryParameters['teamId'] ?? ''}')),
      ),
      GoRoute(
        path: '/teams/:id/seats',
        builder: (c, s) => TeamSeatsPage(teamId: int.parse(s.pathParameters['id']!)),
      ),
      GoRoute(path: '/ledger/categories', builder: (c, s) => const LedgerCategoryPage()),
      GoRoute(path: '/teams', builder: (c, s) => const TeamListPage()),
      GoRoute(path: '/teams/new', builder: (c, s) => const TeamEditPage()),
      GoRoute(
        path: '/teams/:id',
        builder: (c, s) => TeamDetailPage(id: int.parse(s.pathParameters['id']!)),
      ),
      GoRoute(
        path: '/teams/:id/edit',
        builder: (c, s) => TeamEditPage(id: int.parse(s.pathParameters['id']!)),
      ),
      GoRoute(
        path: '/ledger/new',
        builder: (c, s) {
          final extra = s.extra as Map<String, dynamic>?;
          return LedgerEditPage(
            presetType: extra?['linkedType'] as String?,
            presetId: extra?['linkedId'] as int?,
            presetCategory: extra?['category'] as String?,
          );
        },
      ),
      GoRoute(
        path: '/ledger/:id/edit',
        builder: (c, s) => LedgerEditPage(id: int.parse(s.pathParameters['id']!)),
      ),
    ],
  );
}

int? parseId(GoRouterState state) => int.tryParse(state.pathParameters['id'] ?? '');
