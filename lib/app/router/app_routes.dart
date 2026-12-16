import 'package:flutter/widgets.dart';
import 'package:flutter_starter/features/auth/presentation/sign_in/sign_in_screen.dart';
import 'package:flutter_starter/features/products/presentation/product_details/product_details_screen.dart';
import 'package:flutter_starter/features/products/presentation/products/products_screen.dart';
import 'package:flutter_starter/features/products/presentation/products_search/products_search_screen.dart';
import 'package:flutter_starter/features/settings/presentation/settings/settings_screen.dart';
import 'package:flutter_starter/features/splash/presentation/splash/splash_screen.dart';
import 'package:go_router/go_router.dart';

part 'app_routes.g.dart';

// Every screen has exactly one typed route here. Navigate with the route
// object, never with a path string:
//   const SettingsRoute().go(context);
//   ProductDetailsRoute(id: product.id).go(context);
//
// Child routes are nested under the screen they return to, so `go` builds
// the back stack (`/settings` opens on top of the home screen).
// Access rule: every route needs a session unless `app_router.dart` lists
// it as public.

@TypedGoRoute<SplashRoute>(path: '/splash')
class SplashRoute extends GoRouteData with $SplashRoute {
  const SplashRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const SplashScreen();
}

@TypedGoRoute<SignInRoute>(path: '/sign-in')
class SignInRoute extends GoRouteData with $SignInRoute {
  const SignInRoute({this.from});

  /// Location to return to after signing in. Set by the router guard and
  /// read back by it; the screen never uses it.
  final String? from;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const SignInScreen();
}

/// The home screen: where the app lands after splash and sign-in.
@TypedGoRoute<ProductsRoute>(
  path: '/',
  routes: [
    TypedGoRoute<ProductDetailsRoute>(path: 'products/:id'),
    TypedGoRoute<ProductsSearchRoute>(path: 'search'),
    TypedGoRoute<SettingsRoute>(path: 'settings'),
    // scaffold:home-routes (tool/scaffold.dart adds routes above)
  ],
)
class ProductsRoute extends GoRouteData with $ProductsRoute {
  const ProductsRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const ProductsScreen();
}

class ProductDetailsRoute extends GoRouteData with $ProductDetailsRoute {
  const ProductDetailsRoute({required this.id});

  final int id;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      ProductDetailsScreen(productId: id);
}

class ProductsSearchRoute extends GoRouteData with $ProductsSearchRoute {
  const ProductsSearchRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const ProductsSearchScreen();
}

class SettingsRoute extends GoRouteData with $SettingsRoute {
  const SettingsRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const SettingsScreen();
}
