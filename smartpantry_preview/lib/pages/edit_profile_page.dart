// Preview of the FlutterFlow "EditProfile" page (EditProfile.dart).
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../auth_util.dart';
import '../components.dart';
import '../theme.dart';
import 'index.dart';

class EditProfileWidget extends StatelessWidget {
  const EditProfileWidget({super.key});

  static String routeName = 'EditProfile';
  static String routePath = '/editProfile';

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final name = currentUserDisplayName.isEmpty
        ? '[Display Name]'
        : currentUserDisplayName;
    String orNotSet(String value) => value.isEmpty ? 'Not set' : value;

    Widget option(ProfileOption child) =>
        Padding(padding: const EdgeInsets.only(top: 12), child: child);

    return Scaffold(
      backgroundColor: eggshellWhite,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const PageHeader(title: 'Edit Profile'),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  Center(
                    child: SizedBox(
                      width: 100,
                      height: 100,
                      child: Stack(
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              color: colors.primary,
                              shape: BoxShape.circle,
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              'User',
                              style: textTheme.labelMedium?.copyWith(
                                color: colors.onPrimary,
                                fontSize: 32,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Align(
                            alignment: Alignment.bottomRight,
                            child: Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: colors.surface,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: colors.surfaceContainerLow,
                                  width: 2,
                                ),
                              ),
                              child: Icon(
                                Icons.edit_rounded,
                                size: 18,
                                color: colors.onSurface,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    name,
                    textAlign: TextAlign.center,
                    style: textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 32),
                  const SectionTitle('Personal Information'),
                  option(
                    ProfileOption(
                      icon: Icons.person_outline_rounded,
                      label: 'Full Name',
                      value: orNotSet(currentUserDisplayName),
                    ),
                  ),
                  option(
                    ProfileOption(
                      icon: Icons.mail_outline_rounded,
                      label: 'Email Address',
                      value: orNotSet(currentUserEmail),
                    ),
                  ),
                  option(
                    const ProfileOption(
                      icon: Icons.lock_outline_rounded,
                      label: 'Password',
                      value: '••••••••••••',
                    ),
                  ),
                  const SizedBox(height: 32),
                  const SectionTitle('Pantry Preferences'),
                  option(
                    ProfileOption(
                      icon: Icons.notifications_none_rounded,
                      label: 'Expiry Alerts',
                      value: 'Not set',
                      onTap: () =>
                          context.pushNamed(ViewInventoryWidget.routeName),
                    ),
                  ),
                  option(
                    const ProfileOption(
                      icon: Icons.restaurant_menu_rounded,
                      label: 'Dietary Filters',
                      value: 'Not set',
                    ),
                  ),
                  const SizedBox(height: 32),
                  // Neither button has an action in the original yet.
                  AppButton(
                    label: 'Save Changes',
                    size: ButtonSize.large,
                    onPressed: () {},
                  ),
                  const SizedBox(height: 12),
                  AppButton(
                    label: 'Log Out',
                    variant: ButtonVariant.ghost,
                    onPressed: () {},
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
