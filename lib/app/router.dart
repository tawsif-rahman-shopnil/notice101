import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../features/notices/presentation/screens/notices_screen.dart';

part 'router.g.dart';

abstract final class AppRoutes {
  static const notices = '/';
}

/// One screen today. Routing goes through go_router anyway, so deep links
/// and new screens slot in without touching the app shell.
@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  final router = GoRouter(
    initialLocation: AppRoutes.notices,
    routes: [
      GoRoute(
        path: AppRoutes.notices,
        name: 'notices',
        builder: (context, state) => const NoticesScreen(),
      ),
    ],
    // Unknown links land on the board instead of an error page.
    redirect: (context, state) =>
        state.matchedLocation == AppRoutes.notices ? null : AppRoutes.notices,
  );
  ref.onDispose(router.dispose);
  return router;
}
