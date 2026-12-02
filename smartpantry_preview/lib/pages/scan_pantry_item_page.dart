// Preview of the FlutterFlow "ScanPantryItem" page (ScanPantryItem.dart).
// There's no camera yet, so the camera area is black.
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../components.dart';
import '../nav.dart';
import 'index.dart';

class ScanPantryItemWidget extends StatelessWidget {
  const ScanPantryItemWidget({super.key});

  static String routeName = 'ScanPantryItem';
  static String routePath = '/scanPantryItem';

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
          // The camera preview goes here, behind everything else, once it's
          // built. Until then the black Scaffold background shows through.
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
                          const IconBadge(Icons.inventory_2_rounded),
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
                                  'No items scanned yet',
                                  style: textTheme.bodyLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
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
