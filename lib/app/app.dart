import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/auth_screen.dart';
import '../features/auth/models.dart';
import '../features/auth/session.dart';
import '../features/customers/detail.dart';
import '../features/customers/form.dart';
import '../features/customers/list.dart';
import '../features/customers/providers.dart';
import '../features/dashboard/screen.dart';
import '../features/leads/list.dart';
import '../features/leads/detail.dart';
import '../features/leads/form.dart';
import '../features/identity/users.dart';
import '../features/teams/screens.dart';
import '../features/teams/detail.dart';
import '../features/teams/providers.dart';
import '../features/identity/roles.dart';
import '../features/identity/policy.dart';
import '../features/identity/form.dart';
import 'components.dart';

import '../features/account/feeds.dart';
import '../features/account/profile.dart';
import '../features/account/subscription.dart';
import '../features/account/providers.dart';
import 'theme.dart';

class SaaSFlowApp extends StatelessWidget {
  const SaaSFlowApp({super.key});
  @override
  Widget build(BuildContext context) => const ProviderScope(child: RouterApp());
}

const menu = {
  'profile': 'Profil',
  'notifications': 'Bildirimler',
  'users': 'Kullanıcılar',
  'roles': 'Roller',
  'teams': 'Takımlar',
  'subscription': 'Abonelik',
  'audit': 'Denetim kayıtları',
};

bool allowed(UserProfile user, String target) {
  if (const {
    'subscription',
    'notifications',
    'audit',
    'profile',
  }.contains(target)) {
    return canRead(user, target);
  }
  if (target == 'more') return true;
  final permissions = user.permissions;
  if (target == 'teams') return teamAccess(user);
  if (target == 'teams/new') return teamAccess(user, 'teams.create');
  if (target.startsWith('teams/')) {
    final parts = target.split('/');
    return parts[1] != 'new' &&
        RegExp(r'^[a-zA-Z0-9_-]+$').hasMatch(parts[1]) &&
        ((parts.length == 2 && teamAccess(user)) ||
            (parts.length == 3 &&
                parts.last == 'edit' &&
                teamAccess(user, 'teams.update')));
  }
  if (target == 'users/new') return RolePolicy.canCreate(user);
  if (target.startsWith('users/')) {
    final parts = target.split('/');
    return parts.length == 3 &&
        parts.last == 'edit' &&
        parts[1] != user.id &&
        RegExp(r'^[a-zA-Z0-9_-]+$').hasMatch(parts[1]) &&
        permissions.containsAll(['users.read', 'users.update']) &&
        RolePolicy.assignable(user.role).isNotEmpty;
  }
  if (target == 'leads/new') {
    return permissions.containsAll(['leads.create', 'customers.read']);
  }
  if (target.startsWith('leads/')) {
    final parts = target.split('/');
    return permissions.contains('leads.read') &&
        RegExp(r'^[a-zA-Z0-9_-]+$').hasMatch(parts[1]) &&
        (parts.length == 2 ||
            (parts.length == 3 &&
                parts.last == 'edit' &&
                permissions.contains('leads.update')));
  }
  if (target == 'customers/new') {
    return permissions.contains('customers.create');
  }
  if (target.startsWith('customers/')) {
    final parts = target.split('/');
    if (!permissions.contains('customers.read') ||
        !RegExp(r'^[a-zA-Z0-9_-]+$').hasMatch(parts[1])) {
      return false;
    }
    return parts.length == 2 ||
        (parts.length == 3 &&
            parts.last == 'edit' &&
            permissions.contains('customers.update'));
  }
  if (!permissions.contains('$target.read')) return false;
  return switch (target) {
    'roles' => permissions.contains('permissions.read'),
    _ => true,
  };
}

List<AppDestination> destinations(UserProfile user) =>
    AppDestination.values.where((item) => allowed(user, item.name)).toList();

