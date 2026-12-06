// Plain-Flutter versions of the FlutterFlow components the pages use
// (ButtonWidget, NavCardWidget, ProfileOptionWidget, CustomAppbarWidget, ...).
// Those components aren't in the repo, so these follow how the pages call them.
import 'package:flutter/material.dart';

import 'nav.dart';
import 'theme.dart';

/// White header strip: back arrow, title, optional trailing action, and a
/// 1px divider underneath.
class PageHeader extends StatelessWidget {
  const PageHeader({super.key, required this.title, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return _Strip(
      dividerOnTop: false,
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () => context.safePop(),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              style: Theme.of(context).textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// White footer strip with a 1px divider above it.
class PageFooter extends StatelessWidget {
  const PageFooter({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      _Strip(dividerOnTop: true, child: child);
}

class _Strip extends StatelessWidget {
  const _Strip({required this.dividerOnTop, required this.child});

  final bool dividerOnTop;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final side = BorderSide(color: colors.outlineVariant);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        border: dividerOnTop ? Border(top: side) : Border(bottom: side),
      ),
      child: Padding(padding: const EdgeInsets.all(24), child: child),
    );
  }
}

enum ButtonVariant { primary, secondary, outline, ghost }

enum ButtonSize { small, medium, large }

/// Stand-in for FlutterFlow's ButtonWidget (content / variant / size).
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.variant = ButtonVariant.primary,
    this.size = ButtonSize.medium,
    this.fullWidth = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final ButtonVariant variant;
  final ButtonSize size;
  final bool fullWidth;

  @override
  Widget build(BuildContext context) {
    final height = switch (size) {
      ButtonSize.small => 36.0,
      ButtonSize.medium => 48.0,
      ButtonSize.large => 56.0,
    };
    final style = ButtonStyle(
      minimumSize: WidgetStatePropertyAll(
        Size(fullWidth ? double.infinity : 0, height),
      ),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(height / 2)),
      ),
    );
    final child = Text(label);
    final iconWidget = icon == null ? null : Icon(icon);

    return switch (variant) {
      ButtonVariant.primary => FilledButton.icon(
        onPressed: onPressed,
        style: style,
        icon: iconWidget,
        label: child,
      ),
      ButtonVariant.secondary => FilledButton.tonalIcon(
        onPressed: onPressed,
        style: style,
        icon: iconWidget,
        label: child,
      ),
      ButtonVariant.outline => OutlinedButton.icon(
        onPressed: onPressed,
        style: style,
        icon: iconWidget,
        label: child,
      ),
      ButtonVariant.ghost => TextButton.icon(
        onPressed: onPressed,
        style: style,
        icon: iconWidget,
        label: child,
      ),
    };
  }
}

/// Bold section label, with an optional widget on the right.
class SectionTitle extends StatelessWidget {
  const SectionTitle(
    this.text, {
    super.key,
    this.icon,
    this.trailing,
    this.color,
  });

  final String text;
  final IconData? icon;
  final Widget? trailing;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.labelLarge
        ?.copyWith(fontWeight: FontWeight.bold, color: color);
    return Row(
      children: [
        if (icon != null) ...[
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 4),
        ],
        Expanded(child: Text(text, style: style)),
        ?trailing,
      ],
    );
  }
}

/// Rounded card with the primary10 fill and primary30 border used for
/// highlight banners.
class TintedCard extends StatelessWidget {
  const TintedCard({
    super.key,
    required this.child,
    this.radius = 24,
    this.padding = const EdgeInsets.all(24),
  });

  final Widget child;
  final double radius;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: colors.primary10,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: colors.primary30),
      ),
      child: child,
    );
  }
}

/// White rounded card with an outline, used for list rows.
class OutlinedCard extends StatelessWidget {
  const OutlinedCard({
    super.key,
    required this.child,
    this.radius = 16,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
  });

