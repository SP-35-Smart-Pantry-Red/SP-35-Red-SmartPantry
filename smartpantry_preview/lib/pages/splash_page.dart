// Preview of the FlutterFlow "Splash" page (Splash.dart).
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../theme.dart';
import 'index.dart';

class SplashWidget extends StatelessWidget {
  const SplashWidget({super.key});

  static String routeName = 'Splash';
  static String routePath = '/';

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: eggshellWhite,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              children: [
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(32),
                        child: Container(
                          width: 150,
                          height: 150,
                          color: colors.primary,
                          child: Image.network(
                            'https://cdn-icons-png.flaticon.com/512/12240/12240680.png',
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => Icon(
                              Icons.kitchen_rounded,
                              size: 72,
                              color: colors.onPrimary,
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 24),
                        child: Text.rich(
                          TextSpan(
                            style: textTheme.displaySmall?.copyWith(
                              fontSize: 32,
                              fontWeight: FontWeight.w600,
                            ),
                            children: [
                              const TextSpan(text: 'Smart'),
                              TextSpan(
                                text: 'Pantry',
                                style: TextStyle(color: colors.primary),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
                  child: Column(
                    children: [
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: FilledButton(
                          onPressed: () => context.pushNamed(
                            OnboardingCreateAccountWidget.routeName,
                          ),
                          style: FilledButton.styleFrom(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(25),
                            ),
                          ),
                          child: const Text('Get Started'),
                        ),
                      ),
                      InkWell(
                        onTap: () => context.pushNamed(SignInWidget.routeName),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 24),
                          child: Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text: 'Already a member?  ',
                                  style: textTheme.bodySmall,
                                ),
                                TextSpan(
                                  text: 'Sign In',
                                  style: textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
