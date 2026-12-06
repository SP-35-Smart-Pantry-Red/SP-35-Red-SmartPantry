// Preview of the FlutterFlow "EditProfile" page (EditProfile.dart).
// Full Name, Email Address and Password each open an edit dialog; the edits
// are applied when Save Changes is tapped.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../auth_util.dart';
import '../components.dart';
import '../theme.dart';
import 'index.dart';

class EditProfileWidget extends StatefulWidget {
  const EditProfileWidget({super.key});

  static String routeName = 'EditProfile';
  static String routePath = '/editProfile';

  @override
  State<EditProfileWidget> createState() => _EditProfileWidgetState();
}

class _EditProfileWidgetState extends State<EditProfileWidget> {
  // Unsaved edits; written to auth_util by Save Changes.
  String _name = currentUserDisplayName;
  String _email = currentUserEmail;
  String? _newPassword;

  bool get _hasChanges =>
    _name != currentUserDisplayName;

  Future<void> _editName() async {
    final value = await showDialog<String>(
      context: context,
      builder: (_) => _EditTextDialog(
        title: 'Full Name',
        initialValue: _name,
        validator: validateFullName,
        keyboardType: TextInputType.name,
        textCapitalization: TextCapitalization.words,
      ),
    );
    if (value != null) setState(() => _name = value);
  }

  Future<void> _editEmail() async {
    final value = await showDialog<String>(
      context: context,
      builder: (_) => _EditTextDialog(
        title: 'Email Address',
        initialValue: _email,
        validator: validateEmail,
        keyboardType: TextInputType.emailAddress,
      ),
    );
    if (value != null) setState(() => _email = value);
  }

  Future<void> _changePassword() async {
    final value = await showDialog<String>(
      context: context,
      builder: (_) => const _ChangePasswordDialog(),
    );
    if (value != null) setState(() => _newPassword = value);
  }

  // Original: updates the UsersRecord / Firebase account.
  void _save() {
    setState(() {
      currentUserDisplayName = _name;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Display name updated for this session.'),
      ),
    );
  }

  // Original: authManager.signOut(). Clears the account and replaces the
  // whole stack with the opening screen, so back can't return to the app.
  void _logOut() {
    currentUserDisplayName = '';
    currentUserEmail = '';
    currentUserPassword = '';

    currentUserId = null;
    currentPantryId = null;
    currentUserToken = null;

    context.goNamed(SplashWidget.routeName);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    String orNotSet(String value) => value.isEmpty ? 'Not set' : value;

    Widget option(ProfileOption child) =>
        Padding(padding: const EdgeInsets.only(top: 12), child: child);

    return Scaffold(
      backgroundColor: offWhite,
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
                    _name.isEmpty ? '[Display Name]' : _name,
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
                      value: orNotSet(_name),
                      onTap: _editName,
                    ),
                  ),
                  option(
                    ProfileOption(
                      icon: Icons.mail_outline_rounded,
                      label: 'Email Address',
                      value: orNotSet(_email),
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Email changes are not yet supported.'),
                          ),
                        );
                      },
                    ),
                  ),
                  option(
                    ProfileOption(
                      icon: Icons.lock_outline_rounded,
                      label: 'Password',
                      value: _newPassword != null
                          ? 'Changed (not saved yet)'
                          : '••••••••••••',
                      onTap: () {
                         ScaffoldMessenger.of(context).showSnackBar(
                           const SnackBar(
                             content: Text('Password changes are not yet supported.'),
                           ),
                         );
                      },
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
                  AppButton(
                    label: 'Save Changes',
                    size: ButtonSize.large,
                    onPressed: _hasChanges ? _save : null,
                  ),
                  const SizedBox(height: 12),
                  AppButton(
                    label: 'Log Out',
                    variant: ButtonVariant.ghost,
                    onPressed: _logOut,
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

/// Dialog for editing one text value; pops with the trimmed new value.
class _EditTextDialog extends StatefulWidget {
  const _EditTextDialog({
    required this.title,
    required this.initialValue,
    required this.validator,
    this.keyboardType,
    this.textCapitalization = TextCapitalization.none,
  });

  final String title;
  final String initialValue;
  final FormFieldValidator<String> validator;
  final TextInputType? keyboardType;
  final TextCapitalization textCapitalization;

  @override
  State<_EditTextDialog> createState() => _EditTextDialogState();
}

class _EditTextDialogState extends State<_EditTextDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _controller = TextEditingController(text: widget.initialValue);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(_controller.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Edit ${widget.title}'),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _controller,
          autofocus: true,
          keyboardType: widget.keyboardType,
          textCapitalization: widget.textCapitalization,
          onFieldSubmitted: (_) => _submit(),
          validator: widget.validator,
          style: authFieldStyle,
          decoration: appInputDecoration(context),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Save')),
      ],
    );
  }
}

/// Asks for the current password (when one is set) and the new one twice;
/// pops with the new password.
class _ChangePasswordDialog extends StatefulWidget {
  const _ChangePasswordDialog();

  @override
  State<_ChangePasswordDialog> createState() => _ChangePasswordDialogState();
}

class _ChangePasswordDialogState extends State<_ChangePasswordDialog> {
  final _formKey = GlobalKey<FormState>();
  final _currentController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(_newController.text);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Change Password'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (currentUserPassword.isNotEmpty) ...[
                LabeledField(
                  label: 'Current Password',
                  child: PasswordField(
                    controller: _currentController,
                    validator: (v) => v != currentUserPassword
                        ? 'Current password is incorrect'
                        : null,
                  ),
                ),
                const SizedBox(height: 16),
              ],
              LabeledField(
                label: 'New Password',
                child: PasswordField(
                  controller: _newController,
                  autofillHint: AutofillHints.newPassword,
                  validator: validateNewPassword,
                ),
              ),
              const SizedBox(height: 16),
              LabeledField(
                label: 'Confirm New Password',
                child: PasswordField(
                  controller: _confirmController,
                  autofillHint: AutofillHints.newPassword,
                  validator: (v) => v != _newController.text
                      ? 'Passwords do not match'
                      : null,
                  onSubmitted: _submit,
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Save')),
      ],
    );
  }
}
