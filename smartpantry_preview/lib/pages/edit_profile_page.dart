// Preview of the FlutterFlow "EditProfile" page (EditProfile.dart).
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../auth_util.dart';
import '../components.dart';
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

    Widget option(ProfileOption child) =>
        Padding(padding: const EdgeInsets.only(top: 12), child: child);

    return Scaffold(
      backgroundColor: colors.surfaceContainerLow,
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
                  Text(
                    'PantryPal Member since 2023',
                    textAlign: TextAlign.center,
                    style: textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 32),
                  const SectionTitle('Personal Information'),
                  option(
                    const ProfileOption(
                      icon: Icons.person_outline_rounded,
                      label: 'Full Name',
                      value: 'John Doe',
                    ),
                  ),
                  option(
                    const ProfileOption(
                      icon: Icons.mail_outline_rounded,
                      label: 'Email Address',
                      value: 'john.doe@example.com',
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
                      value: '2 days before',
                      onTap: () =>
                          context.pushNamed(ViewInventoryWidget.routeName),
                    ),
                  ),
                  option(
                    const ProfileOption(
                      icon: Icons.restaurant_menu_rounded,
                      label: 'Dietary Filters',
                      value: 'None',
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
