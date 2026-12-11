import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';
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
import 'widgets/content_width.dart';
import 'wizard/team_wizard_page.dart';

Widget _form(Widget page) => ContentWidth(maxWidth: kFormMaxWidth, child: page);
Widget _detail(Widget page) => ContentWidth(maxWidth: 960, child: page);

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
              GoRoute(
                path: '/todos',
                builder: (context, state) => const TodosPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/assets',
                builder: (context, state) => const AssetsHubPage(),
              ),
              GoRoute(
                path: '/wizard',
                builder: (context, state) => _detail(const TeamWizardPage()),
              ),
              GoRoute(
                path: '/cards',
                builder: (context, state) => const CardListPage(),
              ),
              GoRoute(
                path: '/cards/new',
                builder: (context, state) => _form(const CardEditPage()),
              ),
              GoRoute(
                path: '/cards/:id',
                builder: (context, state) => _detail(
                  CardDetailPage(id: int.parse(state.pathParameters['id']!)),
                ),
              ),
              GoRoute(
                path: '/cards/:id/edit',
                builder: (context, state) => _form(
                  CardEditPage(id: int.parse(state.pathParameters['id']!)),
                ),
              ),
              GoRoute(
                path: '/domains',
                builder: (context, state) => const DomainListPage(),
              ),
              GoRoute(
                path: '/domains/new',
                builder: (context, state) => _form(const DomainEditPage()),
              ),
              GoRoute(
                path: '/domains/:id',
                builder: (context, state) => _detail(
                  DomainDetailPage(id: int.parse(state.pathParameters['id']!)),
                ),
              ),
              GoRoute(
                path: '/domains/:id/edit',
                builder: (context, state) => _form(
                  DomainEditPage(id: int.parse(state.pathParameters['id']!)),
                ),
              ),
              GoRoute(
                path: '/ips',
                builder: (context, state) => const IpListPage(),
              ),
              GoRoute(
                path: '/ips/new',
                builder: (context, state) => _form(const IpEditPage()),
              ),
              GoRoute(
                path: '/ips/:id',
                builder: (context, state) => _detail(
                  IpDetailPage(id: int.parse(state.pathParameters['id']!)),
                ),
              ),
              GoRoute(
                path: '/ips/:id/edit',
                builder: (context, state) => _form(
                  IpEditPage(id: int.parse(state.pathParameters['id']!)),
                ),
              ),
              GoRoute(
                path: '/servers',
                builder: (context, state) => const ServerListPage(),
              ),
              GoRoute(
                path: '/servers/new',
                builder: (context, state) => _form(const ServerEditPage()),
              ),
              GoRoute(
                path: '/servers/:id',
                builder: (context, state) => _detail(
                  ServerDetailPage(id: int.parse(state.pathParameters['id']!)),
                ),
              ),
              GoRoute(
                path: '/servers/:id/edit',
                builder: (context, state) => _form(
                  ServerEditPage(id: int.parse(state.pathParameters['id']!)),
                ),
              ),
              GoRoute(
                path: '/servers/:serverId/apps/new',
                builder: (context, state) => _form(
                  AppEditPage(
                    serverId: int.parse(state.pathParameters['serverId']!),
                  ),
                ),
              ),
              GoRoute(
                path: '/apps/:id/edit',
                builder: (context, state) => _form(
                  AppEditPage(id: int.parse(state.pathParameters['id']!)),
                ),
              ),
              GoRoute(
                path: '/subscriptions',
                builder: (context, state) => const SubscriptionListPage(),
              ),
              GoRoute(
                path: '/subscriptions/new',
                builder: (context, state) =>
                    _form(const SubscriptionEditPage()),
              ),
              GoRoute(
                path: '/subscriptions/:id',
                builder: (context, state) => _detail(
                  SubscriptionDetailPage(
                    id: int.parse(state.pathParameters['id']!),
                  ),
                ),
              ),
              GoRoute(
                path: '/subscriptions/:id/edit',
                builder: (context, state) => _form(
                  SubscriptionEditPage(
                    id: int.parse(state.pathParameters['id']!),
                  ),
                ),
              ),
              GoRoute(
                path: '/joined',
                builder: (context, state) => const JoinedSeatListPage(),
              ),
              GoRoute(
                path: '/joined/new',
                builder: (context, state) => _form(const JoinedSeatEditPage()),
              ),
              GoRoute(
                path: '/joined/member',
                builder: (context, state) => _detail(
                  JoinedSeatDetailPage(email: state.uri.queryParameters['email']),
                ),
              ),
              GoRoute(
                path: '/joined/:id',
                builder: (context, state) => _detail(
                  JoinedSeatDetailPage(
                    id: int.parse(state.pathParameters['id']!),
                  ),
                ),
              ),
              GoRoute(
                path: '/joined/:id/edit',
                builder: (context, state) => _form(
                  JoinedSeatEditPage(
                    id: int.parse(state.pathParameters['id']!),
                  ),
                ),
              ),
              GoRoute(
                path: '/seats/new',
                builder: (context, state) => _form(
                  SeatAddPage(
                    teamId: state.extra is int
                        ? state.extra as int
                        : int.tryParse(
                            state.uri.queryParameters['teamId'] ?? '',
                          ),
                  ),
                ),
              ),
              GoRoute(
                path: '/teams/:id/seats',
                builder: (context, state) => _detail(
                  TeamSeatsPage(teamId: int.parse(state.pathParameters['id']!)),
                ),
              ),
              GoRoute(
                path: '/teams',
                builder: (context, state) => const TeamListPage(),
              ),
              GoRoute(
                path: '/teams/new',
                builder: (context, state) => _form(const TeamEditPage()),
              ),
              GoRoute(
                path: '/teams/:id',
                builder: (context, state) => _detail(
                  TeamDetailPage(id: int.parse(state.pathParameters['id']!)),
                ),
              ),
              GoRoute(
                path: '/teams/:id/edit',
                builder: (context, state) => _form(
                  TeamEditPage(id: int.parse(state.pathParameters['id']!)),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/ledger',
                builder: (context, state) => const LedgerPage(),
              ),
              GoRoute(
                path: '/ledger/categories',
                builder: (context, state) =>
                    _detail(const LedgerCategoryPage()),
              ),
              GoRoute(
                path: '/ledger/new',
                builder: (context, state) {
                  final extra = state.extra as Map<String, dynamic>?;
                  return _form(
                    LedgerEditPage(
                      presetType: extra?['linkedType'] as String?,
                      presetId: extra?['linkedId'] as int?,
                      presetCategory: extra?['category'] as String?,
                    ),
                  );
                },
              ),
              GoRoute(
                path: '/ledger/:id/edit',
                builder: (context, state) => _form(
                  LedgerEditPage(id: int.parse(state.pathParameters['id']!)),
                ),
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
    ],
  );
}

int? parseId(GoRouterState state) =>
    int.tryParse(state.pathParameters['id'] ?? '');
