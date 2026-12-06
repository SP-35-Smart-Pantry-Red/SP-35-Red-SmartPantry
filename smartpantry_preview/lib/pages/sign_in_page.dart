// Preview of the FlutterFlow "SignIn" page (Login-Page.dart).
// Sign in is authenticated through the Spring Boot API.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../auth_util.dart';
import '../components.dart';
import '../nav.dart';
import '../theme.dart';
import 'index.dart';

import 'dart:convert';
import '../services/api_service.dart';

class SignInWidget extends StatefulWidget {
  const SignInWidget({super.key});

  static String routeName = 'SignIn';
  static String routePath = '/sign-in';

  @override
  State<SignInWidget> createState() => _SignInWidgetState();
}

class _SignInWidgetState extends State<SignInWidget> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String? _validatePassword(String? value) =>
      (value == null || value.isEmpty) ? 'Password is required' : null;

  Future<void> _signIn() async {
  HapticFeedback.lightImpact();

  if (!_formKey.currentState!.validate()) return;

  try {
    final response = await ApiService.login(
      _emailController.text.trim(),
      _passwordController.text,
    );

    if (!mounted) return;

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      currentUserId = data['userId'];
      currentPantryId = data['pantryId'];
      currentUserEmail = data['email'];
      currentUserToken = data['token'];

      currentUserDisplayName =
          currentUserEmail.split('@').first;

      context.goNamed(DashboardWidget.routeName);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Login failed. Check your credentials.'),
        ),
      );
    }
  } catch (e) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Unable to connect to the server.'),
      ),
    );
  }
}

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: offWhite,
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Stand-in for CustomAppbarWidget(backButton: true).
                    IconButton(
                      icon: const Icon(Icons.arrow_back_rounded),
                      onPressed: () => context.safePop(),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 24),
                      child: Text('Sign In', style: textTheme.displaySmall),
                    ),
                    Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          const SizedBox(height: 18),
                          LabeledField(
                            label: 'Email',
                            child: TextFormField(
                              controller: _emailController,
                              autofillHints: const [AutofillHints.email],
                              textInputAction: TextInputAction.next,
                              keyboardType: TextInputType.emailAddress,
                              decoration: appInputDecoration(context),
                              style: authFieldStyle,
                              validator: validateEmail,
                            ),
                          ),
                          const SizedBox(height: 18),
                          LabeledField(
                            label: 'Password',
                            child: PasswordField(
                              controller: _passwordController,
                              validator: _validatePassword,
                              onSubmitted: _signIn,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 24),
                      child: SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: FilledButton(
                          onPressed: _signIn,
                          style: FilledButton.styleFrom(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(25),
                            ),
                          ),
                          child: const Text('Sign In'),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Center(
                        child: TextButton(
                          // Original pushes ForgotPasswordWidget, which isn't
                          // in the branch yet.
                          onPressed: () => ScaffoldMessenger.of(context)
                              .showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Forgot Password page is not in the branch yet',
                                  ),
                                ),
                              ),
                          child: Text(
                            'I don\'t remember my password',
                            style: textTheme.bodySmall,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 48),
                    Center(
                      child: Text(
                        'Don\'t have an account yet?',
                        style: textTheme.labelLarge,
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: FilledButton.tonal(
                        onPressed: () {
                          HapticFeedback.lightImpact();
                          context.pushNamed(
                            OnboardingCreateAccountWidget.routeName,
                          );
                        },
                        style: FilledButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25),
                          ),
                        ),
                        child: const Text('Create Account'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