String? redirect(SessionState session, Uri uri) {
  final path = uri.path;
  final waiting = path == '/wait';
  if (session.phase == Phase.checking ||
      session.phase == Phase.retry ||
      session.phase == Phase.closing) {
    return waiting
        ? null
        : Uri(path: '/wait', queryParameters: {'next': path}).toString();
  }
  final target = waiting ? uri.queryParameters['next'] ?? '/' : path;
  final public = target == '/login' || target == '/register';
  final user = session.user;
  if (user == null) return public ? (waiting ? target : null) : '/login';
  if (public || target == '/') return '/${destinations(user).first.name}';
  if (!target.startsWith('/') ||
      (target != '/denied' && !allowed(user, target.substring(1)))) {
    return '/denied';
  }
  return waiting ? target : null;
}

final routerProvider = Provider((ref) {
  final router = GoRouter(
    redirect: (_, state) => redirect(ref.read(sessionProvider), state.uri),
    routes: [
      GoRoute(path: '/', builder: (_, _) => const SizedBox.shrink()),
      GoRoute(path: '/wait', builder: (_, _) => const WaitingScreen()),
      for (final register in [false, true])
        GoRoute(
          path: register ? '/register' : '/login',
          builder: (_, _) => AuthScreen(register: register),
        ),
      for (final path in [
        '/leads/new',
        '/teams/new',
        '/teams/:id/edit',
        '/teams/:id',
        '/users/new',
        '/users/:id/edit',
        '/leads/:id/edit',
        '/leads/:id',
        '/customers/new',
        '/customers/:id/edit',
        '/customers/:id',
      ])
        GoRoute(
          path: path,
          builder: (_, state) => ProtectedShell(state.uri.path.substring(1)),
        ),
      for (final target in [
        ...AppDestination.values.map((d) => d.name),
        ...menu.keys,
        'denied',
      ])
        GoRoute(path: '/$target', builder: (_, _) => ProtectedShell(target)),
    ],
  );
  ref.listen(sessionProvider, (_, _) => router.refresh());
  final lifecycle = AppLifecycleListener(
    onResume: () {
      if (ref.read(sessionProvider).phase == Phase.active) {
        ref.read(sessionProvider.notifier).revalidate();
      }
    },
  );
  ref.onDispose(lifecycle.dispose);
  ref.onDispose(router.dispose);
  return router;
});