  final Widget child;
  final double radius;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
      side: BorderSide(color: colors.outlineVariant),
    );
    return Material(
      color: colors.surface,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

/// Square or round icon tile (the 48x48 icon boxes throughout the pages).
class IconBadge extends StatelessWidget {
  const IconBadge(
    this.icon, {
    super.key,
    this.size = 48,
    this.circle = false,
    this.background,
    this.foreground,
  });

  final IconData icon;
  final double size;
  final bool circle;
  final Color? background;
  final Color? foreground;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: background ?? colors.primary10,
        shape: circle ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: circle ? null : BorderRadius.circular(16),
      ),
      child: Icon(icon, color: foreground ?? colors.primary),
    );
  }
}

/// Placeholder shown where data will appear once the database is connected.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
      child: Column(
        children: [
          Icon(icon, size: 48, color: colors.onSurfaceVariant),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            message,
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// Stand-in for NavCardWidget on the Dashboard.
class NavCard extends StatelessWidget {
  const NavCard({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return OutlinedCard(
      onTap: onTap,
      child: Row(
        children: [
          IconBadge(icon),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
          const Icon(Icons.chevron_right_rounded),
        ],
      ),
    );
  }
}

/// Stand-in for ProfileOptionWidget on Edit Profile.
class ProfileOption extends StatelessWidget {
  const ProfileOption({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return OutlinedCard(
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, color: colors.primary, size: 22),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: textTheme.labelMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                Text(
                  value,
                  style: textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded, color: colors.onSurfaceVariant),
        ],
      ),
    );
  }
}

/// Label above a form field, as on the Sign Up / Sign In pages and
/// FieldGroupWidget on Manual Add Item.
class LabeledField extends StatelessWidget {
  const LabeledField({super.key, required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
        ),
        child,
      ],
    );
  }
}

/// Filled, 8px-rounded input style shared by the form pages.
InputDecoration appInputDecoration(
  BuildContext context, {
  String? hint,
  Widget? suffixIcon,
}) {
  final colors = Theme.of(context).colorScheme;
  OutlineInputBorder border(Color color) => OutlineInputBorder(
    borderSide: BorderSide(color: color),
    borderRadius: BorderRadius.circular(8),
  );
  return InputDecoration(
    hintText: hint,
    enabledBorder: border(colors.outlineVariant),
    focusedBorder: border(colors.primary),
    errorBorder: border(colors.error),
    focusedErrorBorder: border(colors.error),
    filled: true,
    fillColor: colors.surfaceContainerLowest,
    suffixIcon: suffixIcon,
  );
}

/// Password field with the show/hide eye toggle.
class PasswordField extends StatefulWidget {
  const PasswordField({
    super.key,
    required this.controller,
    this.validator,
    this.onSubmitted,
    this.autofillHint = AutofillHints.password,
  });

  final TextEditingController controller;
  final FormFieldValidator<String>? validator;
  final VoidCallback? onSubmitted;
  final String autofillHint;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _visible = false;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      autofillHints: [widget.autofillHint],
      textInputAction: TextInputAction.done,
      obscureText: !_visible,
      onFieldSubmitted: (_) => widget.onSubmitted?.call(),
      validator: widget.validator,
      style: authFieldStyle,
      decoration: appInputDecoration(
        context,
        suffixIcon: IconButton(
          onPressed: () => setState(() => _visible = !_visible),
          icon: Icon(
            _visible
                ? Icons.visibility_outlined
                : Icons.visibility_off_outlined,
            size: 18,
          ),
        ),
      ),
    );
  }
}

const authFieldStyle = TextStyle(fontSize: 16, fontWeight: FontWeight.w500);

/// Shared email check for the auth forms.
String? validateEmail(String? value) {
  if (value == null || value.trim().isEmpty) return 'Email is required';
  if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value.trim())) {
    return 'Enter a valid email';
  }
  return null;
}

/// Shared full name check for Sign Up and Edit Profile.
String? validateFullName(String? value) {
  if (value == null || value.trim().isEmpty) return 'Full name is required';
  return null;
}

/// Rules for a new password (Sign Up, Edit Profile).
String? validateNewPassword(String? value) {
  if (value == null || value.isEmpty) return 'Password is required';
  if (value.length < 6) return 'Password must be at least 6 characters';
  return null;
}
