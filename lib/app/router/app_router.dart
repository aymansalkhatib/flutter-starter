import 'package:flutter/foundation.dart';
import 'package:flutter_starter/app/router/app_routes.dart';
import 'package:flutter_starter/core/logging/route_logger.dart';
import 'package:flutter_starter/core/session/session_manager.dart';
import 'package:flutter_starter/features/not_found/presentation/not_found/not_found_screen.dart';
import 'package:go_router/go_router.dart';

/// Builds the app's only [GoRouter].
///
/// The guard re-runs whenever [session] notifies (sign-in, sign-out, a 401
/// from the server), so screens never navigate after authentication events:
/// the router moves the user to the right place by itself.
GoRouter createRouter(SessionManager session) {
  final router = GoRouter(
    initialLocation: const SplashRoute().location,
    routes: $appRoutes,
    refreshListenable: session,
    redirect: (context, state) {
      final target = redirectFor(
        isAuthenticated: session.isAuthenticated,
        uri: state.uri,
        // After a sign-out or an expired session, the next sign-in starts at
        // home: the next user may be someone else.
        rememberLocation: session.lastEndReason == null,
      );
      if (kDebugMode && target != null) RouteLogger.redirect(state.uri, target);
      return target;
    },
    errorBuilder: (context, state) => const NotFoundScreen(),
  );
  // Every navigation in the debug console (RouteLogger).
  if (kDebugMode) RouteLogger.attach(router);
  return router;
}

final String _home = const ProductsRoute().location;
final String _signIn = const SignInRoute().location;

/// Routes open to everyone, with or without a session.
final Set<String> _publicPaths = {
  const SplashRoute().location,
  // integrate:public-routes (tool/integrate.dart adds paths above)
};

/// The sign-in flow: open only without a session; a session sends the user
/// on, to `from` or home. Every other route needs a session.
final Set<String> _guestPaths = {
  _signIn,
  // integrate:guest-routes (tool/integrate.dart adds paths above)
};

/// The access rule, as a pure function of the session state and the
/// requested location. Returns where to go instead, or `null` to proceed.
///
/// - Signed out: public and guest routes open; any other route goes to
///   sign-in, which remembers it in `from` when [rememberLocation] is true
///   (a deep link opened before signing in).
/// - Signed in: guest routes are skipped, to `from` or the home screen.
@visibleForTesting
String? redirectFor({
  required bool isAuthenticated,
  required Uri uri,
  bool rememberLocation = true,
}) {
  final path = uri.path;
  if (!isAuthenticated) {
    if (_publicPaths.contains(path) || _guestPaths.contains(path)) return null;
    return rememberLocation
        ? SignInRoute(from: uri.toString()).location
        : _signIn;
  }
  if (_guestPaths.contains(path)) {
    final from = uri.queryParameters['from'];
    return from != null && isInternalLocation(from) ? from : _home;
  }
  return null;
}

/// Whether [location] is a path inside the app, outside the sign-in flow.
/// Guards every location that comes from outside: the post-sign-in `from`,
/// deep links, notification payloads.
bool isInternalLocation(String location) {
  final uri = Uri.tryParse(location);
  return uri != null &&
      !uri.hasScheme &&
      !uri.hasAuthority &&
      location.startsWith('/') &&
      !_guestPaths.contains(uri.path);
}