class RouterApp extends ConsumerWidget {
  const RouterApp({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp.router(
    title: 'SaaSFlow',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.dark,
    builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: child!,
    ),
    routerConfig: ref.watch(routerProvider),
  );
}

class WaitingScreen extends ConsumerWidget {
  const WaitingScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Text('SaaSFlow', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 24),
                if (session.phase == Phase.retry) ...[
                  ErrorState(
                    session.message!,
                    onRetry: ref.read(sessionProvider.notifier).restore,
                  ),
                  const LogoutButton(),
                ] else
                  const CircularProgressIndicator(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ProtectedShell extends ConsumerWidget {
  const ProtectedShell(this.target, {super.key});
  final String target;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider);
    final user = session.user;
    if (user == null || session.phase != Phase.active) {
      return const SizedBox.shrink();
    }
    final denied = target == 'denied' || !allowed(user, target);
    if (!denied) {
      final key = ValueKey((accountOf(user), target));
      if (target == 'subscription') return SubscriptionScreen(user, key: key);
      if (target == 'notifications') return NotificationsScreen(user, key: key);
      if (target == 'profile') {
        return ProfileScreen(user, const LogoutButton(), key: key);
      }
      if (target == 'audit') return AuditScreen(user, key: key);
      if (target == 'teams') return TeamListScreen(user, key: key);
      if (target == 'teams/new') return TeamForm(user, key: key);
      if (target.startsWith('teams/')) {
        final parts = target.split('/');
        return parts.length == 3
            ? TeamForm(user, id: parts[1], key: key)
            : TeamDetail(user, parts[1], key: key);
      }
      if (target == 'users') return UserListScreen(user, key: key);
      if (target == 'roles') return RoleScreen(user, key: key);
      if (target.startsWith('users/')) {
        return UserFormScreen(
          user,
          id: target == 'users/new' ? null : target.split('/')[1],
          key: key,
        );
      }
    }
    if (!denied && target.startsWith('leads/')) {
      final key = ValueKey((accountOf(user), target));
      final parts = target.split('/');
      if (target == 'leads/new') return LeadForm(user, key: key);
      if (parts.length == 3) return LeadForm(user, id: parts[1], key: key);
      return LeadDetail(user, parts[1], key: key);
    }
    if (!denied && target.startsWith('customers/')) {
      final key = ValueKey((accountOf(user), target));
      final parts = target.split('/');
      if (target == 'customers/new') return CustomerForm(user, key: key);
      if (parts.length == 3) return CustomerForm(user, id: parts[1], key: key);
      return CustomerDetail(user, parts[1], key: key);
    }
    final section = AppDestination.values
        .where((d) => d.name == target)
        .firstOrNull;
    if (denied || section == null) {
      return Scaffold(
        appBar: AppBar(
          leading: BackButton(
            onPressed: () =>
                context.canPop() ? context.pop() : context.go('/more'),
          ),
        ),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text(
                denied ? 'Erişim izniniz yok' : menu[target]!,
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              const SizedBox(height: 24),
              if (session.message case final message?) Text(message),
              TextButton(
                onPressed: () => context.go('/'),
                child: const Text('Ana ekrana dön'),
              ),
              const LogoutButton(),
            ],
          ),
        ),
      );
    }
    return Column(
      children: [
        if (session.message case final message?)
          Material(
            child: SafeArea(
              bottom: false,
              child: ListTile(
                title: Text(message),
                onTap: () => context.go('/'),
              ),
            ),
          ),
        Expanded(
          child: section == AppDestination.leads
              ? LeadList(
                  user,
                  destinations(user),
                  key: ValueKey(accountOf(user)),
                )
              : section == AppDestination.customers
              ? CustomerList(
                  user,
                  destinations(user),
                  key: ValueKey(accountOf(user)),
                )
              : section == AppDestination.dashboard
              ? DashboardScreen(user: user, destinations: destinations(user))
              : Scaffold(
                  key: ValueKey(accountOf(user)),
                  bottomNavigationBar: AppBottomNavigation(
                    selected: AppDestination.more,
                    destinations: destinations(user),
                    onChanged: (item) => context.go('/${item.name}'),
                  ),
                  body: SafeArea(
                    bottom: false,
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 680),
                        child: ListView(
                          padding: const EdgeInsets.all(AppTheme.gutter),
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.blur_linear,
                                  color: AppTheme.lime,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'SaaSFlow',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 36),
                            Text(
                              'Diğer',
                              style: Theme.of(context).textTheme.headlineLarge,
                            ),
                            const SizedBox(height: 24),
                            AppCard(
                              child: Column(
                                children: [
                                  for (final entry in menu.entries)
                                    if (allowed(user, entry.key))
                                      ListTile(
                                        title: Text(entry.value),
                                        trailing: const Icon(
                                          Icons.chevron_right,
                                        ),
                                        onTap: () =>
                                            context.push('/${entry.key}'),
                                      ),
                                  const LogoutButton(),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
        ),
      ],
    );
  }
}

class LogoutButton extends ConsumerWidget {
  const LogoutButton({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => TextButton.icon(
    icon: const Icon(Icons.logout),
    label: const Text('Çıkış yap'),
    onPressed: () async {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (_) => const ConfirmationDialog(
          title: 'Çıkış yapılsın mı?',
          message: 'Sunucuda çıkış yapıldığında diğer cihazlardaki oturumların da kapanacak.',
          action: 'Çıkış yap',
        ),
      );
      if (confirmed == true && context.mounted) {
        await ref.read(sessionProvider.notifier).logout();
      }
    },
  );
}
