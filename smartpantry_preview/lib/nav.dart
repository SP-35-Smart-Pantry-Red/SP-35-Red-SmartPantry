// Routing for the preview. Route names and paths match the FlutterFlow pages
// on the Jayden-full-app-pages branch.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'pages/index.dart';

// Same behavior as FlutterFlow's NavigationExtensions.safePop in
// /flutter_flow/nav/nav.dart: pop if possible, otherwise go to the start route.
extension NavigationExtensions on BuildContext {
  void safePop() {
    if (canPop()) {
      pop();
    } else {
      go('/');
    }
  }
}

GoRoute _route(String name, String path, Widget page) =>
    GoRoute(name: name, path: path, builder: (_, _) => page);

final router = GoRouter(
  initialLocation: SplashWidget.routePath,
  routes: [
    _route(
      SplashWidget.routeName,
      SplashWidget.routePath,
      const SplashWidget(),
    ),
    _route(
      SignInWidget.routeName,
      SignInWidget.routePath,
      const SignInWidget(),
    ),
    _route(
      OnboardingCreateAccountWidget.routeName,
      OnboardingCreateAccountWidget.routePath,
      const OnboardingCreateAccountWidget(),
    ),
    _route(
      DashboardWidget.routeName,
      DashboardWidget.routePath,
      const DashboardWidget(),
    ),
    _route(
      ScanPantryItemWidget.routeName,
      ScanPantryItemWidget.routePath,
      const ScanPantryItemWidget(),
    ),
    _route(
      ManualAddItemWidget.routeName,
      ManualAddItemWidget.routePath,
      const ManualAddItemWidget(),
    ),
    _route(
      ViewInventoryWidget.routeName,
      ViewInventoryWidget.routePath,
      const ViewInventoryWidget(),
    ),
    _route(
      RecipeSuggestionsWidget.routeName,
      RecipeSuggestionsWidget.routePath,
      const RecipeSuggestionsWidget(),
    ),
    _route(
      GroceryListWidget.routeName,
      GroceryListWidget.routePath,
      const GroceryListWidget(),
    ),
    _route(
      EditProfileWidget.routeName,
      EditProfileWidget.routePath,
      const EditProfileWidget(),
    ),
    _route(HelpScreen.routeName, HelpScreen.routePath, const HelpScreen()),
  ],
);

/// Overlay strip listing the current navigation stack, bottom to top, so you
/// can see what the back arrow will return to.
class StackIndicator extends StatelessWidget {
  const StackIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: router.routerDelegate,
      builder: (context, _) {
        final stack = router.routerDelegate.currentConfiguration.matches
            .map((m) => m.route is GoRoute ? (m.route as GoRoute).name : null)
            .whereType<String>()
            .join('  ›  ');
        return Material(
          color: Colors.black87,
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Text(
                'Stack: $stack',
                style: const TextStyle(color: Colors.white, fontSize: 12),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        );
      },
    );
  }
}
