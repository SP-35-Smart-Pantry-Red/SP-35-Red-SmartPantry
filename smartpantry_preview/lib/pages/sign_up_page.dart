// Preview of the FlutterFlow "Onboarding_CreateAccount" page (SignUp-Page.dart).
// Account creation is simulated.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../auth_util.dart';
import '../components.dart';
import '../nav.dart';
import 'index.dart';

class OnboardingCreateAccountWidget extends StatefulWidget {
  const OnboardingCreateAccountWidget({super.key});

  static String routeName = 'Onboarding_CreateAccount';
  static String routePath = '/create-account';

  @override
  State<OnboardingCreateAccountWidget> createState() =>
      _OnboardingCreateAccountWidgetState();
}

class _OnboardingCreateAccountWidgetState
    extends State<OnboardingCreateAccountWidget> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  // Stand-in for the Firestore company_information.termsURL field.
  static const _termsUrl = 'https://example.com/terms';

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String? _validateFullName(String? value) {
    if (value == null || value.trim().isEmpty) return 'Full name is required';
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) return 'Password is required';
    if (value.length < 6) return 'Password must be at least 6 characters';
    return null;
  }

  void _createAccount() {
    HapticFeedback.lightImpact();
    if (!_formKey.currentState!.validate()) return;

    // Original: authManager.createAccountWithEmail(...), saves displayName to
    // the UsersRecord, then goNamedAuth(DashboardWidget.routeName, ...).
    currentUserDisplayName = _fullNameController.text.trim();
    currentUserEmail = _emailController.text.trim();
    context.goNamed(DashboardWidget.routeName);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: colors.surface,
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
                      child: Text(
                        'Create an account',
                        style: textTheme.displaySmall,
                      ),
                    ),
                    Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          const SizedBox(height: 18),
                          LabeledField(
                            label: 'Full Name',
                            child: TextFormField(
                              controller: _fullNameController,
                              autofillHints: const [AutofillHints.name],
                              textCapitalization: TextCapitalization.words,
                              textInputAction: TextInputAction.next,
                              decoration: appInputDecoration(context),
                              style: authFieldStyle,
                              validator: _validateFullName,
                            ),
                          ),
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
                              autofillHint: AutofillHints.newPassword,
                              validator: _validatePassword,
                              onSubmitted: _createAccount,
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
                          onPressed: _createAccount,
                          style: FilledButton.styleFrom(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(25),
                            ),
                          ),
                          child: const Text('Create Account'),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: InkWell(
                        onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Would open $_termsUrl'),
                          ),
                        ),
                        child: Text.rich(
                          TextSpan(
                            style: textTheme.bodySmall,
                            children: const [
                              TextSpan(
                                text: 'By clicking "Create Account," you agree to MealPlanner\'s ',
                              ),
                              TextSpan(
                                text: 'Terms of Use',
                                style: TextStyle(
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                              TextSpan(text: '.'),
                            ],
                          ),
                          textAlign: TextAlign.center,
                        ),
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
