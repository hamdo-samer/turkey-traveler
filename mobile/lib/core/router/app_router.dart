import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../localization/generated/app_localizations.dart';
import '../../features/auth/presentation/auth_screen.dart';
import '../../features/auth/presentation/legal_screen.dart';
import '../../features/auth/presentation/profile_screen.dart';
import '../../features/ai_lens/presentation/ai_lens_screen.dart';
import '../../features/bookings/presentation/booking_flow_screen.dart';
import '../../features/bookings/presentation/bookings_screen.dart';
import '../../features/currency/presentation/currency_screen.dart';
import '../../features/emergency_sos/presentation/sos_screen.dart';
import '../../features/explore/domain/place.dart';
import '../../features/explore/presentation/explore_screen.dart';
import '../../features/explore/presentation/home_screen.dart';
import '../../features/explore/presentation/place_detail_screen.dart';
import '../../features/maps_navigation/presentation/map_screen.dart';
import '../../features/offline/presentation/offline_screen.dart';
import '../../features/offline/data/offline_providers.dart';
import '../../features/translator/presentation/translator_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(initialLocation: '/', routes: [
    ShellRoute(builder: (context, state, child) => _MainShell(location: state.uri.path, child: child), routes: [
      GoRoute(path: '/', builder: (_, __) => const HomeScreen()),
      GoRoute(path: '/explore', builder: (_, __) => const ExploreScreen()),
      GoRoute(path: '/map', builder: (_, __) => const MapScreen()),
      GoRoute(path: '/bookings', builder: (_, __) => const BookingsScreen()),
      GoRoute(path: '/offline', builder: (_, __) => const OfflineScreen()),
    ]),
    GoRoute(path: '/place/:id', builder: (context, state) => PlaceDetailScreen(place: state.extra! as Place)),
    GoRoute(path: '/booking/:id', builder: (context, state) => BookingFlowScreen(place: state.extra! as Place)),
    GoRoute(path: '/lens', builder: (_, __) => const AiLensScreen()),
    GoRoute(path: '/translator', builder: (_, __) => const TranslatorScreen()),
    GoRoute(path: '/currency', builder: (_, __) => const CurrencyScreen()),
    GoRoute(path: '/sos', builder: (_, __) => const SosScreen()),
    GoRoute(path: '/login', builder: (_, __) => const AuthScreen()),
    GoRoute(path: '/profile', builder: (_, __) => const ProfileScreen()),
    GoRoute(path: '/privacy', builder: (_, __) => const LegalScreen(privacy: true)),
    GoRoute(path: '/terms', builder: (_, __) => const LegalScreen(privacy: false)),
  ]);
  ref.onDispose(router.dispose);
  return router;
});

class _MainShell extends ConsumerWidget {
  const _MainShell({required this.location, required this.child});
  final String location;
  final Widget child;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final online = ref.watch(connectionAvailableProvider).valueOrNull ?? true;
    final index = switch (location) {
      '/explore' => 1, '/map' => 2, '/bookings' => 3, '/offline' => 4, _ => 0,
    };
    return Scaffold(body: Column(children: [
      if (!online) Material(color: const Color(0xFFFFE8D8), child: SafeArea(bottom: false, child: Padding(padding: const EdgeInsetsDirectional.fromSTEB(16,8,16,8), child: Row(children: [const Icon(Icons.cloud_off_rounded, size: 18), const SizedBox(width:8), Expanded(child: Text(l10n.offlineBanner))])))),
      Expanded(child: child),
    ]), bottomNavigationBar: NavigationBar(
      selectedIndex: index,
      onDestinationSelected: (value) => context.go(switch (value) { 1 => '/explore', 2 => '/map', 3 => '/bookings', 4 => '/offline', _ => '/' }),
      destinations: [
        NavigationDestination(icon: const Icon(Icons.home_outlined), selectedIcon: const Icon(Icons.home_rounded), label: l10n.discover),
        NavigationDestination(icon: const Icon(Icons.explore_outlined), selectedIcon: const Icon(Icons.explore_rounded), label: l10n.explore),
        NavigationDestination(icon: const Icon(Icons.map_outlined), selectedIcon: const Icon(Icons.map_rounded), label: l10n.map),
        NavigationDestination(icon: const Icon(Icons.confirmation_number_outlined), selectedIcon: const Icon(Icons.confirmation_number_rounded), label: l10n.bookings),
        NavigationDestination(icon: const Icon(Icons.download_for_offline_outlined), selectedIcon: const Icon(Icons.offline_pin_rounded), label: l10n.offline),
      ],
    ));
  }
}
