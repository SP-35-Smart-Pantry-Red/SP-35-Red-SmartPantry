// Preview of the SmartPantry app on the Jayden-full-app-pages branch.
// FlutterFlow and Firebase are replaced with plain Flutter so it runs on its
// own; layouts, sample data and navigation follow the FlutterFlow pages.
import 'package:flutter/material.dart';

import 'nav.dart';
import 'theme.dart';

void main() => runApp(const NavPreviewApp());

class NavPreviewApp extends StatelessWidget {
  const NavPreviewApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'SmartPantry Preview',
      debugShowCheckedModeBanner: false,
      theme: appTheme,
      routerConfig: router,
      builder: (context, child) => Column(
        children: [
          Expanded(child: child!),
          const StackIndicator(),
        ],
      ),
    );
  }
}
