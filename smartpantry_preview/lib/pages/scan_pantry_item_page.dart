// Preview of the FlutterFlow "ScanPantryItem" page (ScanPantryItem.dart).
// The camera is mocked with the same background photo the original uses.
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../components.dart';
import '../nav.dart';
import '../theme.dart';
import 'index.dart';

class ScanPantryItemWidget extends StatelessWidget {
  const ScanPantryItemWidget({super.key});

  static String routeName = 'ScanPantryItem';
  static String routePath = '/scanPantryItem';

  static const _cameraImage =
      'https://dimg.dreamflow.cloud/v1/image/pantry%20shelf%20with%20cans%20and%20boxes%2C%20slightly%20blurred%20camera%20view';
  static const _lastScannedImage =
      'https://dimg.dreamflow.cloud/v1/image/can%20of%20organic%20black%20beans';

  void _openManualAdd(BuildContext context) =>
      context.pushReplacementNamed(ManualAddItemWidget.routeName);

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Camera view stand-in.
          Positioned.fill(
            child: Opacity(
              opacity: 0.7,
              child: Image.network(
                _cameraImage,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Blurred header.
              ClipRect(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                  child: Container(
                    color: Colors.black.withValues(alpha: 0.3),
                    padding: EdgeInsets.fromLTRB(
                      24,
                      MediaQuery.paddingOf(context).top + 24,
                      24,
                      24,
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          color: Colors.white,
                          icon: const Icon(Icons.arrow_back_rounded),
                          onPressed: () => context.safePop(),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Text(
                            'Scan Pantry Item',
                            style: textTheme.titleLarge?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              // Scan frame.
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 260,
                      height: 180,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: colors.primary, width: 3),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 16,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(9999),
                      ),
                      child: Text(
                        'Align barcode within the frame',
                        style: textTheme.bodyMedium?.copyWith(
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Bottom sheet.
              Container(
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(32),
                  ),
                  boxShadow: const [
                    BoxShadow(
                      blurRadius: 16,
                      offset: Offset(0, -4),
                      color: Colors.black26,
                    ),
                  ],
                ),
                padding: EdgeInsets.fromLTRB(
                  32,
                  32,
                  32,
                  MediaQuery.paddingOf(context).bottom + 32,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TintedCard(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          const NetworkThumb(
                            _lastScannedImage,
                            width: 48,
                            height: 48,
                            fallbackIcon: Icons.inventory_2_rounded,
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Last Scanned',
                                  style: textTheme.labelMedium?.copyWith(
                                    color: colors.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Organic Black Beans',
                                  style: textTheme.bodyLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.check_circle_rounded,
                            color: StatusColors.success,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    AppButton(
                      label: 'Add Item Manually',
                      icon: Icons.edit_note_rounded,
                      variant: ButtonVariant.outline,
                      onPressed: () => _openManualAdd(context),
                    ),
                    const SizedBox(height: 16),
                    const Row(
                      children: [
                        // No actions in the original.
                        Expanded(
                          child: _ToolTile(
                            icon: Icons.flash_on_rounded,
                            label: 'Flash',
                          ),
                        ),
                        SizedBox(width: 16),
                        Expanded(
                          child: _ToolTile(
                            icon: Icons.history_rounded,
                            label: 'History',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          // "Searching" pill near the top; tapping it opens manual entry.
          Align(
            alignment: Alignment.topCenter,
            child: Padding(
              padding: EdgeInsets.only(
                top: MediaQuery.paddingOf(context).top + 100,
              ),
              child: Material(
                color: colors.primary,
                shape: const StadiumBorder(),
                child: InkWell(
                  customBorder: const StadiumBorder(),
                  onTap: () => _openManualAdd(context),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 8,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.sensors_rounded,
                          size: 16,
                          color: colors.onPrimary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Searching for barcode...',
                          style: textTheme.labelMedium?.copyWith(
                            color: colors.onPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ToolTile extends StatelessWidget {
  const _ToolTile({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return OutlinedCard(
      radius: 24,
      onTap: () {},
      child: Column(
        children: [
          Icon(icon, color: colors.primary),
          const SizedBox(height: 4),
          Text(label, style: Theme.of(context).textTheme.labelMedium),
        ],
      ),
    );
  }
}
